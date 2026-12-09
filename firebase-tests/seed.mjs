// Seeds the local emulators with SYNTHETIC records for manual testing.
// Usage (emulators running): node seed.mjs
import admin from 'firebase-admin';

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= '127.0.0.1:9099';
admin.initializeApp({ projectId: 'demo-samaveda' });
const auth = admin.auth();
const db = admin.firestore();
const now = admin.firestore.FieldValue?.serverTimestamp?.() ?? new Date();

async function staff(uid, email, displayName, role, branches) {
  try { await auth.deleteUser(uid); } catch {}
  await auth.createUser({ uid, email, displayName, password: 'Test-Only-2026!' });
  await auth.setCustomUserClaims(uid, { role, branches });
  await db.doc(`users/${uid}`).set({ role, email, displayName, branches, status: 'active' });
  await db.doc(`disabledAccounts/${uid}`).delete(); // re-seeding re-enables
}

await staff('owner', 'owner@samaveda.test', 'Test Owner', 'admin', []);
await staff('frontdesk', 'gachibowli.staff@samaveda.test', 'Test Front Desk', 'staff', ['gachibowli']);
await staff('teacher', 'teacher@samaveda.test', 'Test Teacher', 'teacher', ['kondapur']);
// Kondapur desk and a second Kondapur teacher, so leave can be covered.
await staff('frontdesk-kon', 'kondapur.staff@samaveda.test', 'Test Kondapur Desk', 'staff', ['kondapur']);
await staff('teacher2', 'teacher2@samaveda.test', 'Test Cover Teacher', 'teacher', ['kondapur']);

const student = (id, firstName, lastName, branchId, courseIds, guardianIds) =>
  db.doc(`students/${id}`).set({
    firstName, lastName, branchId, courseIds, guardianIds, teacherUids: [],
    authUid: null, status: 'active', synthetic: true, createdAt: new Date(),
  });
const guardian = (id, displayName, phone, studentIds, branchIds) =>
  db.doc(`guardians/${id}`).set({
    displayName, phone, email: null, status: 'invited', uid: null,
    studentIds, branchIds, synthetic: true, createdAt: new Date(),
  });
const link = (s, g, branchId, relationship) =>
  db.doc(`guardianLinks/${s}_${g}`).set({
    studentId: s, guardianId: g, branchId, relationship,
    verifiedBy: 'owner', verifiedAt: new Date(), consent: null,
  });

await student('stu-testchild1', 'Testchild One', '', 'gachibowli', ['vocal'], ['gd-testparent1', 'gd-testparent2']);
await student('stu-testchild2', 'Testchild Two', '', 'kondapur', ['violin', 'keyboard'], ['gd-testparent1']);
await student('stu-testchild3', 'Testchild Three', '', 'miyapur', ['keyboard'], []);
await guardian('gd-testparent1', 'Testparent One', '+919800000101', ['stu-testchild1', 'stu-testchild2'], ['gachibowli', 'kondapur']);
await guardian('gd-testparent2', 'Testparent Two', '+919800000102', ['stu-testchild1'], ['gachibowli']);
// Invited but not linked to any child: must see no family records.
await guardian('gd-nolink', 'Nolink Testparent', '+919800000103', [], []);
await link('stu-testchild1', 'gd-testparent1', 'gachibowli', 'mother');
await link('stu-testchild2', 'gd-testparent1', 'kondapur', 'mother');
await link('stu-testchild1', 'gd-testparent2', 'gachibowli', 'father');
await db.doc('demoRequests/enq-1').set({
  courseId: 'violin', branchId: 'gachibowli', bookingFor: 'myChild', contactName: 'Testparent Three',
  learnerFirstName: 'Testchild Four', mobile: '9800000201', status: 'new', synthetic: true, createdAt: new Date(),
  reference: 'SMV-SEEDAA',
});
await db.doc('demoReferences/SMV-SEEDAA').set({ requestId: 'enq-1', createdAt: new Date() });

