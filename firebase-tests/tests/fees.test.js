// Fees, desk payments and receipts (D90 step 5, payments option D).
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteApp } from 'firebase/app';
import { collection, doc, getDoc, getDocs, query, where } from 'firebase/firestore';
import { client, db, readable, rejects, seedClass } from './helpers.js';

let cls; let staff; let farStaff; let parent; let otherParent; let student; let teacher; let adminC;
const due = '2026-12-10';

before(async () => {
  cls = await seedClass('fe', 'fteach', ['testchild1']);
  staff = await client('fstaff', { role: 'staff', branches: ['gachibowli'] });
  farStaff = await client('fstaff2', { role: 'staff', branches: ['miyapur'] });
  adminC = await client('fadmin', { role: 'admin' });
  parent = await client('fparent', { role: 'guardian', guardianId: `g-${cls.ids[0]}` });
  otherParent = await client('fparent2', { role: 'guardian', guardianId: 'g-nobody' });
  student = await client('fstu', { role: 'student', studentId: cls.ids[0] });
  teacher = await client('fteach', { role: 'teacher', branches: ['gachibowli'] });
});
after(async () => {
  for (const c of [staff, farStaff, adminC, parent, otherParent, student, teacher]) await deleteApp(c.app);
});

const fee = (extra = {}) => ({ studentId: cls.ids[0], period: '2026-12', amountPaise: 250000, dueDate: due, ...extra });

describe('createInvoice', () => {
  test('branch staff and admins only; sane amounts', async () => {
    await rejects(parent.call('createInvoice', fee()), 'permission-denied');
    await rejects(teacher.call('createInvoice', fee()), 'permission-denied');
    await rejects(farStaff.call('createInvoice', fee()), 'permission-denied');
    await rejects(staff.call('createInvoice', fee({ amountPaise: 0 })), 'invalid-argument');
    await rejects(staff.call('createInvoice', fee({ period: '2026-13' })), 'invalid-argument');
  });

  test('one fee per month', async () => {
    const { invoiceId } = await staff.call('createInvoice', fee());
    assert.equal(invoiceId, `${cls.ids[0]}_2026-12`);
    await rejects(staff.call('createInvoice', fee()), 'already-exists');
  });
});

describe('recordDeskPayment / undoPayment', () => {
  test('records, numbers the receipt, marks paid', async () => {
    const invoiceId = `${cls.ids[0]}_2026-12`;
    await rejects(parent.call('recordDeskPayment', { invoiceId, method: 'cash' }), 'permission-denied');
    await rejects(staff.call('recordDeskPayment', { invoiceId, method: 'cheque' }), 'invalid-argument');
    const r = await staff.call('recordDeskPayment', { invoiceId, method: 'cash', paidBy: 'Grandmother' });
    assert.match(r.receiptNumber, /^SMV-GAC-\d{4}-0001$/);
    const inv = (await db.doc(`invoices/${invoiceId}`).get()).data();
    assert.equal(inv.status, 'paid');
    assert.equal(inv.receiptNumber, r.receiptNumber);
    await rejects(staff.call('recordDeskPayment', { invoiceId, method: 'cash' }), 'failed-precondition', /already-paid/);

    // Undo voids the receipt and the fee is due again; the next number moves on.
    await staff.call('undoPayment', { paymentId: r.paymentId });
    assert.equal((await db.doc(`receipts/${r.receiptNumber}`).get()).data().status, 'void');
    assert.equal((await db.doc(`invoices/${invoiceId}`).get()).data().status, 'due');
    await rejects(staff.call('undoPayment', { paymentId: r.paymentId }), 'failed-precondition');
    const again = await staff.call('recordDeskPayment', { invoiceId, method: 'upiAtDesk', upiRef: '123456' });
    assert.match(again.receiptNumber, /-0002$/);
  });

  test('undo after 24 hours is refused', async () => {
    const inv = (await db.doc(`invoices/${cls.ids[0]}_2026-12`).get()).data();
    await db.doc(`payments/${inv.paymentId}`).update({ undoUntil: Date.now() - 1 });
    await rejects(staff.call('undoPayment', { paymentId: inv.paymentId }), 'failed-precondition', /undo-expired/);
  });

  test('a fresh sign-in passes the money check', async () => {
    // Custom-token sign-ins in tests are fresh; the check itself is the auth_time comparison.
    const stale = await client('fstaff3', { role: 'staff', branches: ['gachibowli'] });
    await rejects(stale.call('recordDeskPayment', { invoiceId: 'missing', method: 'cash' }), 'not-found');
    await deleteApp(stale.app);
  });
});

describe('who can read fees', () => {
  test("the family's own fees and receipts; never the student", async () => {
    const invoiceId = `${cls.ids[0]}_2026-12`;
    const mine = (c) => getDocs(query(collection(c.fs, 'invoices'), where('guardianIds', 'array-contains', `g-${cls.ids[0]}`)));
    assert.equal(await readable(mine(parent)), true);
    assert.equal(await readable(getDoc(doc(otherParent.fs, `invoices/${invoiceId}`))), false);
    assert.equal(await readable(getDoc(doc(student.fs, `invoices/${invoiceId}`))), false);
    assert.equal(await readable(getDoc(doc(teacher.fs, `invoices/${invoiceId}`))), false);
    const receipts = (c, g) => getDocs(query(collection(c.fs, 'receipts'), where('guardianIds', 'array-contains', g)));
    assert.equal(await readable(receipts(parent, `g-${cls.ids[0]}`)), true);
    assert.equal(await readable(receipts(student, `g-${cls.ids[0]}`)), false);
    const branch = (c, b) => getDocs(query(collection(c.fs, 'invoices'), where('branchId', 'in', b)));
    assert.equal(await readable(branch(staff, ['gachibowli'])), true);
    assert.equal(await readable(branch(farStaff, ['gachibowli'])), false);
    const pay = (c) => getDocs(query(collection(c.fs, 'payments'), where('branchId', 'in', ['gachibowli'])));
    assert.equal(await readable(pay(staff)), true);
    assert.equal(await readable(getDocs(query(collection(parent.fs, 'payments'), where('invoiceId', '==', invoiceId)))), false);
    assert.equal(await readable(getDocs(collection(adminC.fs, 'counters'))), false);
  });
});
