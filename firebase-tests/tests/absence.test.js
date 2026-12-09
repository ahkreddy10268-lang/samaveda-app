// Absence reports, running-late notices and make-up classes (D90 step 4).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { collection, doc, getDoc, getDocs, limit, orderBy, query, where } from 'firebase/firestore';
import { client, db, readable, rejects, seedClass, today } from './helpers.js';

const plus = (days) => new Date(Date.now() + 330 * 60000 + days * 86400000).toISOString().slice(0, 10);
let cls; let other; let parent; let stranger; let staff; let farStaff; let teacher; let testchild1;
const sid = (batchId, d) => `${batchId}_${d}`;

async function session(batchId, d, studentIds, extra = {}) {
  await db.doc(`sessions/${sid(batchId, d)}`).set({
    batchId, date: d, branchId: 'gachibowli', courseId: 'vocal', name: 'Vocal Beginners B',
    startTime: '17:30', durationMin: 45, teacherUid: 'ateach', studentIds, status: 'scheduled', ...extra,
  });
}

before(async () => {
  cls = await seedClass('ab', 'ateach', ['testchild1', 'testparent2']);
  // A second vocal batch at the same branch with room for make-ups.
  other = (await seedClass('ab2', 'ateach', ['kiran'])).batchId;
  for (const d of [plus(-1), today(), plus(2)]) await session(cls.batchId, d, cls.ids);
  await session(other, plus(3), ['ab2-kiran']);
  await session(other, plus(4), ['ab2-kiran'], { courseId: 'violin' });
  parent = await client('aparent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  stranger = await client('aparent2', { role: 'guardian', guardianId: 'g-nobody' });
  staff = await client('astaff', { role: 'staff', branches: ['gachibowli'] });
  farStaff = await client('astaff2', { role: 'staff', branches: ['miyapur'] });
  teacher = await client('ateach', { role: 'teacher', branches: ['gachibowli'] });
  testchild1 = await client('aasha', { role: 'student', studentId: cls.ids[0] });
});
after(async () => {
  for (const c of [parent, stranger, staff, farStaff, teacher, testchild1]) await deleteApp(c.app);
});

describe('reportAbsence / undoAbsence', () => {
  const report = (extra = {}) => ({ studentId: cls.ids[0], sessionId: sid(cls.batchId, plus(2)), ...extra });

  test('only a linked guardian, only upcoming classes', async () => {
    await rejects(stranger.call('reportAbsence', report()), 'permission-denied');
    await rejects(testchild1.call('reportAbsence', report()), 'permission-denied');
    await rejects(parent.call('reportAbsence', report({ sessionId: sid(cls.batchId, plus(-1)) })), 'failed-precondition');
    await rejects(parent.call('reportAbsence', report({ reason: 'bored' })), 'invalid-argument');
  });

  test('teacher sees the notice; family sees the copy; undo removes both', async () => {
    const r = await parent.call('reportAbsence', report({ reason: 'unwell', wantsMakeup: true }));
    assert.ok(r.undoUntil > Date.now());
    const s = (await db.doc(`sessions/${sid(cls.batchId, plus(2))}`).get()).data();
    assert.deepEqual(s.notices[cls.ids[0]], { kind: 'absent', reason: 'unwell', name: 'testchild1 Test' });
    assert.ok((await getDoc(doc(parent.fs, `students/${cls.ids[0]}/absences/${sid(cls.batchId, plus(2))}`))).exists());
    await parent.call('undoAbsence', report());
    const after = (await db.doc(`sessions/${sid(cls.batchId, plus(2))}`).get()).data();
    assert.equal(after.notices[cls.ids[0]], undefined);
    assert.equal((await db.doc(`students/${cls.ids[0]}/absences/${sid(cls.batchId, plus(2))}`).get()).exists, false);
    await rejects(parent.call('undoAbsence', report()), 'not-found');
  });

  test('undo after 10 seconds is refused', async () => {
    await parent.call('reportAbsence', report());
    await db.doc(`absenceReports/${sid(cls.batchId, plus(2))}_${cls.ids[0]}`).update({ undoUntil: Date.now() - 1 });
    await rejects(parent.call('undoAbsence', report()), 'failed-precondition', /undo-expired/);
  });

  test('branch queue readable by own-branch staff only', async () => {
    const id = `${sid(cls.batchId, plus(2))}_${cls.ids[0]}`;
    assert.equal(await readable(getDoc(doc(staff.fs, `absenceReports/${id}`))), true);
    assert.equal(await readable(getDoc(doc(farStaff.fs, `absenceReports/${id}`))), false);
    assert.equal(await readable(getDoc(doc(parent.fs, `absenceReports/${id}`))), false);
    assert.equal(await readable(getDocs(collection(stranger.fs, `students/${cls.ids[0]}/absences`))), false);
  });
});

describe('reportLate', () => {
  test("today's class only, set minutes", async () => {
    const today_ = sid(cls.batchId, today());
    await rejects(parent.call('reportLate', { studentId: cls.ids[0], sessionId: sid(cls.batchId, plus(2)), minutes: 10 }), 'failed-precondition');
    await rejects(parent.call('reportLate', { studentId: cls.ids[0], sessionId: today_, minutes: 7 }), 'invalid-argument');
    await parent.call('reportLate', { studentId: cls.ids[0], sessionId: today_, minutes: 10 });
    const s = (await getDoc(doc(teacher.fs, `sessions/${today_}`))).data();
    assert.equal(s.notices[cls.ids[0]].minutes, 10);
  });
});

describe('make-ups', () => {
  const missed = () => sid(cls.batchId, plus(-1));

  test('slots: same course, same branch, with room, not my own class', async () => {
    const { slots } = await parent.call('listMakeupSlots', { studentId: cls.ids[0], missedSessionId: missed() });
    assert.deepEqual(slots.map((s) => s.sessionId), [sid(other, plus(3))]);
    assert.equal(slots[0].placesLeft, 7);
  });

  test('request → staff confirm adds the student to that class', async () => {
    const req = { studentId: cls.ids[0], missedSessionId: missed(), sessionId: sid(other, plus(3)) };
    await rejects(parent.call('requestMakeup', { ...req, sessionId: sid(other, plus(4)) }), 'invalid-argument');
    const { requestId } = await parent.call('requestMakeup', req);
    await rejects(parent.call('requestMakeup', req), 'already-exists');
    assert.equal((await getDoc(doc(parent.fs, `students/${cls.ids[0]}/makeups/${missed()}`))).data().status, 'requested');
    await rejects(farStaff.call('decideMakeup', { requestId, action: 'confirm' }), 'permission-denied');
    await rejects(parent.call('decideMakeup', { requestId, action: 'confirm' }), 'permission-denied');
    await staff.call('decideMakeup', { requestId, action: 'confirm' });
    const s = (await db.doc(`sessions/${sid(other, plus(3))}`).get()).data();
    assert.ok(s.studentIds.includes(cls.ids[0]));
    assert.equal(s.makeupNames[cls.ids[0]], 'testchild1 Test');
    assert.equal((await getDoc(doc(testchild1.fs, `students/${cls.ids[0]}/makeups/${missed()}`))).data().status, 'confirmed');
    await rejects(staff.call('decideMakeup', { requestId, action: 'decline' }), 'failed-precondition');
  });

  test('decline with a note; full class refused', async () => {
    const req = { studentId: cls.ids[1], missedSessionId: missed(), sessionId: sid(other, plus(3)) };
    const testparent2 = await client('aravi-p', { role: 'guardian', guardianId: `g-${cls.ids[1]}` });
    const { requestId } = await testparent2.call('requestMakeup', req);
    await db.doc(`batches/${other}`).update({ capacity: 2 });
    await rejects(staff.call('decideMakeup', { requestId, action: 'confirm' }), 'resource-exhausted', /class-full/);
    await staff.call('decideMakeup', { requestId, action: 'decline', note: 'Please try Saturday.' });
    const m = (await getDoc(doc(testparent2.fs, `students/${cls.ids[1]}/makeups/${missed()}`))).data();
    assert.equal(m.status, 'declined');
    assert.equal(m.note, 'Please try Saturday.');
    await deleteApp(testparent2.app);
  });
});

describe("the app's list queries", () => {
  test('family lists, staff queue', async () => {
    const id = cls.ids[0];
    assert.equal(await readable(getDocs(collection(parent.fs, `students/${id}/absences`))), true);
    assert.equal(await readable(getDocs(query(collection(testchild1.fs, `students/${id}/makeups`), orderBy('createdAt', 'desc'), limit(20)))), true);
    const queue = (c, branches) => getDocs(query(collection(c.fs, 'makeupRequests'), where('branchId', 'in', branches), where('status', '==', 'requested')));
    assert.equal(await readable(queue(staff, ['gachibowli'])), true);
    assert.equal(await readable(queue(farStaff, ['miyapur'])), true);
    assert.equal(await readable(queue(farStaff, ['gachibowli'])), false);
  });
});
