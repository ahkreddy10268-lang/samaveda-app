'use strict';

// SaMaVeDa backend: every privileged write goes through these callables.
// The Admin SDK bypasses Firestore Security Rules, so EACH function checks
// authentication, role, account status, branch scope and input itself, and
// writes an audit record.

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { setGlobalOptions } = require('firebase-functions/v2');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();
const { FieldValue } = require('firebase-admin/firestore');
const { createDemoRequest, ReferenceExhausted } = require('./reference');
const { inviteDelivery } = require('./invite');

const EMULATOR = process.env.FUNCTIONS_EMULATOR === 'true';

// Real people's data stays off until the academy approves privacy and
// consent wording: until then every record must be flagged synthetic.
const LIVE_PERSONAL_DATA = process.env.LIVE_PERSONAL_DATA === 'true';

// Consent versions the academy has approved. Empty: consent capture is
// disabled until legally approved text exists.
const APPROVED_CONSENT_VERSIONS = [];

setGlobalOptions({ region: 'asia-south1', maxInstances: 10 });
const opts = { enforceAppCheck: !EMULATOR };

const COURSES = ['vocal', 'violin', 'keyboard'];
const BRANCHES = ['gachibowli', 'kondapur', 'nallagandla', 'miyapur', 'madinaguda'];
const STAFF_ROLES = ['admin', 'staff', 'teacher'];
const PREFERRED_TIMES = ['morning', 'afternoon', 'evening'];
const PREFERRED_DAYS_AHEAD = 60;
// Booking (Stitch G35–G36): online learners, international numbers, extras.
const BOOKING_FOR = ['myself', 'myChild', 'someoneElse'];
const MODES = ['inPerson', 'online'];
const WEEKDAYS = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const DIAL_CODES = ['+91', '+1', '+44', '+61', '+65', '+971', '+49', '+81'];
const COUNTRIES = ['IN', 'US', 'GB', 'CA', 'AU', 'SG', 'AE'];
const TIME_ZONES = ['IST', 'ET', 'PT', 'GMT', 'SGT', 'AEST'];
const EXPERIENCE = ['beginner', 'someLessons', 'twoPlusYears'];
const RELATIONSHIPS = ['mother', 'father', 'guardian', 'other'];
const ADMISSION_FLOW = {
  enquiry: ['demo_scheduled', 'applied', 'closed'],
  demo_scheduled: ['applied', 'closed'],
  // Stitch C11: the academy can ask the family for more before deciding.
  applied: ['admitted', 'follow_up', 'closed'],
  follow_up: ['applied', 'admitted', 'closed'],
  admitted: [],
  closed: ['enquiry'],
};
const ADMIN_FRESH_SECONDS = 60 * 60;

// ---------------------------------------------------------------- helpers

const fail = (code, message) => { throw new HttpsError(code, message); };

/** Verifies the caller and returns { uid, role, branches }. */
async function requireCaller(req, roles, { fresh = false } = {}) {
  if (!req.auth) fail('unauthenticated', 'Sign in first.');
  const token = req.auth.token;
  const role = token.role || '';
  if (!roles.includes(role)) fail('permission-denied', 'Not allowed for your role.');
  const user = await admin.auth().getUser(req.auth.uid);
  if (user.disabled) fail('permission-denied', 'account-disabled');
  if (fresh && role === 'admin') {
    const age = Date.now() / 1000 - (token.auth_time || 0);
    if (age > ADMIN_FRESH_SECONDS) fail('failed-precondition', 'reauth-required');
  }
  return { uid: req.auth.uid, role, branches: token.branches || [] };
}

function requireBranch(caller, branchId) {
  if (caller.role === 'admin') return;
  if (!caller.branches.includes(branchId)) {
    fail('permission-denied', 'Outside your branches.');
  }
}

function text(v, name, { min = 1, max = 80, pattern } = {}) {
  if (typeof v !== 'string') fail('invalid-argument', `${name} is required.`);
  const s = v.trim();
  if (s.length < min || s.length > max) fail('invalid-argument', `${name} length is invalid.`);
  if (pattern && !pattern.test(s)) fail('invalid-argument', `${name} is invalid.`);
  return s;
}

const NAME = /^[\p{L} .'-]+$/u;
const name = (v, field) => text(v, field, { min: 2, max: 60, pattern: NAME });

function oneOf(v, list, field) {
  if (!list.includes(v)) fail('invalid-argument', `${field} is invalid.`);
  return v;
}

/** Indian mobile in E.164 (+91 then 10 digits starting 6–9). */
const phone = (v) => text(v, 'phone', { min: 13, max: 13, pattern: /^\+91[6-9]\d{9}$/ });
const email = (v) => text(v, 'email', { min: 5, max: 120, pattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/ }).toLowerCase();

/** A YYYY-MM-DD date from yesterday (time zones) to 60 days ahead. */
function preferredDate(v) {
  const s = text(v, 'preferredDate', { min: 10, max: 10, pattern: /^\d{4}-\d{2}-\d{2}$/ });
  const day = Date.parse(`${s}T00:00:00Z`);
  const today = Date.UTC(new Date().getUTCFullYear(), new Date().getUTCMonth(), new Date().getUTCDate());
  if (Number.isNaN(day) || new Date(day).toISOString().slice(0, 10) !== s
      || day < today - 86400000 || day > today + PREFERRED_DAYS_AHEAD * 86400000) {
    fail('invalid-argument', 'Choose a date within the next two months.');
  }
  return s;
}

function requireSynthetic(data) {
  if (!LIVE_PERSONAL_DATA && data.synthetic !== true) {
    fail('failed-precondition', 'live-data-disabled');
  }
}

function audit(tx, caller, action, targetType, targetId, details = {}) {
  const ref = db.collection('auditLogs').doc();
  const entry = {
    actorUid: caller ? caller.uid : null,
    actorRole: caller ? caller.role : 'public',
    action,
    targetType,
    targetId,
    details,
    at: FieldValue.serverTimestamp(),
  };
  return tx ? tx.set(ref, entry) : ref.set(entry);
}

// ------------------------------------------------------------- staff accounts

/** Admin invites a teacher, staff member or another admin by email. */
exports.inviteStaff = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin'], { fresh: true });
  const d = req.data || {};
  const role = oneOf(d.role, STAFF_ROLES, 'role');
  const mail = email(d.email);
  const displayName = name(d.displayName, 'name');
  const branches = role === 'admin' ? [] : (Array.isArray(d.branchIds) ? d.branchIds : []);
  if (role !== 'admin' && branches.length === 0) fail('invalid-argument', 'Choose at least one branch.');
  branches.forEach((b) => oneOf(b, BRANCHES, 'branch'));

  let user;
  try {
    user = await admin.auth().getUserByEmail(mail);
    const existing = user.customClaims && user.customClaims.role;
    if (existing && existing !== role) fail('already-exists', 'This email already has another role.');
  } catch (e) {
    if (e instanceof HttpsError) throw e;
    user = await admin.auth().createUser({ email: mail, displayName, emailVerified: false });
  }
  await admin.auth().setCustomUserClaims(user.uid, { role, branches });
  await db.collection('users').doc(user.uid).set({
    role, displayName, email: mail, branches, status: 'invited',
    invitedBy: caller.uid, invitedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  // Never written to Firestore, logs or audit: only returned (local tests).
  const { delivery, link } = await inviteDelivery(process.env,
    () => admin.auth().generatePasswordResetLink(mail));
  const invite = await db.collection('invitations').add({
    uid: user.uid, email: mail, role, branches,
    status: delivery === 'pending' ? 'pending_delivery' : 'local_test_link',
    createdBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
  });
  await audit(null, caller, 'staff.invited', 'user', user.uid, { role, branches });
  return { uid: user.uid, invitationId: invite.id, delivery, link };
});

/** Admin disables or re-enables any account (not their own). */
exports.setAccountDisabled = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin'], { fresh: true });
  const uid = text(req.data && req.data.uid, 'uid', { max: 128 });
  const disabled = req.data.disabled === true;
  if (uid === caller.uid) fail('failed-precondition', 'You cannot disable your own account.');
  await admin.auth().updateUser(uid, { disabled });
  if (disabled) await admin.auth().revokeRefreshTokens(uid);
  // Rules check this marker, so reads stop before the old ID token expires.
  const marker = db.collection('disabledAccounts').doc(uid);
  await (disabled ? marker.set({ at: FieldValue.serverTimestamp(), by: caller.uid }) : marker.delete());
  await db.collection('users').doc(uid).set(
    { status: disabled ? 'disabled' : 'active' }, { merge: true });
  await audit(null, caller, disabled ? 'account.disabled' : 'account.enabled', 'user', uid);
  return { uid, disabled };
});

// ------------------------------------------------------- students & guardians

exports.createGuardian = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  requireSynthetic(d);
  const record = {
    displayName: name(d.displayName, 'name'),
    phone: phone(d.phone),
    email: d.email ? email(d.email) : null,
    status: 'invited',
    uid: null,
    studentIds: [],
    // Staff-created guardians stay visible to that staff's branches until
    // linked; linking then derives branches from the children.
    branchIds: caller.role === 'staff' ? caller.branches : [],
    synthetic: d.synthetic === true,
    createdBy: caller.uid,
    createdAt: FieldValue.serverTimestamp(),
  };
  const dupe = await db.collection('guardians').where('phone', '==', record.phone).limit(1).get();
  if (!dupe.empty) fail('already-exists', 'A guardian with this phone already exists.');
  const ref = db.collection('guardians').doc();
  await ref.set(record);
  await audit(null, caller, 'guardian.created', 'guardian', ref.id);
  return { guardianId: ref.id };
});

exports.createStudent = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  requireSynthetic(d);
  const branchId = oneOf(d.branchId, BRANCHES, 'branch');
  requireBranch(caller, branchId);
  const courseIds = Array.isArray(d.courseIds) ? d.courseIds : [];
  if (courseIds.length === 0) fail('invalid-argument', 'Choose at least one course.');
  courseIds.forEach((c) => oneOf(c, COURSES, 'course'));
  const ref = db.collection('students').doc();
  await ref.set({
    firstName: name(d.firstName, 'first name'),
    lastName: name(d.lastName, 'last name'),
    branchId,
    courseIds: [...new Set(courseIds)],
    guardianIds: [],
    teacherUids: [],
    authUid: null,
    status: 'active',
    synthetic: d.synthetic === true,
    createdBy: caller.uid,
    createdAt: FieldValue.serverTimestamp(),
  });
  await audit(null, caller, 'student.created', 'student', ref.id, { branchId });
  return { studentId: ref.id };
});