// One synthetic class at Kondapur (D90): the seed teacher teaches Testchild Two.
const day = (i) => new Date(Date.now() + 330 * 60000 + i * 86400000).toISOString().slice(0, 10);
const batchFields = {
  name: 'Violin Beginners A', branchId: 'kondapur', courseId: 'violin', level: 'beginners',
  days: ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'], startTime: '17:30', durationMin: 45,
};
await db.doc('batches/bat-violin-a').set({
  ...batchFields, capacity: 8, teacherUid: 'teacher', studentIds: ['stu-testchild2'], status: 'active', synthetic: true,
});
await db.doc('students/stu-testchild2').update({ teacherUids: ['teacher'] });
await db.doc('students/stu-testchild2/enrolments/bat-violin-a').set({
  batchId: 'bat-violin-a', ...batchFields, teacherUid: 'teacher', startDate: day(-7), status: 'active',
});
for (let i = -2; i < 7; i++) {
  await db.doc(`sessions/bat-violin-a_${day(i)}`).set({
    batchId: 'bat-violin-a', date: day(i), ...batchFields, teacherUid: 'teacher', studentIds: ['stu-testchild2'],
    status: i < 0 ? 'done' : 'scheduled',
  });
  if (i < 0) {
    await db.doc(`students/stu-testchild2/attendance/bat-violin-a_${day(i)}`).set({
      sessionId: `bat-violin-a_${day(i)}`, batchId: 'bat-violin-a', date: day(i), name: batchFields.name,
      branchId: 'kondapur', teacherUid: 'teacher', status: i === -1 ? 'absent' : 'present', markedBy: 'teacher',
    });
  }
}

// Step 3 sample: one practice task and one observation for Testchild Two.
const task = {
  batchId: 'bat-violin-a', branchId: 'kondapur', courseId: 'violin', className: batchFields.name,
  teacherUid: 'teacher', title: 'Open strings, slow bows', instructions: 'Full bows on each open string. Ten minutes a day.',
  steps: ['G and D strings, 4 slow bows each', 'A and E strings, 4 slow bows each'], due: day(7), askRecording: false,
  status: 'active', createdBy: 'teacher', createdAt: new Date(),
};
await db.doc('practiceAssignments/pa-testchild2-1').set({ ...task, studentIds: ['stu-testchild2'] });
await db.doc('students/stu-testchild2/practice/pa-testchild2-1').set(task);
await db.doc('students/stu-testchild2/observations/ob-testchild2-1').set({
  area: 'technique', text: 'Bowing is steadier; keep the wrist loose on the E string.',
  teacherUid: 'teacher', date: day(-1), createdAt: new Date(),
});

// A December fee for Testchild Two, due; paid at the desk it gets a receipt (step 5).
await db.doc('invoices/stu-testchild2_2026-12').set({
  studentId: 'stu-testchild2', studentName: 'Testchild Two', guardianIds: ['gd-testparent1'], branchId: 'kondapur',
  period: '2026-12', label: 'Violin monthly fee', amountPaise: 250000, dueDate: day(2), status: 'due',
  createdBy: 'seed', createdAt: new Date(),
});

// Student sign-in for Testchild One (role and studentId come from claims).
try { await auth.deleteUser('student-testchild1'); } catch {}
await auth.createUser({ uid: 'student-testchild1', email: 'testchild1.student@samaveda.test', displayName: 'Testchild One', password: 'Test-Only-2026!' });
await auth.setCustomUserClaims('student-testchild1', { role: 'student', studentId: 'stu-testchild1' });
await db.doc('users/student-testchild1').set({ role: 'student', studentId: 'stu-testchild1', status: 'active' });
await db.doc('students/stu-testchild1').update({ authUid: 'student-testchild1' });

// Student sign-in for Testchild Two (has classes, practice and a fee).
try { await auth.deleteUser('student-testchild2'); } catch {}
await auth.createUser({ uid: 'student-testchild2', email: 'testchild2.student@samaveda.test', displayName: 'Testchild Two', password: 'Test-Only-2026!' });
await auth.setCustomUserClaims('student-testchild2', { role: 'student', studentId: 'stu-testchild2' });
await db.doc('users/student-testchild2').set({ role: 'student', studentId: 'stu-testchild2', status: 'active' });
await db.doc('students/stu-testchild2').update({ authUid: 'student-testchild2' });
console.log('Seeded synthetic data. Staff password: Test-Only-2026!');
void now;
