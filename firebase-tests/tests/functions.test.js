// Cloud Functions against the emulators: provisioning, linking, guardian
// phone claim, admissions, branch scope, disabled accounts, consent gating.
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import adminApp from 'firebase-admin';
import { initializeApp, deleteApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, signInWithCustomToken, signOut } from 'firebase/auth';
import { connectFirestoreEmulator, doc, getDoc, getFirestore } from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

const PROJECT = 'demo-samaveda';
process.env.GCLOUD_PROJECT = PROJECT;
adminApp.initializeApp({ projectId: PROJECT });
const auth = adminApp.auth();
const db = adminApp.firestore();

let n = 0;
/** A client signed in as [uid] (created with [props] and [claims]). */
async function client(uid, { claims, props } = {}) {
  try { await auth.getUser(uid); } catch { await auth.createUser({ uid, ...props }); }
  if (claims) await auth.setCustomUserClaims(uid, claims);
  const app = initializeApp({ apiKey: 'fake', projectId: PROJECT }, `c${n++}`);
  const a = getAuth(app);
  connectAuthEmulator(a, 'http://127.0.0.1:9099', { disableWarnings: true });
  const f = getFunctions(app, 'asia-south1');
  connectFunctionsEmulator(f, '127.0.0.1', 5001);
  const fs = getFirestore(app);
  connectFirestoreEmulator(fs, '127.0.0.1', 8080);
  await signInWithCustomToken(a, await auth.createCustomToken(uid));
  return {
    app, auth: a, fs,
    call: (name, data) => httpsCallable(f, name)(data).then((r) => r.data),
  };
}

const rejects = (p, code, message) =>
  assert.rejects(p, (e) => {
    assert.equal(e.code, `functions/${code}`, e.message);
    if (message) assert.match(e.message, message);
    return true;
  });

let adminC; let staffC; let guardianStranger;

before(async () => {
  adminC = await client('admin1', { claims: { role: 'admin' }, props: { email: 'owner@samaveda.test' } });
  staffC = await client('staff1', { claims: { role: 'staff', branches: ['gachibowli'] } });
  guardianStranger = await client('stranger', { props: { phoneNumber: '+919811111111' } });
});
after(async () => {
  for (const c of [adminC, staffC, guardianStranger]) await deleteApp(c.app);
});

describe('staff invitations and roles', () => {
  test('admin invites a teacher: claims, profile, invitation, link, audit', async () => {
    const r = await adminC.call('inviteStaff', {
      email: 'teacher1@samaveda.test', displayName: 'Test Teacher', role: 'teacher', branchIds: ['kondapur'],
    });
    const u = await auth.getUser(r.uid);
    assert.deepEqual(u.customClaims, { role: 'teacher', branches: ['kondapur'] });
    assert.equal((await db.doc(`users/${r.uid}`).get()).data().status, 'invited');
    assert.ok(r.link.includes('oobCode'), 'set-password link returned in local tests');
    assert.equal(r.delivery, 'test-link');
    const logs = await db.collection('auditLogs').where('action', '==', 'staff.invited').get();
    assert.ok(logs.size >= 1);
    // The secret is only in the response: never stored in records or audit.
    const code = new URL(r.link).searchParams.get('oobCode');
    const stored = JSON.stringify([
      (await db.doc(`invitations/${r.invitationId}`).get()).data(),
      (await db.doc(`users/${r.uid}`).get()).data(),
      logs.docs.map((d) => d.data()),
    ]);
    assert.ok(!stored.includes(code) && !stored.includes('oobCode'));
    assert.equal((await db.doc(`invitations/${r.invitationId}`).get()).data().status, 'local_test_link');
  });

  test('staff, guardians and guests cannot invite', async () => {
    const data = { email: 'x@samaveda.test', displayName: 'X Person', role: 'admin' };
    await rejects(staffC.call('inviteStaff', data), 'permission-denied');
    await rejects(guardianStranger.call('inviteStaff', data), 'permission-denied');
  });

  test('invalid role and missing branches are rejected', async () => {
    await rejects(adminC.call('inviteStaff', {
      email: 'y@samaveda.test', displayName: 'Y Person', role: 'superuser',
    }), 'invalid-argument');
    await rejects(adminC.call('inviteStaff', {
      email: 'y@samaveda.test', displayName: 'Y Person', role: 'teacher', branchIds: [],
    }), 'invalid-argument');
  });
});

