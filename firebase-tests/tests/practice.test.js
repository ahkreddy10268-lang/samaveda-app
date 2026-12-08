// Practice tasks, practice logs and observations (D90 step 3).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { collection, doc, getDoc, getDocs, limit, orderBy, query, where } from 'firebase/firestore';
import { client, db, readable, rejects, seedClass, today } from './helpers.js';

let teacher; let other; let staff; let testchild1; let testparent2; let parent; let otherParent; let adminC;
let cls;

before(async () => {
  cls = await seedClass('pr', 'pteach', ['testchild1', 'testparent2']);
  await db.doc('users/pteach2').set({ role: 'teacher', branches: ['gachibowli'] });
  teacher = await client('pteach', { role: 'teacher', branches: ['gachibowli'] });
  other = await client('pteach2', { role: 'teacher', branches: ['gachibowli'] });
  staff = await client('pstaff', { role: 'staff', branches: ['gachibowli'] });
  adminC = await client('padmin', { role: 'admin' });
  testchild1 = await client('pasha', { role: 'student', studentId: cls.ids[0] });
  testparent2 = await client('pravi', { role: 'student', studentId: cls.ids[1] });
  parent = await client('pparent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  otherParent = await client('pparent2', { role: 'guardian', guardianId: 'g-nobody' });
});
after(async () => {
  for (const c of [teacher, other, staff, adminC, testchild1, testparent2, parent, otherParent]) await deleteApp(c.app);
});

describe('setPractice', () => {
  const base = () => ({
    batchId: cls.batchId, title: 'Sarali 3–4, medium speed',
    instructions: 'Medium speed only once every note lands slowly.',
    steps: ['Sarali 3 and 4, slow', 'Record all four once'], due: today(), askRecording: true,
  });

  test('only the class teacher; valid input', async () => {
    await rejects(other.call('setPractice', base()), 'permission-denied');
    await rejects(testchild1.call('setPractice', base()), 'permission-denied');
    await rejects(teacher.call('setPractice', { ...base(), title: '' }), 'invalid-argument');
    await rejects(teacher.call('setPractice', { ...base(), due: '2020-01-01' }), 'invalid-argument');
    await rejects(teacher.call('setPractice', { ...base(), studentIds: ['stranger'] }), 'invalid-argument');
  });

  test('whole class: copied to each child', async () => {
    const { assignmentId } = await teacher.call('setPractice', base());
    for (const id of cls.ids) {
      const p = (await db.doc(`students/${id}/practice/${assignmentId}`).get()).data();
      assert.equal(p.title, 'Sarali 3–4, medium speed');
      assert.equal(p.studentIds, undefined, 'no classmates list on a child copy');
    }
  });

  test('one student only', async () => {
    const { assignmentId } = await teacher.call('setPractice', { ...base(), title: 'Only Testchild One', studentIds: [cls.ids[0]] });
    assert.ok((await db.doc(`students/${cls.ids[0]}/practice/${assignmentId}`).get()).exists);
    assert.equal((await db.doc(`students/${cls.ids[1]}/practice/${assignmentId}`).get()).exists, false);
  });
});

describe('logPractice', () => {
  test('students only, sane minutes and dates', async () => {
    await rejects(teacher.call('logPractice', { minutes: 10, startMs: Date.now() }), 'permission-denied');
    await rejects(testchild1.call('logPractice', { minutes: 0, startMs: Date.now() }), 'invalid-argument');
    await rejects(testchild1.call('logPractice', { minutes: 181, startMs: Date.now() }), 'invalid-argument');
    await rejects(testchild1.call('logPractice', { minutes: 10, startMs: Date.now() - 30 * 86400000 }), 'invalid-argument');
    await rejects(testchild1.call('logPractice', { minutes: 10, startMs: Date.now(), howItWent: 'great' }), 'invalid-argument');
  });

  test('logs once per start time; the note stays private', async () => {
    const startMs = Date.now() - 3600000;
    const log = { minutes: 24, startMs, whatPractised: 'Sarali 3–4', howItWent: 'okay', note: 'Sarali 4 rushes at the top' };
    const { logId } = await testchild1.call('logPractice', log);
    await testchild1.call('logPractice', log);
    const logs = await db.collection(`students/${cls.ids[0]}/practiceLogs`).get();
    assert.equal(logs.size, 1);
    assert.equal(logs.docs[0].data().note, undefined);
    assert.equal((await db.doc(`students/${cls.ids[0]}/practiceNotes/${logId}`).get()).data().text, 'Sarali 4 rushes at the top');
  });

  test('refused for a real (non-synthetic) record', async () => {
    await db.doc(`students/${cls.ids[1]}`).update({ synthetic: false });
    await rejects(testparent2.call('logPractice', { minutes: 5, startMs: Date.now() }), 'failed-precondition', /live-data-disabled/);
    await db.doc(`students/${cls.ids[1]}`).update({ synthetic: true });
  });
});

describe('addObservation', () => {
  test("only the student's teacher; words in one of six areas", async () => {
    const o = { studentId: cls.ids[0], area: 'laya', text: 'Holds tempo at slow speed; rushes the top at medium.' };
    await rejects(other.call('addObservation', o), 'permission-denied');
    await rejects(staff.call('addObservation', o), 'permission-denied');
    await rejects(teacher.call('addObservation', { ...o, area: 'score' }), 'invalid-argument');
    await rejects(teacher.call('addObservation', { ...o, text: 'ok' }), 'invalid-argument');
    await teacher.call('addObservation', o);
    const obs = await db.collection(`students/${cls.ids[0]}/observations`).get();
    assert.equal(obs.size, 1);
    assert.equal(obs.docs[0].data().date, today());
  });
});

describe('read rules', () => {
  const sub = (fs, id, name) => getDocs(collection(fs, `students/${id}/${name}`));

  test('family and teacher read practice, logs and observations', async () => {
    for (const name of ['practice', 'practiceLogs', 'observations']) {
      assert.ok(await readable(sub(parent.fs, cls.ids[0], name)), `parent ${name}`);
      assert.ok(await readable(sub(testchild1.fs, cls.ids[0], name)), `student ${name}`);
      assert.ok(await readable(sub(teacher.fs, cls.ids[0], name)), `teacher ${name}`);
      assert.equal(await readable(sub(otherParent.fs, cls.ids[0], name)), false, `other parent ${name}`);
      assert.equal(await readable(sub(testparent2.fs, cls.ids[0], name)), false, `classmate ${name}`);
      assert.equal(await readable(sub(other.fs, cls.ids[0], name)), false, `other teacher ${name}`);
    }
  });

  test('branch staff see practice tasks but not logs or observations', async () => {
    assert.ok(await readable(sub(staff.fs, cls.ids[0], 'practice')));
    assert.equal(await readable(sub(staff.fs, cls.ids[0], 'practiceLogs')), false);
    assert.equal(await readable(sub(staff.fs, cls.ids[0], 'observations')), false);
  });

  test("the family app's exact queries are allowed", async () => {
    const id = cls.ids[0];
    for (const c of [parent, testchild1, teacher]) {
      const tasks = query(collection(c.fs, `students/${id}/practice`), where('status', '==', 'active'), orderBy('createdAt', 'desc'), limit(20));
      assert.ok((await getDocs(tasks)).size >= 2);
      const logs = query(collection(c.fs, `students/${id}/practiceLogs`), orderBy('startMs', 'desc'), limit(30));
      assert.equal((await getDocs(logs)).size, 1);
      const obs = query(collection(c.fs, `students/${id}/observations`), orderBy('createdAt', 'desc'), limit(60));
      assert.equal((await getDocs(obs)).size, 1);
    }
  });

  test('practice notes: the student only', async () => {
    assert.ok(await readable(sub(testchild1.fs, cls.ids[0], 'practiceNotes')));
    for (const c of [parent, teacher, adminC]) {
      assert.equal(await readable(sub(c.fs, cls.ids[0], 'practiceNotes')), false);
    }
  });

  test("the teacher lists their own assignments; app queries are allowed", async () => {
    const mine = query(collection(teacher.fs, 'practiceAssignments'), where('teacherUid', '==', 'pteach'));
    assert.ok((await getDocs(mine)).size >= 2);
    const theirs = query(collection(other.fs, 'practiceAssignments'), where('teacherUid', '==', 'pteach'));
    assert.equal(await readable(getDocs(theirs)), false);
    const logs = query(collection(parent.fs, `students/${cls.ids[0]}/practiceLogs`), orderBy('startMs', 'desc'));
    assert.equal((await getDocs(logs)).size, 1);
    assert.equal(await readable(getDoc(doc(testchild1.fs, `students/${cls.ids[1]}/practice/x`))), false);
  });
});