/** Links a guardian to a student (many-to-many) with the relationship. */
/** Admin marks a parent as also a learner (parent-learner, owner 2026-12-19). */
exports.setGuardianLearner = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin'], { fresh: true });
  const d = req.data || {};
  const guardianId = text(d.guardianId, 'guardianId', { max: 64 });
  const learner = d.learner === true;
  const ref = db.collection('guardians').doc(guardianId);
  const g = await ref.get();
  if (!g.exists) fail('not-found', 'Guardian not found.');
  await ref.update({ learner, updatedAt: FieldValue.serverTimestamp() });
  await audit(null, caller, learner ? 'guardian.learnerOn' : 'guardian.learnerOff', 'guardian', guardianId);
  return { guardianId, learner };
});

exports.linkGuardian = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const guardianId = text(d.guardianId, 'guardianId', { max: 64 });
  const relationship = oneOf(d.relationship, RELATIONSHIPS, 'relationship');
  return db.runTransaction(async (tx) => {
    const sRef = db.collection('students').doc(studentId);
    const gRef = db.collection('guardians').doc(guardianId);
    const [s, g] = await Promise.all([tx.get(sRef), tx.get(gRef)]);
    if (!s.exists || !g.exists) fail('not-found', 'Student or guardian not found.');
    requireBranch(caller, s.data().branchId);
    if (s.data().guardianIds.includes(guardianId)) fail('already-exists', 'Already linked.');
    tx.update(sRef, { guardianIds: FieldValue.arrayUnion(guardianId) });
    tx.update(gRef, {
      studentIds: FieldValue.arrayUnion(studentId),
      branchIds: FieldValue.arrayUnion(s.data().branchId),
    });
    tx.set(db.collection('guardianLinks').doc(`${studentId}_${guardianId}`), {
      studentId, guardianId, branchId: s.data().branchId, relationship,
      verifiedBy: caller.uid, verifiedAt: FieldValue.serverTimestamp(),
      consent: null,
    });
    audit(tx, caller, 'guardian.linked', 'student', studentId, { guardianId, relationship });
    return { linked: true };
  });
});

exports.unlinkGuardian = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const guardianId = text(d.guardianId, 'guardianId', { max: 64 });
  return db.runTransaction(async (tx) => {
    const sRef = db.collection('students').doc(studentId);
    const gRef = db.collection('guardians').doc(guardianId);
    const [s, g] = await Promise.all([tx.get(sRef), tx.get(gRef)]);
    if (!s.exists || !g.exists) fail('not-found', 'Student or guardian not found.');
    requireBranch(caller, s.data().branchId);
    const remaining = g.data().studentIds.filter((id) => id !== studentId);
    const others = await Promise.all(remaining.map((id) => tx.get(db.collection('students').doc(id))));
    tx.update(sRef, { guardianIds: FieldValue.arrayRemove(guardianId) });
    tx.update(gRef, {
      studentIds: remaining,
      branchIds: [...new Set(others.filter((o) => o.exists).map((o) => o.data().branchId))],
    });
    tx.delete(db.collection('guardianLinks').doc(`${studentId}_${guardianId}`));
    audit(tx, caller, 'guardian.unlinked', 'student', studentId, { guardianId });
    return { unlinked: true };
  });
});

/**
 * First phone sign-in: a guardian the academy invited claims access. The
 * phone number comes from the verified ID token, never from the client.
 */
exports.claimGuardianAccess = onCall(opts, async (req) => {
  if (!req.auth) fail('unauthenticated', 'Sign in first.');
  const token = req.auth.token;
  const phoneNumber = token.phone_number;
  if (!phoneNumber) fail('failed-precondition', 'Sign in with your phone number.');
  if (token.role && token.role !== 'guardian') fail('failed-precondition', 'This account has another role.');
  const user = await admin.auth().getUser(req.auth.uid);
  if (user.disabled) fail('permission-denied', 'account-disabled');
  const found = await db.collection('guardians').where('phone', '==', phoneNumber).limit(1).get();
  if (found.empty) fail('not-found', 'not-invited');
  const g = found.docs[0];
  if (g.data().status === 'disabled') fail('permission-denied', 'account-disabled');
  if (g.data().uid && g.data().uid !== req.auth.uid) fail('already-exists', 'Already claimed.');
  await admin.auth().setCustomUserClaims(req.auth.uid, { role: 'guardian', guardianId: g.id });
  await g.ref.update({ uid: req.auth.uid, status: 'active', activatedAt: FieldValue.serverTimestamp() });
  await db.collection('users').doc(req.auth.uid).set({
    role: 'guardian', guardianId: g.id, phone: phoneNumber, status: 'active',
  }, { merge: true });
  await audit(null, { uid: req.auth.uid, role: 'guardian' }, 'guardian.activated', 'guardian', g.id);
  return { guardianId: g.id };
});

/** Consent capture: refuses until the academy approves a consent version. */
exports.recordGuardianConsent = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['guardian']);
  const d = req.data || {};
  const version = text(d.version, 'version', { max: 40 });
  if (!APPROVED_CONSENT_VERSIONS.includes(version)) fail('failed-precondition', 'consent-not-configured');
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const guardianId = req.auth.token.guardianId;
  const link = await db.collection('guardianLinks').doc(`${studentId}_${guardianId}`).get();
  if (!link.exists) fail('permission-denied', 'Not linked to this student.');
  const ref = await db.collection('consents').add({
    guardianId, studentId, version, relationship: link.data().relationship,
    acceptedBy: caller.uid, acceptedAt: FieldValue.serverTimestamp(),
  });
  await link.ref.update({ consent: { version, consentId: ref.id } });
  await audit(null, caller, 'consent.recorded', 'student', studentId, { version });
  return { consentId: ref.id };
});

// ---------------------------------------------------------------- admissions

exports.createAdmission = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const branchId = oneOf(d.branchId, BRANCHES, 'branch');
  requireBranch(caller, branchId);
  const courseId = oneOf(d.courseId, COURSES, 'course');
  const studentId = d.studentId ? text(d.studentId, 'studentId', { max: 64 }) : null;
  const demoRequestId = d.demoRequestId ? text(d.demoRequestId, 'demoRequestId', { max: 64 }) : null;
  if (!studentId && !demoRequestId) fail('invalid-argument', 'Link a student or an enquiry.');
  if (studentId && !(await db.collection('students').doc(studentId).get()).exists) {
    fail('not-found', 'Student not found.');
  }
  let label = null;
  let reference = null;
  if (demoRequestId) {
    const r = await db.collection('demoRequests').doc(demoRequestId).get();
    if (!r.exists) fail('not-found', 'Enquiry not found.');
    label = r.data().learnerFirstName || r.data().contactName;
    reference = r.data().reference || null;
    await r.ref.update({ status: 'in_admission' });
  }
  const status = studentId ? 'applied' : 'enquiry';
  const ref = await db.collection('admissions').add({
    studentId, demoRequestId, reference, label, courseId, branchId, status,
    history: [{ status, by: caller.uid, at: new Date().toISOString() }],
    createdBy: caller.uid,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  await audit(null, caller, 'admission.created', 'admission', ref.id, { status, branchId });
  return { admissionId: ref.id, status };
});

exports.updateAdmissionStatus = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const admissionId = text(d.admissionId, 'admissionId', { max: 64 });
  const next = oneOf(d.status, Object.keys(ADMISSION_FLOW), 'status');
  const note = d.note ? text(d.note, 'note', { max: 280 }) : null;
  const studentId = d.studentId ? text(d.studentId, 'studentId', { max: 64 }) : null;
  return db.runTransaction(async (tx) => {
    const ref = db.collection('admissions').doc(admissionId);
    const a = await tx.get(ref);
    if (!a.exists) fail('not-found', 'Admission not found.');
    requireBranch(caller, a.data().branchId);
    const current = a.data().status;
    if (!ADMISSION_FLOW[current].includes(next)) {
      fail('failed-precondition', `Cannot move from ${current} to ${next}.`);
    }
    const linkedStudent = studentId || a.data().studentId;
    if (next === 'admitted') {
      if (!linkedStudent) fail('failed-precondition', 'Create or link the student record first.');
      const s = await tx.get(db.collection('students').doc(linkedStudent));
      if (!s.exists) fail('not-found', 'Student not found.');
      if (s.data().guardianIds.length === 0) fail('failed-precondition', 'Link at least one guardian first.');
    }
    tx.update(ref, {
      status: next,
      studentId: linkedStudent,
      history: FieldValue.arrayUnion({ status: next, note, by: caller.uid, at: new Date().toISOString() }),
      updatedAt: FieldValue.serverTimestamp(),
    });
    audit(tx, caller, 'admission.status', 'admission', admissionId, { from: current, to: next });
    return { status: next };
  });
});

// ------------------------------------------------------------- public guests

/** Guest demo request. App Check enforced in production; rate-limited. */
exports.submitDemoRequest = onCall(opts, async (req) => {
  const d = req.data || {};
  requireSynthetic(d);
  const bookingFor = oneOf(d.bookingFor, BOOKING_FOR, 'bookingFor');
  const mode = d.mode == null ? 'inPerson' : oneOf(d.mode, MODES, 'mode');
  const dialCode = d.dialCode == null ? '+91' : oneOf(d.dialCode, DIAL_CODES, 'dialCode');
  // Indian numbers keep the bare 10 digits (as before); others are stored E.164.
  const mobile = dialCode === '+91'
    ? text(d.mobile, 'mobile', { min: 10, max: 10, pattern: /^[6-9]\d{9}$/ })
    : dialCode + text(d.mobile, 'mobile', { min: 6, max: 14, pattern: /^\d+$/ });
  const optional = (v, check) => (v == null || v === '' ? null : check(v));
  const record = {
    courseId: oneOf(d.courseId, COURSES, 'course'),
    mode,
    // Online learners have no branch; the academy arranges the class.
    branchId: mode === 'online' ? null : oneOf(d.branchId, BRANCHES, 'branch'),
    bookingFor,
    contactName: name(d.contactName, 'name'),
    mobile,
    learnerFirstName: bookingFor === 'myself' ? null : name(d.learnerFirstName, 'learner name'),
    learnerAge: optional(d.learnerAge, (v) => {
      if (!Number.isInteger(v) || v < 3 || v > 99) fail('invalid-argument', 'learnerAge is invalid.');
      return v;
    }),
    email: optional(d.email, email),
    message: optional(d.message, (v) => text(v, 'message', { max: 500 })),
    experience: optional(d.experience, (v) => oneOf(v, EXPERIENCE, 'experience')),
    country: mode === 'online' ? optional(d.country, (v) => oneOf(v, COUNTRIES, 'country')) : null,
    timeZone: mode === 'online' ? optional(d.timeZone, (v) => oneOf(v, TIME_ZONES, 'timeZone')) : null,
    // Preferences only; the academy confirms the actual slot.
    preferredDays: optional(d.preferredDays, (v) => {
      if (!Array.isArray(v) || v.length > 7 || !v.every((x) => WEEKDAYS.includes(x))) {
        fail('invalid-argument', 'preferredDays is invalid.');
      }
      return [...new Set(v)];
    }),
    preferredSlot: optional(d.preferredSlot, (v) => text(v, 'preferredSlot', { max: 40 })),
    preferredDate: d.preferredDate == null ? null : preferredDate(d.preferredDate),
    preferredTime: d.preferredTime == null ? null : oneOf(d.preferredTime, PREFERRED_TIMES, 'preferredTime'),
    status: 'new',
    synthetic: d.synthetic === true,
    createdAt: FieldValue.serverTimestamp(),
  };
  const since = new Date(Date.now() - 10 * 60 * 1000);
  const recent = await db.collection('demoRequests')
    .where('mobile', '==', mobile).where('createdAt', '>', since).limit(1).get();
  if (!recent.empty) fail('resource-exhausted', 'A request was just sent for this number.');
  let created;
  try {
    created = await createDemoRequest(db, record);
  } catch (e) {
    if (e instanceof ReferenceExhausted) fail('unavailable', 'Please try again.');
    throw e;
  }
  await audit(null, null, 'demoRequest.created', 'demoRequest', created.id,
    { branchId: record.branchId, reference: created.reference });
  // Only the friendly reference leaves the server; the document id stays internal.
  return { reference: created.reference };
});