describe('records, linking and guardian access', () => {
  const ids = {};

  test('real personal data is refused until consent is approved', async () => {
    await rejects(adminC.call('createStudent', {
      firstName: 'Real', lastName: 'Child', branchId: 'gachibowli', courseIds: ['vocal'],
    }), 'failed-precondition', /live-data-disabled/);
  });

  test('validation: unknown course and branch are rejected', async () => {
    await rejects(adminC.call('createStudent', {
      firstName: 'Syn', lastName: 'Thetic', branchId: 'gachibowli', courseIds: ['veena'], synthetic: true,
    }), 'invalid-argument');
    await rejects(adminC.call('createStudent', {
      firstName: 'Syn', lastName: 'Thetic', branchId: 'hyderabad', courseIds: ['vocal'], synthetic: true,
    }), 'invalid-argument');
  });

  test('branch staff cannot create records outside their branch', async () => {
    await rejects(staffC.call('createStudent', {
      firstName: 'Syn', lastName: 'Thetic', branchId: 'kondapur', courseIds: ['vocal'], synthetic: true,
    }), 'permission-denied');
  });

  test('create synthetic students and guardians', async () => {
    ids.s1 = (await staffC.call('createStudent', {
      firstName: 'Testchild One', lastName: 'Test', branchId: 'gachibowli', courseIds: ['vocal'], synthetic: true,
    })).studentId;
    ids.s2 = (await adminC.call('createStudent', {
      firstName: 'Testparent Two', lastName: 'Test', branchId: 'kondapur', courseIds: ['violin', 'keyboard'], synthetic: true,
    })).studentId;
    ids.s3 = (await adminC.call('createStudent', {
      firstName: 'Other', lastName: 'Child', branchId: 'miyapur', courseIds: ['keyboard'], synthetic: true,
    })).studentId;
    ids.g1 = (await adminC.call('createGuardian', {
      displayName: 'Parent One', phone: '+919800000101', synthetic: true,
    })).guardianId;
    ids.g2 = (await adminC.call('createGuardian', {
      displayName: 'Parent Two', phone: '+919800000102', synthetic: true,
    })).guardianId;
    await rejects(adminC.call('createGuardian', {
      displayName: 'Dup', phone: '+919800000101', synthetic: true,
    }), 'already-exists');
    await rejects(adminC.call('createGuardian', {
      displayName: 'Bad Phone', phone: '98000', synthetic: true,
    }), 'invalid-argument');
  });

  test('branch staff can read a guardian they created before any link', async () => {
    const { guardianId } = await staffC.call('createGuardian', {
      displayName: 'Staff Made', phone: '+919800000150', synthetic: true,
    });
    const g = (await db.doc(`guardians/${guardianId}`).get()).data();
    assert.deepEqual(g.branchIds, ['gachibowli']);
    const snap = await getDoc(doc(staffC.fs, 'guardians', guardianId));
    assert.equal(snap.data().displayName, 'Staff Made');
  });

  test('one guardian, two children; one child, two guardians', async () => {
    await adminC.call('linkGuardian', { studentId: ids.s1, guardianId: ids.g1, relationship: 'mother' });
    await adminC.call('linkGuardian', { studentId: ids.s2, guardianId: ids.g1, relationship: 'mother' });
    await adminC.call('linkGuardian', { studentId: ids.s1, guardianId: ids.g2, relationship: 'father' });
    await rejects(adminC.call('linkGuardian', {
      studentId: ids.s1, guardianId: ids.g1, relationship: 'mother',
    }), 'already-exists');
    const g1 = (await db.doc(`guardians/${ids.g1}`).get()).data();
    assert.deepEqual(new Set(g1.studentIds), new Set([ids.s1, ids.s2]));
    assert.deepEqual(new Set(g1.branchIds), new Set(['gachibowli', 'kondapur']));
    const s1 = (await db.doc(`students/${ids.s1}`).get()).data();
    assert.deepEqual(new Set(s1.guardianIds), new Set([ids.g1, ids.g2]));
    assert.equal((await db.doc(`guardianLinks/${ids.s1}_${ids.g2}`).get()).data().relationship, 'father');
  });

  test('guardian phone sign-in claims access and sees only linked children', async () => {
    const g = await client('guardianUser1', { props: { phoneNumber: '+919800000101' } });
    assert.deepEqual(await g.call('claimGuardianAccess', {}), { guardianId: ids.g1 });
    await g.auth.currentUser.getIdToken(true);
    assert.equal((await getDoc(doc(g.fs, 'students', ids.s1))).data().firstName, 'Testchild One');
    assert.equal((await getDoc(doc(g.fs, 'students', ids.s2))).data().firstName, 'Testparent Two');
    await assert.rejects(getDoc(doc(g.fs, 'students', ids.s3)));
    await assert.rejects(getDoc(doc(g.fs, 'guardians', ids.g2)));
    await deleteApp(g.app);
    // If the number is re-registered on a new account, the guardian record
    // stays bound to the original account until an admin re-issues it.
    await auth.deleteUser('guardianUser1');
    const other = await client('guardianUser1b', { props: { phoneNumber: '+919800000101' } });
    await rejects(other.call('claimGuardianAccess', {}), 'already-exists');
    await deleteApp(other.app);
  });

  test('an uninvited phone number gets the unapproved state', async () => {
    await rejects(guardianStranger.call('claimGuardianAccess', {}), 'not-found', /not-invited/);
  });

  test('staff accounts cannot claim guardian access', async () => {
    await rejects(staffC.call('claimGuardianAccess', {}), 'failed-precondition');
  });

  test('unlink recomputes guardian branches', async () => {
    await adminC.call('unlinkGuardian', { studentId: ids.s2, guardianId: ids.g1 });
    const g1 = (await db.doc(`guardians/${ids.g1}`).get()).data();
    assert.deepEqual(g1.studentIds, [ids.s1]);
    assert.deepEqual(g1.branchIds, ['gachibowli']);
    assert.equal((await db.doc(`guardianLinks/${ids.s2}_${ids.g1}`).get()).exists, false);
  });

  test('consent capture is refused until a version is approved', async () => {
    const g = await client('guardianUser2', { props: { phoneNumber: '+919800000102' } });
    await g.call('claimGuardianAccess', {});
    await g.auth.currentUser.getIdToken(true);
    await rejects(g.call('recordGuardianConsent', { studentId: ids.s1, version: 'v1' }),
      'failed-precondition', /consent-not-configured/);
    await deleteApp(g.app);
  });

  describe('enquiry → admission', () => {
    test('demo request → enquiry → applied → admitted', async () => {
      const guest = initializeApp({ apiKey: 'fake', projectId: PROJECT }, 'guest');
      const gf = getFunctions(guest, 'asia-south1');
      connectFunctionsEmulator(gf, '127.0.0.1', 5001);
      const submit = (d) => httpsCallable(gf, 'submitDemoRequest')(d).then((r) => r.data);
      const req = {
        courseId: 'vocal', branchId: 'gachibowli', bookingFor: 'myChild',
        contactName: 'Parent One', learnerFirstName: 'Testchild One', mobile: '9800000101', synthetic: true,
      };
      const { reference, ...rest } = await submit(req);
      // Friendly, server-made, no personal data; the document id stays internal.
      assert.match(reference, /^SMV-[A-HJ-NP-Z2-9]{6}$/);
      assert.deepEqual(rest, {});
      const found = await db.collection('demoRequests').where('reference', '==', reference).get();
      assert.equal(found.size, 1);
      const requestId = found.docs[0].id;
      assert.notEqual(requestId, reference);
      assert.equal((await db.doc(`demoReferences/${reference}`).get()).data().requestId, requestId);
      await rejects(submit(req), 'resource-exhausted');
      await rejects(submit({ ...req, synthetic: undefined, mobile: '9800000199' }), 'failed-precondition');

      // Optional preferred date and time: stored as a preference, validated.
      const soon = new Date(Date.now() + 3 * 86400000).toISOString().slice(0, 10);
      const pref = await submit({ ...req, mobile: '9800000102', preferredDate: soon, preferredTime: 'evening' });
      const prefDoc = (await db.collection('demoRequests').where('reference', '==', pref.reference).get()).docs[0].data();
      assert.equal(prefDoc.preferredDate, soon);
      assert.equal(prefDoc.preferredTime, 'evening');
      await rejects(submit({ ...req, mobile: '9800000103', preferredDate: '2020-01-01' }), 'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000104', preferredDate: '2026-02-30' }), 'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000105', preferredTime: '4pm' }), 'invalid-argument');

      // Stitch G35–G36: online, international, extras; branch dropped online.
      const online = await submit({
        ...req, mode: 'online', branchId: 'gachibowli', bookingFor: 'someoneElse',
        dialCode: '+1', mobile: '5550100200', country: 'US', timeZone: 'ET',
        preferredDays: ['sat', 'sun', 'sat'], preferredTime: 'evening',
        learnerAge: 9, email: 'Parent@Example.com', message: 'Beginner.', experience: 'beginner',
      });
      const onlineDoc = (await db.collection('demoRequests').where('reference', '==', online.reference).get()).docs[0].data();
      assert.equal(onlineDoc.mode, 'online');
      assert.equal(onlineDoc.branchId, null);
      assert.equal(onlineDoc.mobile, '+15550100200');
      assert.deepEqual(onlineDoc.preferredDays, ['sat', 'sun']);
      assert.equal(onlineDoc.email, 'parent@example.com');
      assert.equal(onlineDoc.learnerAge, 9);
      const slot = await submit({ ...req, mobile: '9800000106', preferredDays: ['sat'], preferredSlot: '3:00 PM' });
      assert.equal((await db.collection('demoRequests').where('reference', '==', slot.reference).get())
        .docs[0].data().preferredSlot, '3:00 PM');
      await rejects(submit({ ...req, mobile: '9800000107', mode: 'online', dialCode: '+7' }), 'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000108', learnerAge: 120 }), 'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000109', preferredDays: ['fun'] }), 'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000110', bookingFor: 'someoneElse', learnerFirstName: undefined }),
        'invalid-argument');
      await rejects(submit({ ...req, mobile: '9800000111', branchId: undefined }), 'invalid-argument');

      const { admissionId, status } = await staffC.call('createAdmission', {
        demoRequestId: requestId, courseId: 'vocal', branchId: 'gachibowli',
      });
      assert.equal(status, 'enquiry');
      await rejects(staffC.call('updateAdmissionStatus', { admissionId, status: 'admitted' }),
        'failed-precondition');
      await staffC.call('updateAdmissionStatus', { admissionId, status: 'demo_scheduled' });
      await staffC.call('updateAdmissionStatus', { admissionId, status: 'applied', studentId: ids.s1 });
      await staffC.call('updateAdmissionStatus', { admissionId, status: 'admitted', note: 'Synthetic test' });
      const a = (await db.doc(`admissions/${admissionId}`).get()).data();
      assert.equal(a.status, 'admitted');
      assert.equal(a.history.length, 4);
      assert.equal(a.reference, reference);
      const after = (await db.doc(`demoRequests/${requestId}`).get()).data();
      assert.equal(after.status, 'in_admission');
      assert.equal(after.reference, reference); // stable
      await deleteApp(guest);
    });

    test('guest journey: verified lookup, visit, change request', async () => {
      const guest = await client('journeyGuest', { props: { phoneNumber: '+919800000120' } });
      const other = await client('journeyOther', { props: { phoneNumber: '+919800000121' } });
      const { reference } = await guest.call('submitDemoRequest', {
        courseId: 'vocal', branchId: 'gachibowli', bookingFor: 'myChild', contactName: 'Parent Twenty',
        learnerFirstName: 'Testchild Twenty', mobile: '9800000120', learnerAge: 8,
        preferredDays: ['sat'], preferredSlot: '3:00 PM', synthetic: true,
      });
      const mine = (await guest.call('myDemoRequests', {})).requests;
      assert.equal(mine.length, 1);
      assert.equal(mine[0].reference, reference);
      assert.equal(mine[0].learnerFirstName, 'Testchild Twenty');
      assert.equal(mine[0].visit, null);
      // Another number sees nothing and cannot touch it; no phone, no lookup.
      assert.deepEqual((await other.call('myDemoRequests', {})).requests, []);
      await rejects(staffC.call('myDemoRequests', {}), 'unauthenticated');
      await rejects(other.call('requestVisitChange', { reference, kind: 'cancel' }), 'not-found');
      // Nothing confirmed yet: no change request.
      await rejects(guest.call('requestVisitChange', { reference, kind: 'cancel' }), 'failed-precondition');

      const requestId = (await db.collection('demoRequests').where('reference', '==', reference).get()).docs[0].id;
      const soon = new Date(Date.now() + 2 * 86400000).toISOString().slice(0, 10);
      await rejects(staffC.call('scheduleDemoVisit', {
        demoRequestId: requestId, date: soon, time: '3:00 PM', branchId: 'miyapur',
      }), 'permission-denied');
      await rejects(guest.call('scheduleDemoVisit', {
        demoRequestId: requestId, date: soon, time: '3:00 PM', branchId: 'gachibowli',
      }), 'permission-denied');
      await staffC.call('scheduleDemoVisit', {
        demoRequestId: requestId, date: soon, time: '3:00 PM', branchId: 'gachibowli',
      });
      assert.equal((await guest.call('myDemoRequests', {})).requests[0].visit.status, 'confirmed');

      const { changeRequest } = await guest.call('requestVisitChange', {
        reference, kind: 'reschedule', branchId: 'kondapur', day: 'sun', time: '10:15 AM', reason: 'Travel',
      });
      assert.equal(changeRequest.status, 'pending');
      await rejects(guest.call('requestVisitChange', { reference, kind: 'reschedule', branchId: 'x' }),
        'invalid-argument');
      assert.equal((await guest.call('myDemoRequests', {})).requests[0].changeRequest.day, 'sun');

      await staffC.call('setDemoVisitStatus', { demoRequestId: requestId, status: 'completed' });
      const done = (await guest.call('myDemoRequests', {})).requests[0];
      assert.equal(done.visit.status, 'completed');
      assert.equal(done.changeRequest, null);
      await deleteApp(guest.app);
      await deleteApp(other.app);
    });

    test('admission needs a linked guardian', async () => {
      const { admissionId } = await adminC.call('createAdmission', {
        studentId: ids.s3, courseId: 'keyboard', branchId: 'miyapur',
      });
      await rejects(adminC.call('updateAdmissionStatus', { admissionId, status: 'admitted' }),
        'failed-precondition', /guardian/);
    });

    test('staff cannot move another branch’s admission', async () => {
      const { admissionId } = await adminC.call('createAdmission', {
        studentId: ids.s2, courseId: 'violin', branchId: 'kondapur',
      });
      await rejects(staffC.call('updateAdmissionStatus', { admissionId, status: 'closed' }),
        'permission-denied');
    });
  });
});

