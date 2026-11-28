// Firestore Security Rules: allowed and denied access per role and record.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';

const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080').split(':');
let env;

const STUDENTS = {
  s1: { firstName: 'Test', lastName: 'One', branchId: 'gachibowli', guardianIds: ['g1'], teacherUids: ['t1'] },
  s2: { firstName: 'Test', lastName: 'Two', branchId: 'kondapur', guardianIds: ['g2'], teacherUids: [] },
};
const GUARDIANS = {
  g1: { displayName: 'Guardian One', phone: '+919800000001', branchIds: ['gachibowli'] },
  g2: { displayName: 'Guardian Two', phone: '+919800000002', branchIds: ['kondapur'] },
};

const as = (uid, claims) => env.authenticatedContext(uid, claims).firestore();
const anon = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-samaveda-rules',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8'), host, port: Number(port) },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [id, d] of Object.entries(STUDENTS)) await setDoc(doc(db, 'students', id), d);
    for (const [id, d] of Object.entries(GUARDIANS)) await setDoc(doc(db, 'guardians', id), d);
    await setDoc(doc(db, 'guardianLinks', 's1_g1'), { studentId: 's1', guardianId: 'g1', branchId: 'gachibowli' });
    await setDoc(doc(db, 'admissions', 'a1'), { branchId: 'gachibowli', status: 'enquiry' });
    await setDoc(doc(db, 'admissions', 'a2'), { branchId: 'kondapur', status: 'enquiry' });
    await setDoc(doc(db, 'demoRequests', 'd1'), { branchId: 'gachibowli' });
    await setDoc(doc(db, 'auditLogs', 'l1'), { action: 'x' });
    await setDoc(doc(db, 'invitations', 'i1'), { email: 'x@y.z' });
    await setDoc(doc(db, 'users', 'u1'), { role: 'guardian' });
    await setDoc(doc(db, 'consents', 'c1'), { guardianId: 'g1' });
  });
});

describe('guests (unauthenticated)', () => {
  for (const path of ['students/s1', 'guardians/g1', 'admissions/a1', 'demoRequests/d1', 'auditLogs/l1', 'users/u1']) {
    test(`cannot read ${path}`, () => assertFails(getDoc(doc(anon(), path))));
  }
  test('cannot create a demo request directly', () =>
    assertFails(setDoc(doc(anon(), 'demoRequests', 'x'), { branchId: 'gachibowli' })));
});

describe('guardian', () => {
  const g1 = () => as('pg1', { role: 'guardian', guardianId: 'g1' });
  test('reads a linked student', () => assertSucceeds(getDoc(doc(g1(), 'students/s1'))));
  test('cannot read an unlinked student', () => assertFails(getDoc(doc(g1(), 'students/s2'))));
  test('reads own guardian record', () => assertSucceeds(getDoc(doc(g1(), 'guardians/g1'))));
  test('cannot read another guardian', () => assertFails(getDoc(doc(g1(), 'guardians/g2'))));
  test('reads own link', () => assertSucceeds(getDoc(doc(g1(), 'guardianLinks/s1_g1'))));
  test('reads own consent', () => assertSucceeds(getDoc(doc(g1(), 'consents/c1'))));
  for (const path of ['admissions/a1', 'demoRequests/d1', 'auditLogs/l1', 'invitations/i1']) {
    test(`cannot read ${path}`, () => assertFails(getDoc(doc(g1(), path))));
  }
  test('cannot edit a linked student', () =>
    assertFails(updateDoc(doc(g1(), 'students/s1'), { firstName: 'X' })));
  test('a guardian claim without guardianId reads nothing', () =>
    assertFails(getDoc(doc(as('pg9', { role: 'guardian' }), 'students/s1'))));
});