/** The newest note in an admission's history (follow-up or decision reason). */
function latestNote(a) {
  const h = (a.history || []).filter((e) => e.note);
  return h.length ? h[h.length - 1].note : null;
}

/**
 * Stitch C01–C07: the family who booked a demo asks for admission. The
 * guest proves the demo request is theirs with the verified phone, as in the
 * guest journey; the admission lands in the branch's queue as 'applied'.
 */
exports.submitAdmissionRequest = onCall(opts, async (req) => {
  const d = req.data || {};
  requireSynthetic(d);
  const demo = await guestRequest(req, d.reference);
  const r = demo.data();
  const mode = oneOf(d.mode, MODES, 'mode');
  const branchId = mode === 'online' ? null : oneOf(d.branchId, BRANCHES, 'branch');
  const days = d.preferredDays;
  if (!Array.isArray(days) || days.length < 1 || days.length > 7
      || !days.every((x) => WEEKDAYS.includes(x))) {
    fail('invalid-argument', 'preferredDays is invalid.');
  }
  const learnerAge = d.learnerAge == null ? null : int(d.learnerAge, 'learnerAge', 3, 99);
  const request = {
    courseId: oneOf(d.courseId || r.courseId, COURSES, 'course'),
    mode,
    branchId,
    preferredDays: [...new Set(days)],
    preferredTime: oneOf(d.preferredTime, PREFERRED_TIMES, 'preferredTime'),
    learnerFirstName: name(d.learnerFirstName, 'learner first name'),
    learnerLastName: name(d.learnerLastName, 'learner last name'),
    learnerAge,
    contactName: name(d.contactName || r.contactName, 'name'),
    email: d.email == null || d.email === '' ? null : email(d.email),
    note: d.note == null || d.note === '' ? null : text(d.note, 'note', { max: 500 }),
  };
  const open = await db.collection('admissions').where('demoRequestId', '==', demo.id).get();
  if (open.docs.some((a) => a.data().status !== 'closed')) {
    fail('already-exists', 'An admission request is already open for this demo.');
  }
  const status = 'applied';
  const ref = await db.collection('admissions').add({
    studentId: null,
    demoRequestId: demo.id,
    reference: r.reference || null,
    label: `${request.learnerFirstName} ${request.learnerLastName}`,
    courseId: request.courseId,
    // Online admissions are handled by the academy office (no branch).
    branchId: request.branchId,
    status,
    source: 'family',
    request,
    synthetic: d.synthetic === true,
    history: [{ status, by: 'family', at: new Date().toISOString() }],
    createdBy: req.auth.uid,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  await demo.ref.update({ status: 'in_admission' });
  await audit(null, null, 'admission.requested', 'admission', ref.id,
    { branchId: request.branchId, reference: r.reference || null });
  return { status };
});

// ------------------------------------------------------- teaching structure
// Batches (recurring classes), enrolments, dated sessions and attendance
// (docs/DATA_MODEL_PROPOSAL.md §2.3–2.4, D90). A child's enrolments and
// attendance live under students/{id}/… so guardian and student reads reuse
// the student's own link.

const LEVELS = ['beginners', 'juniors', 'intermediate', 'advanced'];
const DAYS = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const MARKS = ['present', 'late', 'absent'];
const IST_MS = 330 * 60 * 1000;

/** YYYY-MM-DD in India time for [ms]. */
const istDay = (ms) => new Date(ms + IST_MS).toISOString().slice(0, 10);
/** mon..sun for a YYYY-MM-DD. */
const weekday = (day) => DAYS[(new Date(`${day}T00:00:00Z`).getUTCDay() + 6) % 7];

function int(v, field, min, max) {
  if (!Number.isInteger(v) || v < min || v > max) fail('invalid-argument', `${field} is invalid.`);
  return v;
}

// ------------------------------------------------- guest request journey
// Stitch G41–G49. A guest proves the request is theirs by signing in with
// the mobile number they gave (phone OTP); no role or account is created.

const REFERENCE = /^SMV-[A-HJ-NP-Z2-9]{6}$/;

/** The verified phone, in the form demo requests store it. */
function guestMobile(req) {
  const p = req.auth && req.auth.token && req.auth.token.phone_number;
  if (!p) fail('unauthenticated', 'Verify your mobile number first.');
  return p.startsWith('+91') ? p.slice(3) : p;
}

const iso = (t) => (t && typeof t.toDate === 'function' ? t.toDate().toISOString() : null);

async function guestRequest(req, reference) {
  const mobile = guestMobile(req);
  const ref = text(reference, 'reference', { min: 10, max: 10, pattern: REFERENCE });
  const found = await db.collection('demoRequests').where('reference', '==', ref).limit(1).get();
  // Same answer for "no such request" and "not yours": nothing leaks.
  if (found.empty || found.docs[0].data().mobile !== mobile) fail('not-found', 'Request not found.');
  return found.docs[0];
}

/** The verified guest's demo requests, newest first, with journey status. */
exports.myDemoRequests = onCall(opts, async (req) => {
  const mobile = guestMobile(req);
  const snap = await db.collection('demoRequests').where('mobile', '==', mobile).limit(20).get();
  const out = [];
  for (const doc of snap.docs) {
    const r = doc.data();
    const adm = await db.collection('admissions').where('demoRequestId', '==', doc.id).limit(1).get();
    out.push({
      reference: r.reference || null,
      createdAt: iso(r.createdAt),
      courseId: r.courseId, mode: r.mode || 'inPerson', branchId: r.branchId || null,
      bookingFor: r.bookingFor, contactName: r.contactName, learnerFirstName: r.learnerFirstName || null,
      learnerAge: r.learnerAge || null, email: r.email || null, message: r.message || null,
      dialCode: r.mobile.startsWith('+') ? null : '+91', mobile: r.mobile,
      preferredDays: r.preferredDays || [], preferredSlot: r.preferredSlot || null,
      preferredTime: r.preferredTime || null,
      visit: r.visit || null, changeRequest: r.changeRequest || null,
      admissionStatus: adm.empty ? null : adm.docs[0].data().status,
      admissionNote: adm.empty ? null : latestNote(adm.docs[0].data()),
    });
  }
  out.sort((a, b) => String(b.createdAt).localeCompare(String(a.createdAt)));
  return { requests: out };
});

/** Guest asks to move or cancel a confirmed visit; the academy decides. */
exports.requestVisitChange = onCall(opts, async (req) => {
  const d = req.data || {};
  const doc = await guestRequest(req, d.reference);
  const visit = doc.data().visit;
  if (!visit || visit.status !== 'confirmed') fail('failed-precondition', 'No confirmed visit to change.');
  const kind = oneOf(d.kind, ['reschedule', 'cancel'], 'kind');
  const move = kind === 'reschedule';
  const change = {
    kind,
    branchId: move ? oneOf(d.branchId, BRANCHES, 'branch') : null,
    day: move ? oneOf(d.day, WEEKDAYS, 'day') : null,
    time: move ? text(d.time, 'time', { max: 40 }) : null,
    reason: d.reason == null || d.reason === '' ? null : text(d.reason, 'reason', { max: 300 }),
    status: 'pending',
    at: new Date().toISOString(),
  };
  await doc.ref.update({ changeRequest: change });
  await audit(null, null, 'demoVisit.changeRequested', 'demoRequest', doc.id, { kind });
  return { changeRequest: change };
});

/** Staff confirm a demo visit (date, time, branch) for a request. */
exports.scheduleDemoVisit = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const branchId = oneOf(d.branchId, BRANCHES, 'branch');
  requireBranch(caller, branchId);
  const r = await db.collection('demoRequests').doc(text(d.demoRequestId, 'demoRequestId', { max: 64 })).get();
  if (!r.exists) fail('not-found', 'Enquiry not found.');
  const visit = {
    date: preferredDate(d.date),
    time: text(d.time, 'time', { max: 40 }),
    branchId,
    status: 'confirmed',
    by: caller.uid,
    at: new Date().toISOString(),
  };
  // A new confirmation settles any pending change request.
  await r.ref.update({ visit, changeRequest: null });
  await audit(null, caller, 'demoVisit.scheduled', 'demoRequest', r.id, { branchId });
  return { visit };
});

/** Staff mark a confirmed visit completed or cancelled. */
exports.setDemoVisitStatus = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const r = await db.collection('demoRequests').doc(text(d.demoRequestId, 'demoRequestId', { max: 64 })).get();
  if (!r.exists) fail('not-found', 'Enquiry not found.');
  const visit = r.data().visit;
  if (!visit) fail('failed-precondition', 'No visit scheduled.');
  requireBranch(caller, visit.branchId);
  const status = oneOf(d.status, ['completed', 'cancelled'], 'status');
  await r.ref.update({ 'visit.status': status, changeRequest: null });
  await audit(null, caller, 'demoVisit.' + status, 'demoRequest', r.id, { branchId: visit.branchId });
  return { status };
});

async function requireTeacherFor(branchId, uid) {
  if (uid == null) return null;
  const t = await db.collection('users').doc(text(uid, 'teacher', { max: 128 })).get();
  if (!t.exists || t.data().role !== 'teacher' || !(t.data().branches || []).includes(branchId)) {
    fail('invalid-argument', 'Choose a teacher who works at this branch.');
  }
  return t.id;
}