describe('account status and sessions', () => {
  test('a disabled account is refused by every privileged function', async () => {
    const t = await client('staff2', { claims: { role: 'staff', branches: ['miyapur'] } });
    const { studentId } = await adminC.call('createStudent', {
      firstName: 'Mira', lastName: 'Test', branchId: 'miyapur', courseIds: ['vocal'], synthetic: true,
    });
    const record = doc(t.fs, 'students', studentId);
    await getDoc(record);
    await adminC.call('setAccountDisabled', { uid: 'staff2', disabled: true });
    await rejects(t.call('createStudent', {
      firstName: 'Syn', lastName: 'Thetic', branchId: 'miyapur', courseIds: ['vocal'], synthetic: true,
    }), 'permission-denied', /account-disabled/);
    // Same, still-unexpired ID token: reads are blocked too.
    await assert.rejects(getDoc(record), /permission/i);
    await adminC.call('setAccountDisabled', { uid: 'staff2', disabled: false });
    await getDoc(record);
    await deleteApp(t.app);
  });

  test('admin actions need a sign-in from the last hour', async () => {
    // Unsigned token with an old auth_time: the emulator accepts these.
    const call = async (authTime) => {
      const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
      const now = Math.floor(Date.now() / 1000);
      const token = `${b64({ alg: 'none', typ: 'JWT' })}.${b64({
        iss: `https://securetoken.google.com/${PROJECT}`, aud: PROJECT, sub: 'admin1', user_id: 'admin1',
        iat: now, exp: now + 3600, auth_time: authTime, role: 'admin', firebase: { sign_in_provider: 'password' },
      })}.`;
      const r = await fetch(`http://127.0.0.1:5001/${PROJECT}/asia-south1/setAccountDisabled`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ data: { uid: 'admin1', disabled: true } }),
      });
      return (await r.json()).error?.message;
    };
    const now = Math.floor(Date.now() / 1000);
    assert.equal(await call(now - 2 * 3600), 'reauth-required');
    // Recent sign-in gets past the freshness check (then refuses self-disable).
    assert.equal(await call(now - 60), 'You cannot disable your own account.');
  });

  test('admins cannot disable themselves', async () => {
    await rejects(adminC.call('setAccountDisabled', { uid: 'admin1', disabled: true }),
      'failed-precondition');
  });

  test('every privileged change is audited', async () => {
    const actions = (await db.collection('auditLogs').get()).docs.map((d) => d.data().action);
    for (const a of ['staff.invited', 'student.created', 'guardian.created', 'guardian.linked',
      'guardian.unlinked', 'guardian.activated', 'admission.created', 'admission.status',
      'account.disabled', 'demoRequest.created']) {
      assert.ok(actions.includes(a), a);
    }
  });

  test('signed-out callers are rejected', async () => {
    const c = await client('tmp1', { claims: { role: 'admin' } });
    await signOut(c.auth);
    await rejects(c.call('createGuardian', { displayName: 'X Y', phone: '+919800000777', synthetic: true }),
      'unauthenticated');
    await deleteApp(c.app);
  });
});
