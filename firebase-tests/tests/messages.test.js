// Questions, messages and announcements (D90 step 6).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { collection, doc, getDoc, getDocs, orderBy, query, where } from 'firebase/firestore';
import { client, db, readable, rejects, seedClass } from './helpers.js';

let cls; let testchild1; let testparent2; let parent; let otherParent; let teacher; let other; let staff; let farStaff;

before(async () => {
  cls = await seedClass('ms', 'mteach', ['testchild1', 'testparent2']);
  await db.doc('users/mteach2').set({ role: 'teacher', branches: ['gachibowli'] });
  testchild1 = await client('masha', { role: 'student', studentId: cls.ids[0] });
  testparent2 = await client('mravi', { role: 'student', studentId: cls.ids[1] });
  parent = await client('mparent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  otherParent = await client('mparent2', { role: 'guardian', guardianId: `g-${cls.ids[1]}` });
  teacher = await client('mteach', { role: 'teacher', branches: ['gachibowli'] });
  other = await client('mteach2', { role: 'teacher', branches: ['gachibowli'] });
  staff = await client('mstaff', { role: 'staff', branches: ['gachibowli'] });
  farStaff = await client('mstaff2', { role: 'staff', branches: ['miyapur'] });
});
after(async () => {
  for (const c of [testchild1, testparent2, parent, otherParent, teacher, other, staff, farStaff]) await deleteApp(c.app);
});

const msgs = (c, id) => getDocs(query(collection(c.fs, `threads/${id}/messages`), orderBy('sentAt')));

describe('questions', () => {
  test('a student asks their own teacher; parent reads, cannot write', async () => {
    await rejects(testchild1.call('askQuestion', { teacherUid: 'mteach2', text: 'Hi' }), 'permission-denied');
    await rejects(parent.call('askQuestion', { teacherUid: 'mteach', text: 'Hi' }), 'permission-denied');
    const { threadId } = await testchild1.call('askQuestion', { teacherUid: 'mteach', text: 'Is Sarali 4 fast or slow?' });
    assert.equal(threadId, `q_${cls.ids[0]}_mteach`);
    const t = (await db.doc(`threads/${threadId}`).get()).data();
    assert.equal(t.kind, 'question');
    assert.equal(t.waiting, true);
    assert.equal(t.studentFirstName, (await db.doc(`students/${cls.ids[0]}`).get()).data().firstName);
    assert.ok(t.studentFirstName);
    assert.equal((await msgs(parent, threadId)).size, 1);
    const own = (c, id) => getDocs(query(collection(c.fs, 'threads'), where('kind', '==', 'question'), where('studentId', '==', id)));
    assert.equal((await own(testchild1, cls.ids[0])).size, 1);
    assert.equal(await readable(own(testparent2, cls.ids[0])), false);
    await rejects(parent.call('sendMessage', { threadId, text: 'Me too' }), 'permission-denied');
    assert.equal(await readable(msgs(otherParent, threadId)), false);
    assert.equal(await readable(msgs(testparent2, threadId)), false);
    assert.equal(await readable(msgs(other, threadId)), false);
    assert.equal(await readable(msgs(staff, threadId)), false);
  });

  test('the teacher answers; the thread is no longer waiting', async () => {
    const threadId = `q_${cls.ids[0]}_mteach`;
    await rejects(other.call('sendMessage', { threadId, text: 'x' }), 'permission-denied');
    await teacher.call('sendMessage', { threadId, text: 'Slow first, then medium.' });
    assert.equal((await db.doc(`threads/${threadId}`).get()).data().waiting, false);
    const list = await getDocs(query(collection(teacher.fs, 'threads'), where('staffUid', '==', 'mteach')));
    assert.ok(list.docs.some((d) => d.id === threadId));
  });
});

describe('family messages', () => {
  test('parent → teacher and parent → branch', async () => {
    const t = await parent.call('sendMessage', { to: 'teacher', studentId: cls.ids[0], text: 'Testchild One has exams next week.' });
    assert.equal(t.threadId, `t_g-${cls.ids[0]}_mteach`);
    const b = await parent.call('sendMessage', { to: 'branch', studentId: cls.ids[0], text: 'Can we change to Saturday?' });
    assert.equal(b.threadId, `b_g-${cls.ids[0]}_gachibowli`);
    await rejects(otherParent.call('sendMessage', { to: 'teacher', studentId: cls.ids[0], text: 'x' }), 'permission-denied');
    await rejects(teacher.call('sendMessage', { threadId: b.threadId, text: 'x' }), 'permission-denied');
    await staff.call('sendMessage', { threadId: b.threadId, text: 'Yes, from next week.' });
    await rejects(farStaff.call('sendMessage', { threadId: b.threadId, text: 'x' }), 'permission-denied');
    const mine = await getDocs(query(collection(parent.fs, 'threads'), where('guardianIds', 'array-contains', `g-${cls.ids[0]}`)));
    assert.deepEqual(mine.docs.map((d) => d.id).sort(), [b.threadId, `q_${cls.ids[0]}_mteach`, t.threadId].sort());
    const desk = (c, br) => getDocs(query(collection(c.fs, 'threads'), where('kind', '==', 'branch'), where('branchId', 'in', br)));
    assert.equal((await desk(staff, ['gachibowli'])).size, 1);
    assert.equal(await readable(desk(farStaff, ['gachibowli'])), false);
    assert.equal(await readable(getDoc(doc(teacher.fs, `threads/${b.threadId}`))), false);
  });
});

describe('announcements', () => {
  test('teacher to own class; staff to own branch; read once per family', async () => {
    await rejects(other.call('sendAnnouncement', { batchId: cls.batchId, title: 'Hello', body: 'Class moved.' }), 'permission-denied');
    const a = await teacher.call('sendAnnouncement', { batchId: cls.batchId, title: 'No class Friday', body: 'Diwali holiday.' });
    assert.equal(a.families, 2);
    await rejects(farStaff.call('sendAnnouncement', { branchId: 'gachibowli', title: 'Hello', body: 'Hello all' }), 'permission-denied');
    await staff.call('sendAnnouncement', { branchId: 'gachibowli', title: 'Recital', body: 'Saturday at 5 pm.' });
    const mine = await getDocs(query(collection(parent.fs, 'announcements'), where('guardianIds', 'array-contains', `g-${cls.ids[0]}`)));
    assert.equal(mine.size, 2);
    await parent.call('markAnnouncementRead', { announcementId: a.announcementId });
    await parent.call('markAnnouncementRead', { announcementId: a.announcementId });
    const sent = await getDocs(query(collection(teacher.fs, 'announcements'), where('sentBy', '==', 'mteach')));
    assert.equal(sent.docs[0].data().readCount, 1);
    assert.equal(await readable(getDocs(query(collection(testchild1.fs, 'announcements'), where('guardianIds', 'array-contains', `g-${cls.ids[0]}`)))), false);
  });
});
