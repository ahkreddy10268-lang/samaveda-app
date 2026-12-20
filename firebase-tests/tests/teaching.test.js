// Teaching structure (D90): batches, enrolment, sessions, attendance —
// functions against the emulators, plus the read rules for each role.
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import adminApp from 'firebase-admin';
import { initializeApp, deleteApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, signInWithCustomToken } from 'firebase/auth';
import {
  collection, connectFirestoreEmulator, doc, getDoc, getDocs, getFirestore, limit, orderBy, query, where,
} from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

const PROJECT = 'demo-samaveda';
process.env.GCLOUD_PROJECT = PROJECT;
if (!adminApp.apps.length) adminApp.initializeApp({ projectId: PROJECT });
const auth = adminApp.auth();
const db = adminApp.firestore();

let n = 0;
async function client(uid, claims, props = {}) {
  try { await auth.getUser(uid); } catch { await auth.createUser({ uid, ...props }); }
  await auth.setCustomUserClaims(uid, claims);
  const app = initializeApp({ apiKey: 'fake', projectId: PROJECT }, `t${n++}`);
  const a = getAuth(app);
  connectAuthEmulator(a, 'http://127.0.0.1:9099', { disableWarnings: true });
  const f = getFunctions(app, 'asia-south1');
  connectFunctionsEmulator(f, '127.0.0.1', 5001);
  const fs = getFirestore(app);
  connectFirestoreEmulator(fs, '127.0.0.1', 8080);
  await signInWithCustomToken(a, await auth.createCustomToken(uid));
  return { app, fs, call: (name, data) => httpsCallable(f, name)(data).then((r) => r.data) };
}
const rejects = (p, code, message) => assert.rejects(p, (e) => {
  assert.equal(e.code, `functions/${code}`, e.message);
  if (message) assert.match(e.message, message);
  return true;
});
const readable = (p) => p.then(() => true, (e) => { assert.equal(e.code, 'permission-denied'); return false; });
const today = new Date(Date.now() + 330 * 60000).toISOString().slice(0, 10);
const allDays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

let adminC; let staffC; let otherStaff; let teacherC; let otherTeacher; let guardianC; let otherGuardian; let studentC;
const ids = {};

before(async () => {
  adminC = await client('tadmin', { role: 'admin' });
  staffC = await client('tstaff', { role: 'staff', branches: ['gachibowli'] });
  otherStaff = await client('tstaff2', { role: 'staff', branches: ['kondapur'] });
  teacherC = await client('tteach', { role: 'teacher', branches: ['gachibowli'] });
  otherTeacher = await client('tteach2', { role: 'teacher', branches: ['gachibowli'] });
  await db.doc('users/tteach').set({ role: 'teacher', branches: ['gachibowli'] });
  await db.doc('users/tteach2').set({ role: 'teacher', branches: ['gachibowli'] });
  await db.doc('users/tkond').set({ role: 'teacher', branches: ['kondapur'] });

  ids.s1 = (await staffC.call('createStudent', {
    firstName: 'Testchild One', lastName: 'Teachtest', branchId: 'gachibowli', courseIds: ['vocal'], synthetic: true,
  })).studentId;
  ids.s2 = (await staffC.call('createStudent', {
    firstName: 'Testparent Two', lastName: 'Teachtest', branchId: 'gachibowli', courseIds: ['vocal'], synthetic: true,
  })).studentId;
  ids.s3 = (await staffC.call('createStudent', {
    firstName: 'Testchild Two', lastName: 'Teachtest', branchId: 'gachibowli', courseIds: ['violin'], synthetic: true,
  })).studentId;
  await db.doc(`students/${ids.s1}`).update({ guardianIds: ['tg1'] });
  guardianC = await client('tguard', { role: 'guardian', guardianId: 'tg1' });
  otherGuardian = await client('tguard2', { role: 'guardian', guardianId: 'tg2' });
  studentC = await client('tstud', { role: 'student', studentId: ids.s1 });
});
after(async () => {
  for (const c of [adminC, staffC, otherStaff, teacherC, otherTeacher, guardianC, otherGuardian, studentC]) {
    await deleteApp(c.app);
  }
});

