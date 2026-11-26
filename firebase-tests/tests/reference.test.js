// Booking reference allocator, against the Firestore emulator.
import { after, test } from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import adminApp from 'firebase-admin';

const require = createRequire(import.meta.url);
const { PATTERN, newReference, createDemoRequest, ReferenceExhausted } =
  require('../../functions/reference.js');

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
const app = adminApp.initializeApp({ projectId: 'demo-samaveda-ref' }, 'ref');
const db = app.firestore();
after(() => app.delete());

const record = { courseId: 'vocal', branchId: 'kondapur', mobile: '9800000555', synthetic: true, createdAt: new Date() };
/** A random() that yields [values] in order, then repeats the last one. */
const scripted = (...values) => { let i = 0; return () => values[Math.min(i++, values.length - 1)]; };

test('format: SMV- plus 6 unambiguous characters, no personal data', () => {
  const seen = new Set();
  for (let i = 0; i < 5000; i++) {
    const r = newReference();
    assert.match(r, PATTERN);
    assert.doesNotMatch(r, /[01OI]/);
    seen.add(r);
  }
  assert.ok(seen.size > 4990, `too many repeats: ${seen.size}`);
});

test('persisted on the request and reserved, and stays the same', async () => {
  const { id, reference } = await createDemoRequest(db, record);
  assert.notEqual(id, reference);
  const doc = await db.doc(`demoRequests/${id}`).get();
  assert.equal(doc.data().reference, reference);
  assert.equal((await db.doc(`demoReferences/${reference}`).get()).data().requestId, id);
  await db.doc(`demoRequests/${id}`).update({ status: 'in_admission' });
  assert.equal((await db.doc(`demoRequests/${id}`).get()).data().reference, reference);
});

test('collision draws a new reference and leaves the first booking alone', async () => {
  const first = await createDemoRequest(db, record, { random: scripted(0) }); // SMV-AAAAAA
  assert.equal(first.reference, 'SMV-AAAAAA');
  // First draw collides with SMV-AAAAAA, second gives SMV-BBBBBB.
  const second = await createDemoRequest(db, record, { random: scripted(0, 0, 0, 0, 0, 0, 1) });
  assert.equal(second.reference, 'SMV-BBBBBB');
  assert.equal((await db.doc('demoReferences/SMV-AAAAAA').get()).data().requestId, first.id);
  assert.equal((await db.doc('demoReferences/SMV-BBBBBB').get()).data().requestId, second.id);
  const dupes = await db.collection('demoRequests').where('reference', '==', 'SMV-AAAAAA').get();
  assert.equal(dupes.size, 1);
});

test('gives up cleanly when every draw collides', async () => {
  const before = (await db.collection('demoRequests').get()).size;
  await assert.rejects(createDemoRequest(db, record, { random: scripted(0), attempts: 3 }), ReferenceExhausted);
  assert.equal((await db.collection('demoRequests').get()).size, before);
});

test('concurrent requests never share a reference', async () => {
  const made = await Promise.all(Array.from({ length: 20 }, () => createDemoRequest(db, record)));
  assert.equal(new Set(made.map((m) => m.reference)).size, 20);
});