/** Admin or branch staff create a batch (AE10). The teacher is optional. */
exports.createBatch = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  requireSynthetic(d);
  const branchId = oneOf(d.branchId, BRANCHES, 'branch');
  requireBranch(caller, branchId);
  const days = Array.isArray(d.days) ? [...new Set(d.days)] : [];
  if (days.length === 0) fail('invalid-argument', 'Choose at least one day.');
  days.forEach((x) => oneOf(x, DAYS, 'day'));
  const ref = db.collection('batches').doc();
  await ref.set({
    name: text(d.name, 'name', { min: 2, max: 60 }),
    branchId,
    courseId: oneOf(d.courseId, COURSES, 'course'),
    level: oneOf(d.level, LEVELS, 'level'),
    days: DAYS.filter((x) => days.includes(x)),
    startTime: text(d.startTime, 'startTime', { min: 5, max: 5, pattern: /^([01]\d|2[0-3]):[0-5]\d$/ }),
    durationMin: int(d.durationMin, 'durationMin', 15, 180),
    capacity: int(d.capacity, 'capacity', 1, 30),
    teacherUid: await requireTeacherFor(branchId, d.teacherUid ?? null),
    studentIds: [],
    status: 'active',
    synthetic: d.synthetic === true,
    createdBy: caller.uid,
    createdAt: FieldValue.serverTimestamp(),
  });
  await audit(null, caller, 'batch.created', 'batch', ref.id, { branchId });
  return { batchId: ref.id };
});

/** Enrols a student of the same branch and course; respects capacity. */
exports.enrolStudent = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const batchId = text(d.batchId, 'batchId', { max: 64 });
  return db.runTransaction(async (tx) => {
    const bRef = db.collection('batches').doc(batchId);
    const sRef = db.collection('students').doc(studentId);
    const upcoming = db.collection('sessions')
      .where('batchId', '==', batchId).where('date', '>=', istDay(Date.now()));
    const [b, s, future] = await Promise.all([tx.get(bRef), tx.get(sRef), tx.get(upcoming)]);
    if (!b.exists || !s.exists) fail('not-found', 'Batch or student not found.');
    const batch = b.data(); const student = s.data();
    requireBranch(caller, batch.branchId);
    if (student.branchId !== batch.branchId) fail('failed-precondition', 'Student is at another branch.');
    if (!(student.courseIds || []).includes(batch.courseId)) fail('failed-precondition', 'Student is not taking this course.');
    if (batch.studentIds.includes(studentId)) fail('already-exists', 'Already in this batch.');
    if (batch.studentIds.length >= batch.capacity) fail('resource-exhausted', 'batch-full');
    tx.update(bRef, { studentIds: FieldValue.arrayUnion(studentId) });
    future.docs.forEach((f) => tx.update(f.ref, { studentIds: FieldValue.arrayUnion(studentId) }));
    if (batch.teacherUid) tx.update(sRef, { teacherUids: FieldValue.arrayUnion(batch.teacherUid) });
    tx.set(sRef.collection('enrolments').doc(batchId), {
      batchId, branchId: batch.branchId, courseId: batch.courseId, name: batch.name,
      days: batch.days, startTime: batch.startTime, durationMin: batch.durationMin,
      teacherUid: batch.teacherUid, startDate: istDay(Date.now()), status: 'active',
      createdBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
    });
    audit(tx, caller, 'student.enrolled', 'student', studentId, { batchId });
    return { ok: true };
  });
});

/** Creates the batch's dated sessions for the next [weeks] (skips existing). */
exports.generateSessions = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const batchId = text(d.batchId, 'batchId', { max: 64 });
  const weeks = int(d.weeks, 'weeks', 1, 12);
  const b = await db.collection('batches').doc(batchId).get();
  if (!b.exists) fail('not-found', 'Batch not found.');
  const batch = b.data();
  requireBranch(caller, batch.branchId);
  let created = 0;
  for (let i = 0; i < weeks * 7; i++) {
    const day = istDay(Date.now() + i * 86400000);
    if (!batch.days.includes(weekday(day))) continue;
    try {
      await db.collection('sessions').doc(`${batchId}_${day}`).create({
        batchId, date: day, branchId: batch.branchId, courseId: batch.courseId, name: batch.name,
        startTime: batch.startTime, durationMin: batch.durationMin,
        teacherUid: batch.teacherUid, studentIds: batch.studentIds, status: 'scheduled',
        createdAt: FieldValue.serverTimestamp(),
      });
      created++;
    } catch (e) {
      if (e.code !== 6) throw e; // 6 = ALREADY_EXISTS: keep the existing session
    }
  }
  await audit(null, caller, 'sessions.generated', 'batch', batchId, { weeks, created });
  return { created };
});

/**
 * Cancels one upcoming session or moves it to another day and time (A20).
 * Admins, or staff of the session's branch. The change and its reason are
 * kept on the session so every schedule can show "what changed".
 */
exports.changeSession = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff'], { fresh: true });
  const d = req.data || {};
  const sessionId = text(d.sessionId, 'sessionId', { max: 100 });
  const action = oneOf(d.action, ['cancel', 'move'], 'action');
  const reason = text(d.reason, 'reason', { min: 3, max: 120 });
  const ref = db.collection('sessions').doc(sessionId);
  const snap = await ref.get();
  if (!snap.exists) fail('not-found', 'Session not found.');
  const s = snap.data();
  requireBranch(caller, s.branchId);
  const todayIst = istDay(Date.now());
  if (s.status !== 'scheduled' || s.date < todayIst) {
    fail('failed-precondition', 'Only upcoming scheduled sessions can change.');
  }
  const change = { kind: action, reason, fromDate: s.date, fromTime: s.startTime, by: caller.uid };
  if (action === 'cancel') {
    change.replacementPending = d.replacementPending === true;
    await ref.update({ status: 'cancelled', change, changedAt: FieldValue.serverTimestamp() });
  } else {
    const date = day(d.date, 'date');
    if (date < todayIst) fail('invalid-argument', 'Choose today or a later date.');
    const startTime = text(d.startTime, 'startTime', { min: 5, max: 5, pattern: /^([01]\d|2[0-3]):[0-5]\d$/ });
    const clash = await db.collection('sessions')
      .where('batchId', '==', s.batchId).where('date', '==', date).get();
    if (clash.docs.some((x) => x.id !== sessionId && x.data().status !== 'cancelled')) {
      fail('already-exists', 'This class already meets that day.');
    }
    await ref.update({ date, startTime, change, changedAt: FieldValue.serverTimestamp() });
  }
  await audit(null, caller, `session.${action === 'cancel' ? 'cancelled' : 'moved'}`, 'session', sessionId, { reason });
  return { ok: true };
});

/**
 * Marks attendance for a session that has started (T04/TE04). The session's
 * teacher, admins, or staff of its branch. Everyone not listed stays present.
 */
exports.markAttendance = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff', 'teacher']);
  const d = req.data || {};
  const sessionId = text(d.sessionId, 'sessionId', { max: 100 });
  const marks = d.marks && typeof d.marks === 'object' ? d.marks : {};
  return db.runTransaction(async (tx) => {
    const ref = db.collection('sessions').doc(sessionId);
    const snap = await tx.get(ref);
    if (!snap.exists) fail('not-found', 'Session not found.');
    const s = snap.data();
    if (caller.role === 'teacher') {
      if (s.teacherUid !== caller.uid) fail('permission-denied', 'Not your class.');
    } else {
      requireBranch(caller, s.branchId);
    }
    if (s.status === 'cancelled') fail('failed-precondition', 'This class was cancelled.');
    if (s.date > istDay(Date.now())) fail('failed-precondition', 'This class has not happened yet.');
    for (const [id, m] of Object.entries(marks)) {
      if (!s.studentIds.includes(id)) fail('invalid-argument', 'Student is not in this class.');
      oneOf(m, MARKS, 'mark');
    }
    const counts = { present: 0, late: 0, absent: 0 };
    for (const id of s.studentIds) {
      const status = marks[id] || 'present';
      counts[status]++;
      tx.set(db.collection('students').doc(id).collection('attendance').doc(sessionId), {
        sessionId, batchId: s.batchId, date: s.date, name: s.name, branchId: s.branchId,
        teacherUid: s.teacherUid, status, markedBy: caller.uid, markedAt: FieldValue.serverTimestamp(),
      });
    }
    tx.update(ref, { status: 'done', counts });
    audit(tx, caller, 'attendance.marked', 'session', sessionId, counts);
    return counts;
  });
});

// ------------------------------------------------ practice and observations
// D90 step 3. Assignments are copied to each child (students/{id}/practice)
// so family reads reuse the child's link. Practice notes are private to the
// student (students/{id}/practiceNotes). Observations are words, no marks.

const AREAS = ['shruti', 'laya', 'technique', 'expression', 'confidence', 'overall'];
const FEELINGS = ['easy', 'okay', 'hard'];

/** A child record must be synthetic until live data is approved. */
function requireSyntheticStudent(student) {
  if (!LIVE_PERSONAL_DATA && student.synthetic !== true) fail('failed-precondition', 'live-data-disabled');
}

function day(v, field) {
  const s = text(v, field, { min: 10, max: 10, pattern: /^\d{4}-\d{2}-\d{2}$/ });
  if (Number.isNaN(Date.parse(`${s}T00:00:00Z`))) fail('invalid-argument', `${field} is invalid.`);
  return s;
}

/** The class teacher sets practice for the whole class or some students (TE11). */
exports.setPractice = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['teacher', 'admin']);
  const d = req.data || {};
  const batchId = text(d.batchId, 'batchId', { max: 64 });
  const b = await db.collection('batches').doc(batchId).get();
  if (!b.exists) fail('not-found', 'Class not found.');
  const batch = b.data();
  if (caller.role === 'teacher' && batch.teacherUid !== caller.uid) fail('permission-denied', 'Not your class.');
  const chosen = Array.isArray(d.studentIds) && d.studentIds.length ? [...new Set(d.studentIds)] : batch.studentIds;
  if (chosen.length === 0) fail('failed-precondition', 'No students in this class yet.');
  chosen.forEach((id) => { if (!batch.studentIds.includes(id)) fail('invalid-argument', 'Student is not in this class.'); });
  const steps = Array.isArray(d.steps) ? d.steps.map((s, i) => text(s, `step ${i + 1}`, { max: 120 })) : [];
  if (steps.length > 10) fail('invalid-argument', 'At most 10 steps.');
  const due = d.due == null ? null : day(d.due, 'due');
  if (due && due < istDay(Date.now())) fail('invalid-argument', 'Choose a due date from today.');
  const assignment = {
    batchId, branchId: batch.branchId, courseId: batch.courseId, className: batch.name,
    teacherUid: batch.teacherUid,
    title: text(d.title, 'title', { min: 2, max: 80 }),
    instructions: text(d.instructions ?? '', 'instructions', { min: 0, max: 600 }),
    steps, due, askRecording: d.askRecording === true,
    studentIds: chosen, status: 'active',
    createdBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
  };
  const ref = db.collection('practiceAssignments').doc();
  const batchWrite = db.batch();
  batchWrite.set(ref, assignment);
  for (const id of chosen) {
    const { studentIds, ...copy } = assignment;
    void studentIds;
    batchWrite.set(db.collection('students').doc(id).collection('practice').doc(ref.id), copy);
  }
  await batchWrite.commit();
  await audit(null, caller, 'practice.set', 'batch', batchId, { assignmentId: ref.id, students: chosen.length });
  return { assignmentId: ref.id };
});