describe('branch staff (gachibowli)', () => {
  const st = () => as('st1', { role: 'staff', branches: ['gachibowli'] });
  test('reads own-branch student', () => assertSucceeds(getDoc(doc(st(), 'students/s1'))));
  test('cannot read other-branch student', () => assertFails(getDoc(doc(st(), 'students/s2'))));
  test('reads own-branch guardian', () => assertSucceeds(getDoc(doc(st(), 'guardians/g1'))));
  test('cannot read other-branch guardian', () => assertFails(getDoc(doc(st(), 'guardians/g2'))));
  test('reads own-branch admission', () => assertSucceeds(getDoc(doc(st(), 'admissions/a1'))));
  test('cannot read other-branch admission', () => assertFails(getDoc(doc(st(), 'admissions/a2'))));
  test('reads own-branch enquiry', () => assertSucceeds(getDoc(doc(st(), 'demoRequests/d1'))));
  test('cannot read audit logs', () => assertFails(getDoc(doc(st(), 'auditLogs/l1'))));
});

describe('teacher', () => {
  test('reads an assigned student', () =>
    assertSucceeds(getDoc(doc(as('t1', { role: 'teacher', branches: ['gachibowli'] }), 'students/s1'))));
  test('cannot read an unassigned student', () =>
    assertFails(getDoc(doc(as('t1', { role: 'teacher', branches: ['kondapur'] }), 'students/s2'))));
  test('cannot read guardians', () =>
    assertFails(getDoc(doc(as('t1', { role: 'teacher' }), 'guardians/g1'))));
});

describe('student', () => {
  test('reads own record', () =>
    assertSucceeds(getDoc(doc(as('sx', { role: 'student', studentId: 's1' }), 'students/s1'))));
  test('cannot read another student', () =>
    assertFails(getDoc(doc(as('sx', { role: 'student', studentId: 's1' }), 'students/s2'))));
});

describe('admin', () => {
  const ad = () => as('ad1', { role: 'admin' });
  for (const path of ['students/s2', 'guardians/g2', 'admissions/a2', 'auditLogs/l1', 'invitations/i1', 'users/u1']) {
    test(`reads ${path}`, () => assertSucceeds(getDoc(doc(ad(), path))));
  }
  test('cannot write directly (functions only)', () =>
    assertFails(setDoc(doc(ad(), 'students', 's9'), { branchId: 'gachibowli' })));
});

describe('role escalation', () => {
  test('a user cannot write their own profile or role', () =>
    assertFails(setDoc(doc(as('u1', { role: 'guardian' }), 'users/u1'), { role: 'admin' })));
  test('a self-set "admin" field in data grants nothing', () =>
    assertFails(getDoc(doc(as('u2', { admin: true }), 'auditLogs/l1'))));
  test('unknown collections are closed', () =>
    assertFails(getDoc(doc(as('ad1', { role: 'admin' }), 'secrets/x'))));
});

describe('disabled accounts (token still valid)', () => {
  const disable = (uid) => env.withSecurityRulesDisabled((ctx) =>
    setDoc(doc(ctx.firestore(), 'disabledAccounts', uid), { at: new Date() }));

  test('admin loses all reads once disabled', async () => {
    const a = as('adm', { role: 'admin' });
    await assertSucceeds(getDoc(doc(a, 'students/s1')));
    await disable('adm');
    for (const path of ['students/s1', 'guardians/g1', 'admissions/a1', 'auditLogs/l1', 'users/adm']) {
      await assertFails(getDoc(doc(a, path)));
    }
  });

  test('guardian loses their own child once disabled', async () => {
    const g = as('pg1', { role: 'guardian', guardianId: 'g1' });
    await assertSucceeds(getDoc(doc(g, 'students/s1')));
    await disable('pg1');
    await assertFails(getDoc(doc(g, 'students/s1')));
    await assertFails(getDoc(doc(g, 'guardians/g1')));
  });

  test('nobody can read or write the markers', async () => {
    await disable('someone');
    await assertFails(getDoc(doc(as('adm2', { role: 'admin' }), 'disabledAccounts/someone')));
    await assertFails(setDoc(doc(as('x', { role: 'admin' }), 'disabledAccounts', 'x'), {}));
    await assertFails(getDoc(doc(as('x2', { role: 'admin' }), 'demoReferences/SMV-AAAAAA')));
  });
});