describe('batches', () => {
  const base = () => ({
    name: 'Vocal Beginners B', branchId: 'gachibowli', courseId: 'vocal', level: 'beginners',
    days: allDays, startTime: '17:30', durationMin: 45, capacity: 2, teacherUid: 'tteach', synthetic: true,
  });

  test('validates input, branch, teacher and synthetic flag', async () => {
    await rejects(staffC.call('createBatch', { ...base(), synthetic: false }), 'failed-precondition', /live-data-disabled/);
    await rejects(otherStaff.call('createBatch', base()), 'permission-denied');
    await rejects(staffC.call('createBatch', { ...base(), level: 'expert' }), 'invalid-argument');
    await rejects(staffC.call('createBatch', { ...base(), startTime: '25:00' }), 'invalid-argument');
    await rejects(staffC.call('createBatch', { ...base(), capacity: 0 }), 'invalid-argument');
    await rejects(staffC.call('createBatch', { ...base(), teacherUid: 'tkond' }), 'invalid-argument');
    await rejects(teacherC.call('createBatch', base()), 'permission-denied');
  });

  test('staff create a batch; days are stored in week order', async () => {
    ids.b1 = (await staffC.call('createBatch', { ...base(), days: ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'] })).batchId;
    const b = (await db.doc(`batches/${ids.b1}`).get()).data();
    assert.deepEqual(b.days, allDays);
    assert.deepEqual(b.studentIds, []);
    assert.equal(b.teacherUid, 'tteach');
  });

  test('sessions are generated once per day and never duplicated', async () => {
    assert.equal((await staffC.call('generateSessions', { batchId: ids.b1, weeks: 1 })).created, 7);
    assert.equal((await staffC.call('generateSessions', { batchId: ids.b1, weeks: 1 })).created, 0);
    await rejects(otherStaff.call('generateSessions', { batchId: ids.b1, weeks: 1 }), 'permission-denied');
    const s = (await db.doc(`sessions/${ids.b1}_${today}`).get()).data();
    assert.equal(s.status, 'scheduled');
  });
});

describe('enrolment', () => {
  test('enrols, copies the schedule, links the teacher and updates upcoming sessions', async () => {
    await adminC.call('enrolStudent', { studentId: ids.s1, batchId: ids.b1 });
    const e = (await db.doc(`students/${ids.s1}/enrolments/${ids.b1}`).get()).data();
    assert.equal(e.name, 'Vocal Beginners B');
    assert.equal(e.startTime, '17:30');
    assert.ok((await db.doc(`students/${ids.s1}`).get()).data().teacherUids.includes('tteach'));
    assert.deepEqual((await db.doc(`sessions/${ids.b1}_${today}`).get()).data().studentIds, [ids.s1]);
  });

  test('refuses duplicates, other courses, other branches and full batches', async () => {
    await rejects(staffC.call('enrolStudent', { studentId: ids.s1, batchId: ids.b1 }), 'already-exists');
    await rejects(staffC.call('enrolStudent', { studentId: ids.s3, batchId: ids.b1 }), 'failed-precondition');
    await rejects(otherStaff.call('enrolStudent', { studentId: ids.s2, batchId: ids.b1 }), 'permission-denied');
    await staffC.call('enrolStudent', { studentId: ids.s2, batchId: ids.b1 });
    const extra = (await staffC.call('createStudent', {
      firstName: 'Testchild Three', lastName: 'Teachtest', branchId: 'gachibowli', courseIds: ['vocal'], synthetic: true,
    })).studentId;
    await rejects(staffC.call('enrolStudent', { studentId: extra, batchId: ids.b1 }), 'resource-exhausted', /batch-full/);
  });
});

describe('attendance', () => {
  const sid = () => `${ids.b1}_${today}`;

  test('only the class teacher, admins or branch staff mark it', async () => {
    await rejects(otherTeacher.call('markAttendance', { sessionId: sid(), marks: {} }), 'permission-denied');
    await rejects(otherStaff.call('markAttendance', { sessionId: sid(), marks: {} }), 'permission-denied');
    await rejects(guardianC.call('markAttendance', { sessionId: sid(), marks: {} }), 'permission-denied');
  });

  test('rejects unknown students, bad marks and future classes', async () => {
    await rejects(teacherC.call('markAttendance', { sessionId: sid(), marks: { [ids.s3]: 'absent' } }), 'invalid-argument');
    await rejects(teacherC.call('markAttendance', { sessionId: sid(), marks: { [ids.s1]: 'excused' } }), 'invalid-argument');
    const future = (await db.collection('sessions').where('batchId', '==', ids.b1).get()).docs
      .map((d) => d.id).find((id) => id > sid());
    await rejects(teacherC.call('markAttendance', { sessionId: future, marks: {} }), 'failed-precondition');
  });

  test('everyone starts present; one tap marks an absence', async () => {
    const counts = await teacherC.call('markAttendance', { sessionId: sid(), marks: { [ids.s2]: 'absent' } });
    assert.deepEqual(counts, { present: 1, late: 0, absent: 1 });
    assert.equal((await db.doc(`students/${ids.s1}/attendance/${sid()}`).get()).data().status, 'present');
    assert.equal((await db.doc(`students/${ids.s2}/attendance/${sid()}`).get()).data().status, 'absent');
    assert.equal((await db.doc(`sessions/${sid()}`).get()).data().status, 'done');
    const logs = await db.collection('auditLogs').where('action', '==', 'attendance.marked').get();
    assert.ok(logs.size >= 1);
  });
});

describe('changing a session', () => {
  const upcoming = async () => (await db.collection('sessions').where('batchId', '==', ids.b1).get()).docs
    .map((d) => d.id).filter((id) => id > `${ids.b1}_${today}`).sort();

  test('only admins and own-branch staff; a reason is required', async () => {
    const [first] = await upcoming();
    await rejects(teacherC.call('changeSession', { sessionId: first, action: 'cancel', reason: 'Holiday' }), 'permission-denied');
    await rejects(otherStaff.call('changeSession', { sessionId: first, action: 'cancel', reason: 'Holiday' }), 'permission-denied');
    await rejects(staffC.call('changeSession', { sessionId: first, action: 'cancel', reason: '' }), 'invalid-argument');
    await rejects(staffC.call('changeSession', { sessionId: first, action: 'pause', reason: 'Holiday' }), 'invalid-argument');
  });

  test('cancel keeps the reason; a cancelled class takes no attendance and cannot change again', async () => {
    const [first] = await upcoming();
    await staffC.call('changeSession', { sessionId: first, action: 'cancel', reason: 'Festival holiday', replacementPending: true });
    const s = (await db.doc(`sessions/${first}`).get()).data();
    assert.equal(s.status, 'cancelled');
    assert.equal(s.change.reason, 'Festival holiday');
    assert.equal(s.change.replacementPending, true);
    await rejects(staffC.call('changeSession', { sessionId: first, action: 'cancel', reason: 'Again' }), 'failed-precondition');
    await db.doc(`sessions/${first}`).update({ date: today }); // make it "today" to reach the attendance guard
    await rejects(teacherC.call('markAttendance', { sessionId: first, marks: {} }), 'failed-precondition', /cancelled/);
  });

  test('move changes date and time, refuses past dates and clashes', async () => {
    const [, second, third] = await upcoming();
    const thirdDate = (await db.doc(`sessions/${third}`).get()).data().date;
    await rejects(adminC.call('changeSession', { sessionId: second, action: 'move', reason: 'Teacher away', date: '2020-01-01', startTime: '18:00' }), 'invalid-argument');
    await rejects(adminC.call('changeSession', { sessionId: second, action: 'move', reason: 'Teacher away', date: thirdDate, startTime: '18:00' }), 'already-exists');
    const far = new Date(Date.now() + 330 * 60000 + 40 * 86400000).toISOString().slice(0, 10);
    await adminC.call('changeSession', { sessionId: second, action: 'move', reason: 'Teacher away', date: far, startTime: '18:00' });
    const s = (await db.doc(`sessions/${second}`).get()).data();
    assert.equal(s.date, far);
    assert.equal(s.startTime, '18:00');
    assert.equal(s.change.kind, 'move');
    assert.equal(s.status, 'scheduled');
  });
});

describe('read rules', () => {
  test('batches: admin, own-branch staff and the class teacher only', async () => {
    const p = () => `batches/${ids.b1}`;
    assert.ok(await readable(getDoc(doc(adminC.fs, p()))));
    assert.ok(await readable(getDoc(doc(staffC.fs, p()))));
    assert.ok(await readable(getDoc(doc(teacherC.fs, p()))));
    assert.equal(await readable(getDoc(doc(otherStaff.fs, p()))), false);
    assert.equal(await readable(getDoc(doc(otherTeacher.fs, p()))), false);
    assert.equal(await readable(getDoc(doc(guardianC.fs, p()))), false);
  });

  test('sessions: enrolled student yes, other families no', async () => {
    const p = () => `sessions/${ids.b1}_${today}`;
    assert.ok(await readable(getDoc(doc(studentC.fs, p()))));
    assert.ok(await readable(getDoc(doc(teacherC.fs, p()))));
    assert.equal(await readable(getDoc(doc(otherTeacher.fs, p()))), false);
    assert.equal(await readable(getDoc(doc(otherGuardian.fs, p()))), false);
  });

  test("a child's enrolments and attendance: own family, student and teacher", async () => {
    const att = () => collection(guardianC.fs, `students/${ids.s1}/attendance`);
    assert.equal((await getDocs(att())).size, 1);
    assert.ok(await readable(getDocs(collection(studentC.fs, `students/${ids.s1}/enrolments`))));
    assert.ok(await readable(getDocs(collection(teacherC.fs, `students/${ids.s1}/attendance`))));
    assert.equal(await readable(getDocs(collection(otherGuardian.fs, `students/${ids.s1}/attendance`))), false);
    assert.equal(await readable(getDocs(collection(studentC.fs, `students/${ids.s2}/attendance`))), false);
    assert.equal(await readable(getDocs(collection(otherTeacher.fs, `students/${ids.s1}/enrolments`))), false);
    assert.equal(await readable(getDocs(collection(otherStaff.fs, `students/${ids.s1}/attendance`))), false);
  });

  test("the teacher app's list queries are allowed (Calendar, roster)", async () => {
    const week = query(collection(teacherC.fs, 'sessions'), where('teacherUid', '==', 'tteach'),
      where('date', '>=', today), where('date', '<=', '9999-12-31'), orderBy('date'));
    assert.ok((await getDocs(week)).size >= 1);
    const roster = query(collection(teacherC.fs, 'students'), where('teacherUids', 'array-contains', 'tteach'));
    assert.equal((await getDocs(roster)).size, 2);
    const others = query(collection(otherTeacher.fs, 'sessions'), where('teacherUid', '==', 'tteach'));
    assert.equal(await readable(getDocs(others)), false);
  });

  test("the family app's queries are allowed for the child's family and the child only", async () => {
    const enrol = (fs, id) => query(collection(fs, `students/${id}/enrolments`), where('status', '==', 'active'));
    const marks = (fs, id) => query(collection(fs, `students/${id}/attendance`), orderBy('date', 'desc'), limit(60));
    assert.equal((await getDocs(enrol(guardianC.fs, ids.s1))).size, 1);
    assert.equal((await getDocs(marks(guardianC.fs, ids.s1))).size, 1);
    assert.equal((await getDocs(enrol(studentC.fs, ids.s1))).size, 1);
    assert.equal((await getDocs(marks(studentC.fs, ids.s1))).size, 1);
    assert.equal(await readable(getDocs(marks(otherGuardian.fs, ids.s1))), false);
    assert.equal(await readable(getDocs(enrol(studentC.fs, ids.s2))), false);
  });

  test('nobody writes these records directly', async () => {
    const { setDoc } = await import('firebase/firestore');
    assert.equal(await readable(setDoc(doc(adminC.fs, `batches/${ids.b1}`), { capacity: 99 })), false);
    assert.equal(await readable(setDoc(doc(teacherC.fs, `students/${ids.s1}/attendance/x`), { status: 'present' })), false);
  });
});
