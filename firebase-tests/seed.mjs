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

await student('stu-asha', 'Asha', 'Testchild', 'gachibowli', ['vocal'], ['gd-lakshmi', 'gd-ravi']);
await student('stu-veer', 'Veer', 'Testchild', 'kondapur', ['violin', 'keyboard'], ['gd-lakshmi']);
await student('stu-meera', 'Meera', 'Sample', 'miyapur', ['keyboard'], []);
await guardian('gd-lakshmi', 'Lakshmi Testparent', '+919800000101', ['stu-asha', 'stu-veer'], ['gachibowli', 'kondapur']);
await guardian('gd-ravi', 'Ravi Testparent', '+919800000102', ['stu-asha'], ['gachibowli']);
// Invited but not linked to any child: must see no family records.
await guardian('gd-nolink', 'Nolink Testparent', '+919800000103', [], []);
await link('stu-asha', 'gd-lakshmi', 'gachibowli', 'mother');
await link('stu-veer', 'gd-lakshmi', 'kondapur', 'mother');
await link('stu-asha', 'gd-ravi', 'gachibowli', 'father');
await db.doc('demoRequests/enq-1').set({
  courseId: 'violin', branchId: 'gachibowli', bookingFor: 'myChild', contactName: 'Priya Sample',
  learnerFirstName: 'Diya', mobile: '9800000201', status: 'new', synthetic: true, createdAt: new Date(),
  reference: 'SMV-SEEDAA',
});
await db.doc('demoReferences/SMV-SEEDAA').set({ requestId: 'enq-1', createdAt: new Date() });

// One synthetic class at Kondapur (D90): the seed teacher teaches Veer.
const day = (i) => new Date(Date.now() + 330 * 60000 + i * 86400000).toISOString().slice(0, 10);
const batchFields = {
  name: 'Violin Beginners A', branchId: 'kondapur', courseId: 'violin', level: 'beginners',
  days: ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'], startTime: '17:30', durationMin: 45,
};
await db.doc('batches/bat-violin-a').set({
  ...batchFields, capacity: 8, teacherUid: 'teacher', studentIds: ['stu-veer'], status: 'active', synthetic: true,
});
await db.doc('students/stu-veer').update({ teacherUids: ['teacher'] });
await db.doc('students/stu-veer/enrolments/bat-violin-a').set({
  batchId: 'bat-violin-a', ...batchFields, teacherUid: 'teacher', startDate: day(-7), status: 'active',
});
for (let i = -2; i < 7; i++) {
  await db.doc(`sessions/bat-violin-a_${day(i)}`).set({
    batchId: 'bat-violin-a', date: day(i), ...batchFields, teacherUid: 'teacher', studentIds: ['stu-veer'],
    status: i < 0 ? 'done' : 'scheduled',
  });
  if (i < 0) {
    await db.doc(`students/stu-veer/attendance/bat-violin-a_${day(i)}`).set({
      sessionId: `bat-violin-a_${day(i)}`, batchId: 'bat-violin-a', date: day(i), name: batchFields.name,
      branchId: 'kondapur', teacherUid: 'teacher', status: i === -1 ? 'absent' : 'present', markedBy: 'teacher',
    });
  }
}

// Step 3 sample: one practice task and one observation for Veer.
const task = {
  batchId: 'bat-violin-a', branchId: 'kondapur', courseId: 'violin', className: batchFields.name,
  teacherUid: 'teacher', title: 'Open strings, slow bows', instructions: 'Full bows on each open string. Ten minutes a day.',
  steps: ['G and D strings, 4 slow bows each', 'A and E strings, 4 slow bows each'], due: day(7), askRecording: false,
  status: 'active', createdBy: 'teacher', createdAt: new Date(),
};
await db.doc('practiceAssignments/pa-veer-1').set({ ...task, studentIds: ['stu-veer'] });
await db.doc('students/stu-veer/practice/pa-veer-1').set(task);
await db.doc('students/stu-veer/observations/ob-veer-1').set({
  area: 'technique', text: 'Bowing is steadier; keep the wrist loose on the E string.',
  teacherUid: 'teacher', date: day(-1), createdAt: new Date(),
});

// A December fee for Veer, due; paid at the desk it gets a receipt (step 5).
await db.doc('invoices/stu-veer_2026-12').set({
  studentId: 'stu-veer', studentName: 'Veer Testchild', guardianIds: ['gd-lakshmi'], branchId: 'kondapur',
  period: '2026-12', label: 'Violin monthly fee', amountPaise: 250000, dueDate: day(2), status: 'due',
  createdBy: 'seed', createdAt: new Date(),
});

// Student sign-in for Asha (role and studentId come from claims).
try { await auth.deleteUser('student-asha'); } catch {}
await auth.createUser({ uid: 'student-asha', email: 'asha.student@samaveda.test', displayName: 'Asha Testchild', password: 'Test-Only-2026!' });
await auth.setCustomUserClaims('student-asha', { role: 'student', studentId: 'stu-asha' });
await db.doc('users/student-asha').set({ role: 'student', studentId: 'stu-asha', status: 'active' });
await db.doc('students/stu-asha').update({ authUid: 'student-asha' });

// Student sign-in for Veer (has classes, practice and a fee).
try { await auth.deleteUser('student-veer'); } catch {}
await auth.createUser({ uid: 'student-veer', email: 'veer.student@samaveda.test', displayName: 'Veer Testchild', password: 'Test-Only-2026!' });
await auth.setCustomUserClaims('student-veer', { role: 'student', studentId: 'stu-veer' });
await db.doc('users/student-veer').set({ role: 'student', studentId: 'stu-veer', status: 'active' });
await db.doc('students/stu-veer').update({ authUid: 'student-veer' });
console.log('Seeded synthetic data. Staff password: Test-Only-2026!');
void now;