/** A student logs a practice session (timer or manual, SE03). */
exports.logPractice = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['student']);
  const studentId = req.auth.token.studentId;
  if (!studentId) fail('permission-denied', 'No student record.');
  const d = req.data || {};
  const s = await db.collection('students').doc(studentId).get();
  if (!s.exists) fail('not-found', 'Student not found.');
  requireSyntheticStudent(s.data());
  const minutes = int(d.minutes, 'minutes', 1, 180);
  if (!Number.isInteger(d.startMs)) fail('invalid-argument', 'startMs is invalid.');
  const now = Date.now();
  if (d.startMs > now + 5 * 60000 || d.startMs < now - 14 * 86400000) fail('invalid-argument', 'Practice must be from the last two weeks.');
  // The same start time is the same session: retries never double count.
  const id = `p${d.startMs}`;
  const assignmentId = d.assignmentId == null ? null : text(d.assignmentId, 'assignmentId', { max: 64 });
  if (assignmentId && !(await s.ref.collection('practice').doc(assignmentId).get()).exists) {
    fail('invalid-argument', 'Practice task not found.');
  }
  const log = {
    startMs: d.startMs, date: istDay(d.startMs), minutes, assignmentId,
    whatPractised: d.whatPractised == null ? null : text(d.whatPractised, 'whatPractised', { max: 80 }),
    howItWent: d.howItWent == null ? null : oneOf(d.howItWent, FEELINGS, 'howItWent'),
    source: d.source === 'manual' ? 'manual' : 'timer',
    branchId: s.data().branchId, teacherUids: s.data().teacherUids || [],
    createdAt: FieldValue.serverTimestamp(),
  };
  const w = db.batch();
  w.set(s.ref.collection('practiceLogs').doc(id), log);
  if (d.note != null && String(d.note).trim()) {
    w.set(s.ref.collection('practiceNotes').doc(id), { text: text(d.note, 'note', { max: 300 }), createdAt: FieldValue.serverTimestamp() });
  }
  await w.commit();
  await audit(null, caller, 'practice.logged', 'student', studentId, { minutes });
  return { logId: id };
});

/** A teacher of the student writes an observation in words (TE12). */
exports.addObservation = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['teacher', 'admin']);
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const s = await db.collection('students').doc(studentId).get();
  if (!s.exists) fail('not-found', 'Student not found.');
  if (caller.role === 'teacher' && !(s.data().teacherUids || []).includes(caller.uid)) {
    fail('permission-denied', 'Not your student.');
  }
  requireSyntheticStudent(s.data());
  const ref = s.ref.collection('observations').doc();
  await ref.set({
    area: oneOf(d.area, AREAS, 'area'),
    text: text(d.text, 'observation', { min: 3, max: 600 }),
    teacherUid: caller.uid, date: istDay(Date.now()),
    createdAt: FieldValue.serverTimestamp(),
  });
  await audit(null, caller, 'observation.added', 'student', studentId, { area: d.area });
  return { observationId: ref.id };
});

// ------------------------------------------------------ absence and make-ups
// D90 step 4 (PE03–PE08, AE04/AE05). Session ids are `${batchId}_${date}`,
// so a parent names a class by its enrolment and date. Notices for the
// teacher live on the session (`notices.{studentId}`); the family's copies
// live under students/{id}/absences and students/{id}/makeups.

const REASONS = ['unwell', 'travelling', 'exams', 'other'];
const LATE = [5, 10, 15, 20];
const UNDO_MS = 10 * 1000;

/** The caller must be a guardian linked to [studentId]; returns the student. */
async function requireGuardianOf(req, studentId) {
  const caller = await requireCaller(req, ['guardian']);
  const s = await db.collection('students').doc(studentId).get();
  if (!s.exists || !(s.data().guardianIds || []).includes(req.auth.token.guardianId)) {
    fail('permission-denied', 'Not linked to this student.');
  }
  requireSyntheticStudent(s.data());
  return { caller, student: s };
}

/** A session the student is in, from today on. */
async function requireUpcoming(sessionId, studentId, { todayOnly = false } = {}) {
  const snap = await db.collection('sessions').doc(sessionId).get();
  if (!snap.exists) fail('not-found', 'Class not found.');
  const s = snap.data();
  if (!s.studentIds.includes(studentId)) fail('permission-denied', 'Not in this class.');
  const today = istDay(Date.now());
  if (s.date < today || (todayOnly && s.date !== today)) fail('failed-precondition', 'This class has already happened.');
  return snap;
}

const fullName = (s) => `${s.firstName} ${s.lastName}`.trim();

/** PE03: a parent reports an absence; the teacher sees it at once. */
exports.reportAbsence = onCall(opts, async (req) => {
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const { caller, student } = await requireGuardianOf(req, studentId);
  const sessionId = text(d.sessionId, 'sessionId', { max: 100 });
  const session = await requireUpcoming(sessionId, studentId);
  const reason = d.reason == null ? null : oneOf(d.reason, REASONS, 'reason');
  const wantsMakeup = d.wantsMakeup === true;
  const s = session.data();
  const record = {
    studentId, sessionId, batchId: s.batchId, branchId: s.branchId, date: s.date, className: s.name,
    reason, wantsMakeup, status: 'sent', undoUntil: Date.now() + UNDO_MS,
    reportedBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
  };
  const id = `${sessionId}_${studentId}`;
  const w = db.batch();
  w.set(db.collection('absenceReports').doc(id), record);
  w.set(student.ref.collection('absences').doc(sessionId), record);
  w.update(session.ref, { [`notices.${studentId}`]: { kind: 'absent', reason, name: fullName(student.data()) } });
  await w.commit();
  await audit(null, caller, 'absence.reported', 'student', studentId, { sessionId });
  return { absenceId: id, undoUntil: record.undoUntil };
});

/** PE05: undo within 10 seconds. */
exports.undoAbsence = onCall(opts, async (req) => {
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const { caller, student } = await requireGuardianOf(req, studentId);
  const sessionId = text(d.sessionId, 'sessionId', { max: 100 });
  const ref = db.collection('absenceReports').doc(`${sessionId}_${studentId}`);
  const a = await ref.get();
  if (!a.exists || a.data().status !== 'sent') fail('not-found', 'Nothing to undo.');
  if (Date.now() > a.data().undoUntil) fail('failed-precondition', 'undo-expired');
  const w = db.batch();
  w.update(ref, { status: 'undone' });
  w.delete(student.ref.collection('absences').doc(sessionId));
  w.update(db.collection('sessions').doc(sessionId), { [`notices.${studentId}`]: FieldValue.delete() });
  await w.commit();
  await audit(null, caller, 'absence.undone', 'student', studentId, { sessionId });
  return { ok: true };
});

/** PE04: running late, today's class only. */
exports.reportLate = onCall(opts, async (req) => {
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const { caller, student } = await requireGuardianOf(req, studentId);
  const sessionId = text(d.sessionId, 'sessionId', { max: 100 });
  const session = await requireUpcoming(sessionId, studentId, { todayOnly: true });
  const minutes = LATE.includes(d.minutes) ? d.minutes : fail('invalid-argument', 'minutes is invalid.');
  await session.ref.update({ [`notices.${studentId}`]: { kind: 'late', minutes, name: fullName(student.data()) } });
  await audit(null, caller, 'late.reported', 'student', studentId, { sessionId, minutes });
  return { ok: true };
});

/** Places left in a session for a make-up. */
const placesLeft = (session, batch) =>
  Math.max(0, batch.capacity - session.studentIds.length);

/** PE07: open slots of the same course at the child's branch, next 3 weeks. */
exports.listMakeupSlots = onCall(opts, async (req) => {
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const { student } = await requireGuardianOf(req, studentId);
  const missedId = text(d.missedSessionId, 'missedSessionId', { max: 100 });
  const missed = await db.collection('sessions').doc(missedId).get();
  if (!missed.exists || !missed.data().studentIds.includes(studentId)) fail('not-found', 'Class not found.');
  const today = istDay(Date.now());
  const until = istDay(Date.now() + 21 * 86400000);
  const q = await db.collection('sessions')
    .where('branchId', '==', student.data().branchId)
    .where('date', '>=', today).where('date', '<=', until).get();
  const batches = new Map();
  const slots = [];
  for (const doc of q.docs) {
    const s = doc.data();
    if (s.courseId !== missed.data().courseId || s.studentIds.includes(studentId) || s.status !== 'scheduled') continue;
    if (!batches.has(s.batchId)) batches.set(s.batchId, (await db.collection('batches').doc(s.batchId).get()).data());
    const b = batches.get(s.batchId);
    const left = b ? placesLeft(s, b) : 0;
    if (left > 0) {
      slots.push({ sessionId: doc.id, date: s.date, startTime: s.startTime, durationMin: s.durationMin, name: s.name, placesLeft: left });
    }
  }
  slots.sort((a, b) => `${a.date}${a.startTime}`.localeCompare(`${b.date}${b.startTime}`));
  return { slots: slots.slice(0, 8) };
});

/** PE07/PE08: the parent asks for a slot; the branch confirms it. */
exports.requestMakeup = onCall(opts, async (req) => {
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const { caller, student } = await requireGuardianOf(req, studentId);
  const missedId = text(d.missedSessionId, 'missedSessionId', { max: 100 });
  const targetId = text(d.sessionId, 'sessionId', { max: 100 });
  const [missed, target] = await Promise.all([
    db.collection('sessions').doc(missedId).get(), db.collection('sessions').doc(targetId).get(),
  ]);
  if (!missed.exists || !missed.data().studentIds.includes(studentId)) fail('not-found', 'Class not found.');
  if (!target.exists) fail('not-found', 'Make-up class not found.');
  const t = target.data();
  if (t.branchId !== student.data().branchId || t.courseId !== missed.data().courseId) fail('invalid-argument', 'Choose a class of the same course at your branch.');
  if (t.date < istDay(Date.now()) || t.studentIds.includes(studentId)) fail('failed-precondition', 'Choose another time.');
  const ref = db.collection('makeupRequests').doc(`${missedId}_${studentId}`);
  const prior = await ref.get();
  if (prior.exists && ['requested', 'confirmed'].includes(prior.data().status)) {
    fail('already-exists', 'A make-up is already requested for this class.');
  }
  const record = {
    studentId, studentName: fullName(student.data()), branchId: t.branchId, courseId: t.courseId,
    missedSessionId: missedId, missedDate: missed.data().date,
    sessionId: targetId, date: t.date, startTime: t.startTime, className: t.name,
    status: 'requested', requestedBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
  };
  const w = db.batch();
  w.set(ref, record);
  w.set(student.ref.collection('makeups').doc(missedId), record);
  await w.commit();
  await audit(null, caller, 'makeup.requested', 'student', studentId, { sessionId: targetId });
  return { requestId: ref.id };
});

