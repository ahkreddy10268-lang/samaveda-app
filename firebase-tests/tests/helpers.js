// Shared emulator clients for the D90 test files.
import assert from 'node:assert/strict';
import adminApp from 'firebase-admin';
import { initializeApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, signInWithCustomToken } from 'firebase/auth';
import { connectFirestoreEmulator, getFirestore } from 'firebase/firestore';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';

const PROJECT = 'demo-samaveda';
process.env.GCLOUD_PROJECT = PROJECT;
if (!adminApp.apps.length) adminApp.initializeApp({ projectId: PROJECT });
export const auth = adminApp.auth();
export const db = adminApp.firestore();

let n = 0;
/** A signed-in client app for [uid] with [claims]. */
export async function client(uid, claims) {
  try { await auth.getUser(uid); } catch { await auth.createUser({ uid }); }
  await auth.setCustomUserClaims(uid, claims);
  const app = initializeApp({ apiKey: 'fake', projectId: PROJECT }, `h${uid}${n++}`);
  const a = getAuth(app);
  connectAuthEmulator(a, 'http://127.0.0.1:9099', { disableWarnings: true });
  const f = getFunctions(app, 'asia-south1');
  connectFunctionsEmulator(f, '127.0.0.1', 5001);
  const fs = getFirestore(app);
  connectFirestoreEmulator(fs, '127.0.0.1', 8080);
  await signInWithCustomToken(a, await auth.createCustomToken(uid));
  return { app, fs, call: (name, data) => httpsCallable(f, name)(data).then((r) => r.data) };
}

export const rejects = (p, code, message) => assert.rejects(p, (e) => {
  assert.equal(e.code, `functions/${code}`, e.message);
  if (message) assert.match(e.message, message);
  return true;
});

/** Resolves true when the read is allowed, false when rules deny it. */
export const readable = (p) => p.then(() => true, (e) => { assert.equal(e.code, 'permission-denied'); return false; });

export const today = () => new Date(Date.now() + 330 * 60000).toISOString().slice(0, 10);

/**
 * A synthetic class at Gachibowli taught by [teacherUid], with the given
 * students (created synthetic, guardian g-<id>), written directly.
 */
export async function seedClass(prefix, teacherUid, studentNames) {
  await db.doc(`users/${teacherUid}`).set({ role: 'teacher', branches: ['gachibowli'] });
  const ids = [];
  for (const name of studentNames) {
    const id = `${prefix}-${name}`;
    ids.push(id);
    await db.doc(`students/${id}`).set({
      firstName: name, lastName: 'Test', branchId: 'gachibowli', courseIds: ['vocal'],
      guardianIds: [`g-${id}`], teacherUids: [teacherUid], synthetic: true, status: 'active',
    });
  }
  const batchId = `${prefix}-batch`;
  await db.doc(`batches/${batchId}`).set({
    name: 'Vocal Beginners B', branchId: 'gachibowli', courseId: 'vocal', level: 'beginners',
    days: ['mon'], startTime: '17:30', durationMin: 45, capacity: 8, teacherUid, studentIds: ids,
    status: 'active', synthetic: true,
  });
  return { batchId, ids };
}
