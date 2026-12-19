// Stitch C01–C12 admission requests and P08–P12 payment claims (owner
// decisions 2026-12-19: real requests; claims verified by admins only).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { doc, getDoc } from 'firebase/firestore';
import { auth, client, db, rejects, seedClass, today } from './helpers.js';

/** A guest whose ID token carries a verified phone number. */
async function guest(uid, phoneNumber) {
  try { await auth.getUser(uid); } catch { await auth.createUser({ uid, phoneNumber }); }
  return client(uid, {});
}

let fam; let stranger; let staff; let adminC; let cls; let parent; let other;

before(async () => {
  fam = await guest('apGuest', '+919800000140');
  stranger = await guest('apStranger', '+919800000141');
  staff = await client('apStaff', { role: 'staff', branches: ['gachibowli'] });
  adminC = await client('apAdmin', { role: 'admin' });
  cls = await seedClass('ap', 'apTeach', ['testchild1']);
  parent = await client('apParent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  other = await client('apParent2', { role: 'guardian', guardianId: 'g-nobody' });
});
after(async () => {
  for (const c of [fam, stranger, staff, adminC, parent, other]) await deleteApp(c.app);
});

describe('submitAdmissionRequest', () => {
  test('only the verified family; one open request; staff can follow up', async () => {
    const { reference } = await fam.call('submitDemoRequest', {
      courseId: 'violin', branchId: 'gachibowli', bookingFor: 'myChild', contactName: 'Parent Forty',
      learnerFirstName: 'Testchild Forty', mobile: '9800000140', preferredDays: ['sat'], synthetic: true,
    });
    const req = {
      reference, mode: 'inPerson', branchId: 'gachibowli', preferredDays: ['sat', 'sun'],
      preferredTime: 'evening', learnerFirstName: 'Testchild', learnerLastName: 'Forty',
      learnerAge: 9, synthetic: true,
    };
    await rejects(stranger.call('submitAdmissionRequest', req), 'not-found');
    await rejects(fam.call('submitAdmissionRequest', { ...req, synthetic: false }), 'failed-precondition');
    await rejects(fam.call('submitAdmissionRequest', { ...req, preferredDays: [] }), 'invalid-argument');
    await rejects(fam.call('submitAdmissionRequest', { ...req, branchId: 'mars' }), 'invalid-argument');
    assert.equal((await fam.call('submitAdmissionRequest', req)).status, 'applied');
    await rejects(fam.call('submitAdmissionRequest', req), 'already-exists');

    const a = (await db.collection('admissions').where('reference', '==', reference).get()).docs[0];
    assert.equal(a.data().source, 'family');
    assert.equal(a.data().courseId, 'violin');
    assert.equal(a.data().request.preferredTime, 'evening');

    // C11: follow-up with a note the family can read.
    await staff.call('updateAdmissionStatus', {
      admissionId: a.id, status: 'follow_up', note: 'Please confirm the Saturday slot.',
    });
    const mine = (await fam.call('myDemoRequests', {})).requests[0];
    assert.equal(mine.admissionStatus, 'follow_up');
    assert.equal(mine.admissionNote, 'Please confirm the Saturday slot.');
    await staff.call('updateAdmissionStatus', { admissionId: a.id, status: 'closed', note: 'Batch full.' });
    // Once closed, the family may ask again.
    assert.equal((await fam.call('submitAdmissionRequest', req)).status, 'applied');
  });
});

describe('payment claims', () => {
  const invoiceId = () => `${cls.ids[0]}_2026-11`;
  const claim = (extra = {}) => ({
    invoiceId: invoiceId(), method: 'upi', reference: 'UPI123456', paidOn: today(), ...extra,
  });

  test('family claims; only admins accept or reject', async () => {
    // Kondapur keeps this test off the Gachibowli receipt counter (fees.test).
    await db.doc(`students/${cls.ids[0]}`).update({ branchId: 'kondapur' });
    await adminC.call('createInvoice', {
      studentId: cls.ids[0], period: '2026-11', amountPaise: 250000, dueDate: '2026-11-10',
    });
    await rejects(other.call('submitPaymentClaim', claim()), 'not-found');
    await rejects(staff.call('submitPaymentClaim', claim()), 'permission-denied');
    await rejects(parent.call('submitPaymentClaim', claim({ method: 'cash' })), 'invalid-argument');
    await rejects(parent.call('submitPaymentClaim', claim({ paidOn: '2099-01-01' })), 'invalid-argument');
    assert.equal((await parent.call('submitPaymentClaim', claim())).status, 'submitted');
    await rejects(parent.call('submitPaymentClaim', claim()), 'failed-precondition', /already-submitted/);

    // P12: rejected with a reason; the family can send it again.
    // Branch staff never verify payments, even in their own branch.
    await db.doc(`invoices/${invoiceId()}`).update({ branchId: 'gachibowli' });
    await rejects(staff.call('decidePaymentClaim', { invoiceId: invoiceId(), accept: true }),
      'permission-denied');
    await db.doc(`invoices/${invoiceId()}`).update({ branchId: 'kondapur' });
    await rejects(adminC.call('decidePaymentClaim', { invoiceId: invoiceId(), accept: false }),
      'invalid-argument');
    await adminC.call('decidePaymentClaim', {
      invoiceId: invoiceId(), accept: false, reason: 'Reference not found in the bank statement.',
    });
    const rejected = (await db.doc(`invoices/${invoiceId()}`).get()).data();
    assert.equal(rejected.status, 'rejected');
    assert.equal(rejected.rejection.reason, 'Reference not found in the bank statement.');
    await parent.call('submitPaymentClaim', claim({ reference: 'UPI654321' }));

    // P10: accepted claims issue the receipt like a desk payment.
    const r = await adminC.call('decidePaymentClaim', { invoiceId: invoiceId(), accept: true });
    assert.equal(r.status, 'paid');
    assert.match(r.receiptNumber, /^SMV-KON-\d{4}-0001$/);
    const paid = (await db.doc(`invoices/${invoiceId()}`).get()).data();
    assert.equal(paid.status, 'paid');
    assert.equal((await db.doc(`receipts/${r.receiptNumber}`).get()).data().method, 'upi');
    await rejects(adminC.call('decidePaymentClaim', { invoiceId: invoiceId(), accept: true }),
      'failed-precondition', /no-claim/);
  });
});

describe('setGuardianLearner', () => {
  test('admins mark a parent as also a learner; the parent can read it', async () => {
    const gid = 'g-ap-learner';
    await db.collection('guardians').doc(gid).set({
      displayName: 'Parent AP', phone: '+919800000199', status: 'active',
      studentIds: [], branchIds: ['gachibowli'], synthetic: true,
    });
    const learnerParent = await client('apLearner', { role: 'guardian', guardianId: gid });
    await rejects(staff.call('setGuardianLearner', { guardianId: gid, learner: true }), 'permission-denied');
    await rejects(adminC.call('setGuardianLearner', { guardianId: 'g-none', learner: true }), 'not-found');
    assert.equal((await adminC.call('setGuardianLearner', { guardianId: gid, learner: true })).learner, true);
    const mine = await getDoc(doc(learnerParent.fs, 'guardians', gid));
    assert.equal(mine.data().learner, true);
    await adminC.call('setGuardianLearner', { guardianId: gid, learner: false });
    assert.equal((await db.collection('guardians').doc(gid).get()).data().learner, false);
    await deleteApp(learnerParent.app);
  });
});
