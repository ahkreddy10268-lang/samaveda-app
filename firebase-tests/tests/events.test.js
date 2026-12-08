// Events, waitlist, leave and cover (D90 step 7).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { collection, doc, getDoc, getDocs, query, where } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { client, db, readable, rejects, seedClass, today } from './helpers.js';

const _WAITLIST_HOLD_HOURS = Number(
  readFileSync(new URL('../../functions/index.js', import.meta.url), 'utf8')
    .match(/const WAITLIST_HOLD_HOURS = (\d+);/)[1]);

const plus = (days) => new Date(Date.now() + 330 * 60000 + days * 86400000).toISOString().slice(0, 10);
let cls; let staff; let farStaff; let adminC; let teacher; let cover; let parent; let otherParent; let testchild1;
let eventId;

before(async () => {
  cls = await seedClass('ev', 'eteach', ['testchild1', 'testparent2']);
  await db.doc('users/ecover').set({ role: 'teacher', branches: ['gachibowli'], email: 'cover@samaveda.test' });
  await db.doc(`sessions/${cls.batchId}_${plus(3)}`).set({
    batchId: cls.batchId, date: plus(3), branchId: 'gachibowli', courseId: 'vocal', name: 'Vocal Beginners B',
    startTime: '17:30', durationMin: 45, teacherUid: 'eteach', studentIds: cls.ids, status: 'scheduled',
  });
  staff = await client('estaff', { role: 'staff', branches: ['gachibowli'] });
  farStaff = await client('estaff2', { role: 'staff', branches: ['miyapur'] });
  adminC = await client('eadmin', { role: 'admin' });
  teacher = await client('eteach', { role: 'teacher', branches: ['gachibowli'] });
  cover = await client('ecover', { role: 'teacher', branches: ['gachibowli'] });
  parent = await client('eparent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  otherParent = await client('eparent2', { role: 'guardian', guardianId: 'g-nobody' });
  testchild1 = await client('easha', { role: 'student', studentId: cls.ids[0] });
});
after(async () => {
  for (const c of [staff, farStaff, adminC, teacher, cover, parent, otherParent, testchild1]) await deleteApp(c.app);
});

describe('events', () => {
  test('the desk creates an event; its families are invited', async () => {
    const ev = { name: 'Winter recital', type: 'recital', date: plus(10), time: '17:00', branchIds: ['gachibowli'], childrenPerform: true };
    await rejects(farStaff.call('createEvent', ev), 'permission-denied');
    await rejects(teacher.call('createEvent', ev), 'permission-denied');
    await rejects(staff.call('createEvent', { ...ev, date: '2020-01-01' }), 'invalid-argument');
    const r = await staff.call('createEvent', ev);
    eventId = r.eventId;
    assert.ok(r.families >= 2);
    const mine = (c, g) => getDocs(query(collection(c.fs, 'events'), where('guardianIds', 'array-contains', g)));
    assert.equal((await mine(parent, `g-${cls.ids[0]}`)).size >= 1, true);
    assert.equal(await readable(mine(otherParent, `g-${cls.ids[0]}`)), false);
  });

  test('parent answers for their own child only', async () => {
    await rejects(parent.call('rsvpEvent', { eventId, studentIds: [cls.ids[1]] }), 'permission-denied');
    await rejects(otherParent.call('rsvpEvent', { eventId, studentIds: [] }), 'not-found');
    await parent.call('rsvpEvent', { eventId, studentIds: [cls.ids[0]], guestCount: 2 });
    const r = (await getDoc(doc(parent.fs, `events/${eventId}/rsvps/g-${cls.ids[0]}`))).data();
    assert.equal(r.guestCount, 2);
  });

  test('teacher proposes; desk confirms; the child sees it', async () => {
    await rejects(cover.call('proposePerformer', { eventId, studentId: cls.ids[0], piece: 'Sarali', mode: 'solo' }), 'permission-denied');
    await teacher.call('proposePerformer', { eventId, studentId: cls.ids[0], piece: 'Sarali varisai 1–4', mode: 'group' });
    await staff.call('confirmPerformer', { eventId, studentId: cls.ids[0] });
    const p = (await getDoc(doc(testchild1.fs, `events/${eventId}/performers/${cls.ids[0]}`))).data();
    assert.equal(p.status, 'confirmed');
    assert.equal(await readable(getDoc(doc(testchild1.fs, `events/${eventId}/performers/${cls.ids[1]}`))), false);
  });
});

describe('waitlist', () => {
  let first; let second;
  test('desk adds; family sees its own position', async () => {
    first = (await staff.call('addToWaitlist', { batchId: cls.batchId, childFirstName: 'Testchild Three' })).waitlistId;
    second = (await staff.call('addToWaitlist', { batchId: cls.batchId, childFirstName: 'Testchild One', studentId: cls.ids[0] })).waitlistId;
    await rejects(farStaff.call('addToWaitlist', { batchId: cls.batchId, childFirstName: 'X' }), 'permission-denied');
    const { entries } = await parent.call('myWaitlist', {});
    const me = entries.find((e) => e.waitlistId === second);
    assert.equal(me.position, 2);
    assert.equal(entries.some((e) => e.waitlistId === first), false, 'never another family');
  });

  test('offer is held for WAITLIST_HOLD_HOURS; accept or expire', async () => {
    const t0 = Date.now();
    await staff.call('offerPlace', { waitlistId: second, startDate: plus(7) });
    const held = (await db.doc(`waitlist/${second}`).get()).data().expiresAt - t0;
    const holdMs = _WAITLIST_HOLD_HOURS * 3600 * 1000;
    assert.ok(held >= holdMs && held < holdMs + 60000, `held ${held} ms`);
    await rejects(otherParent.call('answerOffer', { waitlistId: second, accept: true }), 'not-found');
    await db.doc(`waitlist/${second}`).update({ expiresAt: Date.now() - 1 });
    await rejects(parent.call('answerOffer', { waitlistId: second, accept: true }), 'failed-precondition', /offer-expired/);
    assert.equal((await db.doc(`waitlist/${second}`).get()).data().status, 'expired');
    await staff.call('offerPlace', { waitlistId: second, startDate: plus(7) });
    assert.deepEqual(await parent.call('answerOffer', { waitlistId: second, accept: true }), { status: 'accepted' });
  });
});

describe('leave and cover', () => {
  let leaveId;
  test('teacher asks; reason is for admins only', async () => {
    await rejects(teacher.call('requestLeave', { date: plus(4), reason: 'unwell' }), 'failed-precondition', /no-classes/);
    leaveId = (await teacher.call('requestLeave', { date: plus(3), reason: 'unwell', notesForCover: 'Sarali 3–4' })).leaveId;
    assert.equal(await readable(getDoc(doc(staff.fs, `leaveRequests/${leaveId}`))), true);
    assert.equal(await readable(getDoc(doc(staff.fs, `leaveRequests/${leaveId}/private/reason`))), false);
    assert.equal(await readable(getDoc(doc(adminC.fs, `leaveRequests/${leaveId}/private/reason`))), true);
    assert.equal(await readable(getDoc(doc(teacher.fs, `leaveRequests/${leaveId}/private/reason`))), true);
    assert.equal(await readable(getDoc(doc(cover.fs, `leaveRequests/${leaveId}`))), false);
  });

  test('desk confirms cover: the class moves, families are told', async () => {
    const { teachers } = await staff.call('listBranchTeachers', { branchId: 'gachibowli' });
    assert.ok(teachers.some((t) => t.uid === 'ecover'));
    await rejects(staff.call('decideLeave', { leaveId, cover: true, coverUid: 'eteach' }), 'invalid-argument');
    const r = await staff.call('decideLeave', { leaveId, cover: true, coverUid: 'ecover' });
    assert.equal(r.families, 2);
    const s = (await getDoc(doc(cover.fs, `sessions/${cls.batchId}_${plus(3)}`))).data();
    assert.equal(s.status, 'covered');
    const notes = await getDocs(query(collection(parent.fs, 'announcements'), where('guardianIds', 'array-contains', `g-${cls.ids[0]}`)));
    assert.ok(notes.docs.some((n) => n.data().title === `Class on ${plus(3)}`));
    void today;
  });
});