/** AE04/AE05: branch staff confirm or decline (with an optional note). */
exports.decideMakeup = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const requestId = text(d.requestId, 'requestId', { max: 170 });
  const action = oneOf(d.action, ['confirm', 'decline'], 'action');
  const note = d.note == null || d.note === '' ? null : text(d.note, 'note', { max: 300 });
  return db.runTransaction(async (tx) => {
    const ref = db.collection('makeupRequests').doc(requestId);
    const r = await tx.get(ref);
    if (!r.exists) fail('not-found', 'Request not found.');
    const m = r.data();
    requireBranch(caller, m.branchId);
    if (m.status !== 'requested') fail('failed-precondition', 'Already decided.');
    const copy = db.collection('students').doc(m.studentId).collection('makeups').doc(m.missedSessionId);
    if (action === 'confirm') {
      const sRef = db.collection('sessions').doc(m.sessionId);
      const s = await tx.get(sRef);
      const b = await tx.get(db.collection('batches').doc(s.data().batchId));
      if (placesLeft(s.data(), b.data()) < 1) fail('resource-exhausted', 'class-full');
      tx.update(sRef, {
        studentIds: FieldValue.arrayUnion(m.studentId),
        [`makeupNames.${m.studentId}`]: m.studentName,
      });
    }
    const status = action === 'confirm' ? 'confirmed' : 'declined';
    const update = { status, note, decidedBy: caller.uid, decidedAt: FieldValue.serverTimestamp() };
    tx.update(ref, update);
    tx.update(copy, update);
    audit(tx, caller, `makeup.${status}`, 'student', m.studentId, { sessionId: m.sessionId });
    return { status };
  });
});

// ------------------------------------------------------------------- fees
// D90 step 5, payments option D: the front desk records cash, card or
// UPI-at-desk payments and the app issues the receipt. No money moves
// through the app. Students never get a fee read path (AX08).

const PAY_METHODS = ['cash', 'card', 'upiAtDesk'];
// Stitch P06–P08: how a family says they paid outside the app.
const CLAIM_METHODS = ['upi', 'bankTransfer'];
const MONEY_FRESH_SECONDS = 10 * 60;
const BRANCH_CODES = {
  gachibowli: 'GAC', kondapur: 'KON', nallagandla: 'NAL', miyapur: 'MIY', madinaguda: 'MAD',
};

/** Admin or branch staff who signed in within the last 10 minutes. */
async function requireMoneyCaller(req) {
  const caller = await requireCaller(req, ['admin', 'staff']);
  if (Date.now() / 1000 - (req.auth.token.auth_time || 0) > MONEY_FRESH_SECONDS) {
    fail('failed-precondition', 'reauth-required');
  }
  return caller;
}

/** One fee for one student and one month (`invoices/{studentId}_{YYYY-MM}`). */
exports.createInvoice = onCall(opts, async (req) => {
  const caller = await requireMoneyCaller(req);
  const d = req.data || {};
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const period = text(d.period, 'period', { min: 7, max: 7, pattern: /^\d{4}-(0[1-9]|1[0-2])$/ });
  const amountPaise = int(d.amountPaise, 'amount', 100, 10000000);
  const dueDate = day(d.dueDate, 'dueDate');
  const label = d.label == null || d.label === '' ? 'Monthly fee' : text(d.label, 'label', { max: 60 });
  const s = await db.collection('students').doc(studentId).get();
  if (!s.exists) fail('not-found', 'Student not found.');
  requireBranch(caller, s.data().branchId);
  requireSyntheticStudent(s.data());
  const ref = db.collection('invoices').doc(`${studentId}_${period}`);
  try {
    await ref.create({
      studentId, studentName: fullName(s.data()), guardianIds: s.data().guardianIds || [],
      branchId: s.data().branchId, period, label, amountPaise, dueDate, status: 'due',
      createdBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    if (e.code === 6) fail('already-exists', 'This month’s fee is already added.');
    throw e;
  }
  await audit(null, caller, 'invoice.created', 'student', studentId, { period, amountPaise });
  return { invoiceId: ref.id };
});

/** AE07: the desk records a payment; the receipt is issued at once (AE08). */
exports.recordDeskPayment = onCall(opts, async (req) => {
  const caller = await requireMoneyCaller(req);
  const d = req.data || {};
  const invoiceId = text(d.invoiceId, 'invoiceId', { max: 80 });
  const method = oneOf(d.method, PAY_METHODS, 'method');
  const paidBy = d.paidBy == null || d.paidBy === '' ? null : text(d.paidBy, 'paidBy', { max: 80 });
  const upiRef = d.upiRef == null || d.upiRef === '' ? null : text(d.upiRef, 'upiRef', { max: 40 });
  return db.runTransaction(async (tx) => {
    const iRef = db.collection('invoices').doc(invoiceId);
    const inv = await tx.get(iRef);
    if (!inv.exists) fail('not-found', 'Fee not found.');
    const i = inv.data();
    requireBranch(caller, i.branchId);
    if (i.status === 'paid') fail('failed-precondition', 'already-paid');
    return issueReceipt(tx, caller, iRef, i, { invoiceId, method, upiRef, paidBy });
  });
});

/**
 * Numbers the receipt, records the payment and marks the fee paid. Runs in
 * [tx] after its reads (desk payments and accepted claims share it).
 */
async function issueReceipt(tx, caller, iRef, i, { invoiceId, method, upiRef, paidBy }) {
  const today = istDay(Date.now());
  const yymm = today.slice(2, 4) + today.slice(5, 7);
  const code = BRANCH_CODES[i.branchId] || 'SMV';
  const cRef = db.collection('counters').doc(`receipts-${code}-${yymm}`);
  const c = await tx.get(cRef);
  const seq = c.exists ? c.data().next : 1;
  const number = `SMV-${code}-${yymm}-${String(seq).padStart(4, '0')}`;
  const pRef = db.collection('payments').doc();
  tx.set(cRef, { next: seq + 1 });
  tx.set(pRef, {
    invoiceId, amountPaise: i.amountPaise, method, upiRef, paidBy, status: 'succeeded',
    branchId: i.branchId, receiptNumber: number, recordedBy: caller.uid,
    undoUntil: Date.now() + 24 * 3600 * 1000, confirmedAt: FieldValue.serverTimestamp(),
  });
  tx.set(db.collection('receipts').doc(number), {
    number, paymentId: pRef.id, invoiceId, studentId: i.studentId, studentName: i.studentName,
    guardianIds: i.guardianIds, branchId: i.branchId, label: i.label, period: i.period,
    amountPaise: i.amountPaise, method, paidBy: paidBy || 'Family', paidOn: today, status: 'issued',
    createdAt: FieldValue.serverTimestamp(),
  });
  tx.update(iRef, { status: 'paid', paymentId: pRef.id, receiptNumber: number, paidOn: today });
  audit(tx, caller, 'payment.recorded', 'invoice', invoiceId, { amountPaise: i.amountPaise, method, number });
  return { paymentId: pRef.id, receiptNumber: number };
}

/** P08: the family says they paid by UPI or bank transfer; admin checks it. */
exports.submitPaymentClaim = onCall(opts, async (req) => {
  await requireCaller(req, ['guardian']);
  const d = req.data || {};
  const invoiceId = text(d.invoiceId, 'invoiceId', { max: 80 });
  const method = oneOf(d.method, CLAIM_METHODS, 'method');
  const reference = text(d.reference, 'reference', { min: 6, max: 40, pattern: /^[A-Za-z0-9-]+$/ });
  const paidOn = day(d.paidOn, 'paidOn');
  if (paidOn > istDay(Date.now())) fail('invalid-argument', 'paidOn is in the future.');
  return db.runTransaction(async (tx) => {
    const iRef = db.collection('invoices').doc(invoiceId);
    const inv = await tx.get(iRef);
    // Same answer for "no such fee" and "not your fee".
    if (!inv.exists || !(inv.data().guardianIds || []).includes(req.auth.token.guardianId)) {
      fail('not-found', 'Fee not found.');
    }
    const status = inv.data().status;
    if (status === 'paid') fail('failed-precondition', 'already-paid');
    if (status === 'submitted') fail('failed-precondition', 'already-submitted');
    tx.update(iRef, {
      status: 'submitted',
      claim: { method, reference, paidOn, by: req.auth.uid, at: new Date().toISOString() },
      rejection: FieldValue.delete(),
    });
    audit(tx, { uid: req.auth.uid, role: 'guardian' }, 'payment.claimed', 'invoice', invoiceId, { method });
    return { status: 'submitted' };
  });
});

/** P10 / P12: only admins verify a family's payment claim (owner decision). */
exports.decidePaymentClaim = onCall(opts, async (req) => {
  const caller = await requireMoneyCaller(req);
  if (caller.role !== 'admin') fail('permission-denied', 'Only admins verify payments.');
  const d = req.data || {};
  const invoiceId = text(d.invoiceId, 'invoiceId', { max: 80 });
  const accept = d.accept === true;
  const reason = accept ? null : text(d.reason, 'reason', { min: 3, max: 280 });
  return db.runTransaction(async (tx) => {
    const iRef = db.collection('invoices').doc(invoiceId);
    const inv = await tx.get(iRef);
    if (!inv.exists) fail('not-found', 'Fee not found.');
    const i = inv.data();
    if (i.status !== 'submitted' || !i.claim) fail('failed-precondition', 'no-claim');
    if (!accept) {
      tx.update(iRef, { status: 'rejected', rejection: { reason, by: caller.uid, at: new Date().toISOString() } });
      audit(tx, caller, 'payment.rejected', 'invoice', invoiceId, {});
      return { status: 'rejected' };
    }
    const r = await issueReceipt(tx, caller, iRef, i, {
      invoiceId, method: i.claim.method, upiRef: i.claim.reference, paidBy: null,
    });
    return { status: 'paid', ...r };
  });
});

/** AE07: undo a desk payment within 24 hours; the receipt is voided, not deleted. */
exports.undoPayment = onCall(opts, async (req) => {
  const caller = await requireMoneyCaller(req);
  const paymentId = text((req.data || {}).paymentId, 'paymentId', { max: 64 });
  return db.runTransaction(async (tx) => {
    const pRef = db.collection('payments').doc(paymentId);
    const p = await tx.get(pRef);
    if (!p.exists) fail('not-found', 'Payment not found.');
    requireBranch(caller, p.data().branchId);
    if (p.data().status !== 'succeeded') fail('failed-precondition', 'Already undone.');
    if (Date.now() > p.data().undoUntil) fail('failed-precondition', 'undo-expired');
    tx.update(pRef, { status: 'reversed', reversedBy: caller.uid });
    tx.update(db.collection('receipts').doc(p.data().receiptNumber), { status: 'void' });
    tx.update(db.collection('invoices').doc(p.data().invoiceId), {
      status: 'due', paymentId: FieldValue.delete(), receiptNumber: FieldValue.delete(), paidOn: FieldValue.delete(),
    });
    audit(tx, caller, 'payment.undone', 'invoice', p.data().invoiceId, { number: p.data().receiptNumber });
    return { ok: true };
  });
});

// --------------------------------------------- questions, messages, notices
// D90 step 6. One `threads` collection:
//   kind 'question' — a student asks their teacher (SE16/TE16); the parent reads.
//   kind 'teacher'  — a parent and their child's teacher (PH01/TE13).
//   kind 'branch'   — a parent and the branch desk (PH02).
// Text only: no calls, no phone numbers (TE16 house rules). A question sent
// 21:00–07:00 IST carries deliverAt = 07:00 IST; the teacher's app shows it
// from then (quiet hours for the teacher, not secrecy).

/** 07:00 IST next morning when [now] is 21:00–07:00 IST, else [now]. */
function deliverAtFor(now) {
  const ist = new Date(now + IST_MS);
  const h = ist.getUTCHours();
  if (h >= 7 && h < 21) return now;
  const morning = Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate() + (h >= 21 ? 1 : 0), 7) - IST_MS;
  return morning;
}
exports._deliverAtFor = deliverAtFor; // ponytail: exported for the unit check only.

const messageText = (v) => text(v, 'text', { max: 1000 });

async function addMessage(threadRef, thread, from, body, deliverAt) {
  const now = Date.now();
  const w = db.batch();
  w.set(threadRef, { ...thread, lastAt: now, lastFrom: from, deliverAt }, { merge: true });
  w.set(threadRef.collection('messages').doc(), { from, text: body, sentAt: now, deliverAt });
  await w.commit();
}

/** SE16: a student asks their teacher. Replies go through sendMessage. */
exports.askQuestion = onCall(opts, async (req) => {
  await requireCaller(req, ['student']);
  const studentId = req.auth.token.studentId;
  const d = req.data || {};
  const teacherUid = text(d.teacherUid, 'teacherUid', { max: 128 });
  const body = messageText(d.text);
  const s = await db.collection('students').doc(studentId || '_').get();
  if (!s.exists || !(s.data().teacherUids || []).includes(teacherUid)) fail('permission-denied', 'Not your teacher.');
  requireSyntheticStudent(s.data());
  const ref = db.collection('threads').doc(`q_${studentId}_${teacherUid}`);
  await addMessage(ref, {
    kind: 'question', studentId, studentName: fullName(s.data()), studentFirstName: s.data().firstName || '', guardianIds: s.data().guardianIds || [],
    staffUid: teacherUid, branchId: s.data().branchId, waiting: true,
  }, 'student', body, deliverAtFor(Date.now()));
  return { threadId: ref.id };
});

/**
 * PH01/PH02/TE14: a message in a thread. A parent starts one with
 * { to: 'teacher' | 'branch', studentId }; everyone else replies by threadId.
 */
exports.sendMessage = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['guardian', 'teacher', 'staff', 'admin', 'student']);
  const d = req.data || {};
  const body = messageText(d.text);
  let ref; let thread = {};
  if (d.threadId == null) {
    if (caller.role !== 'guardian') fail('invalid-argument', 'threadId is required.');
    const to = oneOf(d.to, ['teacher', 'branch'], 'to');
    const { student } = await requireGuardianOf(req, text(d.studentId, 'studentId', { max: 64 }));
    const s = student.data();
    const gid = req.auth.token.guardianId;
    if (to === 'teacher') {
      const teacherUid = (s.teacherUids || [])[0];
      if (!teacherUid) fail('failed-precondition', 'no-teacher-yet');
      ref = db.collection('threads').doc(`t_${gid}_${teacherUid}`);
      thread = { kind: 'teacher', staffUid: teacherUid };
    } else {
      ref = db.collection('threads').doc(`b_${gid}_${s.branchId}`);
      thread = { kind: 'branch' };
    }
    Object.assign(thread, {
      guardianIds: [gid], studentId: student.id, studentName: fullName(s), studentFirstName: s.firstName || '',
      branchId: s.branchId,
    });
  } else {
    ref = db.collection('threads').doc(text(d.threadId, 'threadId', { max: 200 }));
    const t = await ref.get();
    if (!t.exists) fail('not-found', 'Conversation not found.');
    const x = t.data();
    const ok = {
      guardian: x.kind !== 'question' && x.guardianIds.includes(req.auth.token.guardianId),
      student: x.kind === 'question' && x.studentId === req.auth.token.studentId,
      teacher: x.kind !== 'branch' && x.staffUid === caller.uid,
      staff: x.kind === 'branch' && caller.branches.includes(x.branchId),
      admin: x.kind === 'branch',
    }[caller.role];
    if (!ok) fail('permission-denied', 'Not your conversation.');
  }
  const fromStaff = ['teacher', 'staff', 'admin'].includes(caller.role);
  thread.waiting = !fromStaff;
  const deliverAt = caller.role === 'student' ? deliverAtFor(Date.now()) : Date.now();
  await addMessage(ref, thread, caller.role === 'admin' ? 'staff' : caller.role, body, deliverAt);
  return { threadId: ref.id };
});

/** TE15/AE13: a teacher to one class's families, or staff to a branch's families. */
exports.sendAnnouncement = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['teacher', 'staff', 'admin']);
  const d = req.data || {};
  const title = text(d.title, 'title', { min: 3, max: 80 });
  const body = text(d.body, 'body', { min: 3, max: 1000 });
  let studentIds; let branchId; let batchId = null; let from;
  if (caller.role === 'teacher') {
    batchId = text(d.batchId, 'batchId', { max: 64 });
    const b = await db.collection('batches').doc(batchId).get();
    if (!b.exists || b.data().teacherUid !== caller.uid) fail('permission-denied', 'Not your class.');
    studentIds = b.data().studentIds || [];
    branchId = b.data().branchId;
    from = `Your teacher · ${b.data().name}`;
  } else {
    branchId = oneOf(d.branchId, BRANCHES, 'branch');
    requireBranch(caller, branchId);
    const q = await db.collection('students').where('branchId', '==', branchId).get();
    studentIds = q.docs.map((x) => x.id);
    from = `${branchId[0].toUpperCase()}${branchId.slice(1)} Branch`;
  }
  const docs = studentIds.length ? await db.getAll(...studentIds.map((id) => db.collection('students').doc(id))) : [];
  const guardianIds = [...new Set(docs.filter((x) => x.exists && (LIVE_PERSONAL_DATA || x.data().synthetic === true))
    .flatMap((x) => x.data().guardianIds || []))];
  if (guardianIds.length === 0) fail('failed-precondition', 'no-families');
  const ref = await db.collection('announcements').add({
    title, body, from, branchId, batchId, guardianIds, readCount: 0, sentBy: caller.uid,
    createdAt: FieldValue.serverTimestamp(), sentAt: Date.now(),
  });
  await audit(null, caller, 'announcement.sent', 'announcement', ref.id, { families: guardianIds.length });
  return { announcementId: ref.id, families: guardianIds.length };
});

/** TE13 "read by 5 of 6 families": once per family. */
exports.markAnnouncementRead = onCall(opts, async (req) => {
  await requireCaller(req, ['guardian']);
  const gid = req.auth.token.guardianId;
  const id = text((req.data || {}).announcementId, 'announcementId', { max: 64 });
  return db.runTransaction(async (tx) => {
    const ref = db.collection('announcements').doc(id);
    const a = await tx.get(ref);
    if (!a.exists || !a.data().guardianIds.includes(gid)) fail('not-found', 'Announcement not found.');
    const read = ref.collection('reads').doc(gid);
    if ((await tx.get(read)).exists) return { ok: true };
    tx.set(read, { readAt: FieldValue.serverTimestamp() });
    tx.update(ref, { readCount: FieldValue.increment(1) });
    return { ok: true };
  });
});

// ----------------------------------------- events, waitlist, leave and cover
// D90 step 7. Photo consent for events waits for approved consent wording
// (consent capture stays off), so invitations ask only who is coming.

const EVENT_TYPES = ['recital', 'openPractice', 'workshop', 'holidayNotice'];
const branchLabel = (b) => `${b[0].toUpperCase()}${b.slice(1)}`;

/** Synthetic (or, once allowed, all) students at [branchIds]. */
async function branchStudents(branchIds) {
  const q = await db.collection('students').where('branchId', 'in', branchIds).get();
  return q.docs.filter((x) => LIVE_PERSONAL_DATA || x.data().synthetic === true);
}

/** AX01/AX03: create an event and invite the families of its branches. */
exports.createEvent = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const branchIds = Array.isArray(d.branchIds) ? [...new Set(d.branchIds)] : [];
  if (branchIds.length === 0) fail('invalid-argument', 'Choose at least one branch.');
  branchIds.forEach((b) => { oneOf(b, BRANCHES, 'branch'); requireBranch(caller, b); });
  const date = day(d.date, 'date');
  if (date < istDay(Date.now())) fail('invalid-argument', 'date is in the past.');
  const students = await branchStudents(branchIds);
  const record = {
    name: text(d.name, 'name', { min: 3, max: 80 }),
    type: oneOf(d.type, EVENT_TYPES, 'type'),
    date, time: text(d.time, 'time', { min: 5, max: 5, pattern: /^([01]\d|2[0-3]):[0-5]\d$/ }),
    venue: d.venue == null || d.venue === '' ? null : text(d.venue, 'venue', { max: 120 }),
    branchIds, childrenPerform: d.childrenPerform === true,
    studentIds: students.map((x) => x.id),
    guardianIds: [...new Set(students.flatMap((x) => x.data().guardianIds || []))],
    status: 'invitesSent', createdBy: caller.uid, createdAt: FieldValue.serverTimestamp(),
  };
  const ref = await db.collection('events').add(record);
  await audit(null, caller, 'event.created', 'event', ref.id, { families: record.guardianIds.length });
  return { eventId: ref.id, families: record.guardianIds.length };
});

/** PX01: a parent answers for their children; no photo question yet. */
exports.rsvpEvent = onCall(opts, async (req) => {
  await requireCaller(req, ['guardian']);
  const gid = req.auth.token.guardianId;
  const d = req.data || {};
  const ref = db.collection('events').doc(text(d.eventId, 'eventId', { max: 64 }));
  const e = await ref.get();
  if (!e.exists || !e.data().guardianIds.includes(gid)) fail('not-found', 'Event not found.');
  const studentIds = Array.isArray(d.studentIds) ? [...new Set(d.studentIds)] : [];
  const kids = studentIds.length ? await db.getAll(...studentIds.map((id) => db.collection('students').doc(id))) : [];
  if (kids.some((k) => !k.exists || !(k.data().guardianIds || []).includes(gid))) fail('permission-denied', 'Not your child.');
  await ref.collection('rsvps').doc(gid).set({
    studentIds, coming: studentIds.length > 0, guestCount: int(d.guestCount ?? 0, 'guestCount', 0, 4),
    answeredAt: FieldValue.serverTimestamp(),
  });
  return { ok: true };
});

/** TX04: a teacher proposes one of their students. Nobody is told "not chosen". */
exports.proposePerformer = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['teacher']);
  const d = req.data || {};
  const eRef = db.collection('events').doc(text(d.eventId, 'eventId', { max: 64 }));
  const studentId = text(d.studentId, 'studentId', { max: 64 });
  const [e, s] = await Promise.all([eRef.get(), db.collection('students').doc(studentId).get()]);
  if (!e.exists || !e.data().childrenPerform) fail('not-found', 'Event not found.');
  if (!s.exists || !(s.data().teacherUids || []).includes(caller.uid) || !e.data().studentIds.includes(studentId)) {
    fail('permission-denied', 'Not your student.');
  }
  await eRef.collection('performers').doc(studentId).set({
    studentId, studentName: fullName(s.data()), proposedBy: caller.uid,
    piece: text(d.piece, 'piece', { min: 2, max: 80 }), mode: oneOf(d.mode, ['solo', 'group'], 'mode'),
    status: 'proposed', branchId: s.data().branchId, eventName: e.data().name, date: e.data().date,
  });
  return { ok: true };
});

/** AX02: the desk confirms a proposed performer; the child and family then see it (SX01). */
exports.confirmPerformer = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const ref = db.collection('events').doc(text(d.eventId, 'eventId', { max: 64 }))
    .collection('performers').doc(text(d.studentId, 'studentId', { max: 64 }));
  const p = await ref.get();
  if (!p.exists) fail('not-found', 'Performer not found.');
  requireBranch(caller, p.data().branchId);
  await ref.update({ status: 'confirmed', confirmedBy: caller.uid });
  return { ok: true };
});

// Waitlist (AX04/AX05, PX02/PX03). Position is counted, not stored. An offer
// is held for WAITLIST_HOLD_HOURS; answering after that marks it expired.
// ponytail: offering the next family after expiry is done by the desk until a
// scheduled job exists.

/** Open owner decision (docs/academy-decisions.md §6). The app's
 *  `waitlistHoldHours` must match; a Flutter test checks it. */
const WAITLIST_HOLD_HOURS = 48;
const OFFER_MS = WAITLIST_HOLD_HOURS * 3600 * 1000;

exports.addToWaitlist = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const b = await db.collection('batches').doc(text(d.batchId, 'batchId', { max: 64 })).get();
  if (!b.exists) fail('not-found', 'Class not found.');
  requireBranch(caller, b.data().branchId);
  let guardianIds = [];
  let studentId = null;
  if (d.studentId) {
    const s = await db.collection('students').doc(text(d.studentId, 'studentId', { max: 64 })).get();
    if (!s.exists) fail('not-found', 'Student not found.');
    requireSyntheticStudent(s.data());
    studentId = s.id;
    guardianIds = s.data().guardianIds || [];
  }
  const ref = await db.collection('waitlist').add({
    batchId: b.id, className: b.data().name, branchId: b.data().branchId, courseId: b.data().courseId,
    childFirstName: text(d.childFirstName, 'childFirstName', { max: 40 }), studentId, guardianIds,
    status: 'waiting', joinedAt: Date.now(), addedBy: caller.uid,
  });
  return { waitlistId: ref.id };
});

/** AX05: offer the place; the family has WAITLIST_HOLD_HOURS to answer. */
exports.offerPlace = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const ref = db.collection('waitlist').doc(text(d.waitlistId, 'waitlistId', { max: 64 }));
  const w = await ref.get();
  if (!w.exists) fail('not-found', 'Entry not found.');
  requireBranch(caller, w.data().branchId);
  if (!['waiting', 'expired', 'declined'].includes(w.data().status)) fail('failed-precondition', 'Already offered.');
  await ref.update({
    status: 'offered', startDate: day(d.startDate, 'startDate'), expiresAt: Date.now() + OFFER_MS, offeredBy: caller.uid,
  });
  return { ok: true };
});

/** PX03: the family accepts or declines within the hold; the desk then enrols. */
exports.answerOffer = onCall(opts, async (req) => {
  await requireCaller(req, ['guardian']);
  const d = req.data || {};
  const ref = db.collection('waitlist').doc(text(d.waitlistId, 'waitlistId', { max: 64 }));
  const w = await ref.get();
  if (!w.exists || !w.data().guardianIds.includes(req.auth.token.guardianId)) fail('not-found', 'Entry not found.');
  if (w.data().status !== 'offered') fail('failed-precondition', 'No open offer.');
  if (Date.now() > w.data().expiresAt) {
    await ref.update({ status: 'expired' });
    fail('failed-precondition', 'offer-expired');
  }
  const accept = d.accept === true;
  await ref.update({ status: accept ? 'accepted' : 'declined', answeredAt: Date.now() });
  return { status: accept ? 'accepted' : 'declined' };
});

/** PX02: a family's own entries with their position in each queue. */
exports.myWaitlist = onCall(opts, async (req) => {
  await requireCaller(req, ['guardian']);
  const gid = req.auth.token.guardianId;
  const mine = await db.collection('waitlist').where('guardianIds', 'array-contains', gid).get();
  const out = [];
  for (const m of mine.docs) {
    const w = m.data();
    let position = null;
    if (w.status === 'waiting') {
      const ahead = await db.collection('waitlist').where('batchId', '==', w.batchId)
        .where('status', '==', 'waiting').where('joinedAt', '<', w.joinedAt).count().get();
      position = ahead.data().count + 1;
    }
    out.push({
      waitlistId: m.id, childFirstName: w.childFirstName, className: w.className, status: w.status,
      position, startDate: w.startDate || null, expiresAt: w.expiresAt || null,
    });
  }
  return { entries: out };
});

// Leave and cover (TX01/TX02, AX06/AX07). The reason is admin-only, kept in
// a private subdocument. Families hear only when cover is confirmed.

const LEAVE_REASONS = ['unwell', 'appointment', 'other'];

exports.requestLeave = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['teacher']);
  const d = req.data || {};
  const date = day(d.date, 'date');
  if (date < istDay(Date.now())) fail('invalid-argument', 'date is in the past.');
  const sessions = await db.collection('sessions').where('teacherUid', '==', caller.uid).where('date', '==', date).get();
  if (sessions.empty) fail('failed-precondition', 'no-classes');
  const ref = db.collection('leaveRequests').doc();
  const w = db.batch();
  w.set(ref, {
    staffUid: caller.uid, branchId: sessions.docs[0].data().branchId, date,
    notesForCover: d.notesForCover ? text(d.notesForCover, 'notesForCover', { max: 500 }) : null,
    sessionIds: sessions.docs.map((x) => x.id), classNames: sessions.docs.map((x) => `${x.data().name}, ${x.data().startTime}`),
    status: 'requested', createdAt: FieldValue.serverTimestamp(),
  });
  w.set(ref.collection('private').doc('reason'), { reason: oneOf(d.reason, LEAVE_REASONS, 'reason') });
  await w.commit();
  return { leaveId: ref.id, classes: sessions.size };
});

/** Teachers at a branch, for choosing cover. */
exports.listBranchTeachers = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const branchId = oneOf((req.data || {}).branchId, BRANCHES, 'branch');
  requireBranch(caller, branchId);
  const q = await db.collection('users').where('role', '==', 'teacher').where('branches', 'array-contains', branchId).get();
  return { teachers: q.docs.map((x) => ({ uid: x.id, label: x.data().displayName || x.data().email || 'Teacher' })) };
});

/** AX06/AX07: confirm cover by another teacher, or decline the request. */
exports.decideLeave = onCall(opts, async (req) => {
  const caller = await requireCaller(req, ['admin', 'staff']);
  const d = req.data || {};
  const ref = db.collection('leaveRequests').doc(text(d.leaveId, 'leaveId', { max: 64 }));
  const l = await ref.get();
  if (!l.exists) fail('not-found', 'Request not found.');
  const leave = l.data();
  requireBranch(caller, leave.branchId);
  if (leave.status !== 'requested') fail('failed-precondition', 'Already decided.');
  if (d.cover !== true) {
    await ref.update({ status: 'declined', decidedBy: caller.uid });
    return { status: 'declined' };
  }
  const coverUid = await requireTeacherFor(leave.branchId, text(d.coverUid, 'coverUid', { max: 128 }));
  if (coverUid === leave.staffUid) fail('invalid-argument', 'Choose another teacher.');
  const sessions = await db.getAll(...leave.sessionIds.map((id) => db.collection('sessions').doc(id)));
  const w = db.batch();
  const guardianIds = new Set();
  const studentIds = new Set();
  for (const s of sessions) {
    if (!s.exists) continue;
    w.update(s.ref, { teacherUid: coverUid, status: 'covered', coveredFor: leave.staffUid });
    s.data().studentIds.forEach((x) => studentIds.add(x));
  }
  const kids = studentIds.size ? await db.getAll(...[...studentIds].map((id) => db.collection('students').doc(id))) : [];
  kids.filter((k) => k.exists && (LIVE_PERSONAL_DATA || k.data().synthetic === true))
    .forEach((k) => (k.data().guardianIds || []).forEach((g) => guardianIds.add(g)));
  w.update(ref, { status: 'covered', coverUid, decidedBy: caller.uid });
  if (guardianIds.size) {
    // AX07's fixed family message, as an announcement.
    w.set(db.collection('announcements').doc(), {
      title: `Class on ${leave.date}`,
      body: 'Your child’s usual teacher is away. Another teacher from the academy will take this class at the usual time.',
      from: `${branchLabel(leave.branchId)} Branch`, branchId: leave.branchId, batchId: null,
      guardianIds: [...guardianIds], readCount: 0, sentBy: caller.uid, sentAt: Date.now(),
      createdAt: FieldValue.serverTimestamp(),
    });
  }
  await w.commit();
  await audit(null, caller, 'leave.covered', 'leave', ref.id, { sessions: sessions.length });
  return { status: 'covered', families: guardianIds.size };
});
