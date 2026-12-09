# Data model proposal — SaMaVeDa Music Academy

Status: **proposal only. Nothing here is built.** Every item needs the owner's
approval before work starts. Decisions marked **OPEN** are not made.

Source: the canonical Figma page (D82), sections 03 Parent, 04 Student,
05 Teacher, 06 Admin, 11 Parent Phase 2, 12 Student Phase 2, 13 Teacher
Phase 2, 14 Admin Phase 2 and 15 Phase 3. Frame ids (P03, PE05, TE09, AX05 and
so on) are cited so each field can be traced to the screen that needs it. Where
Figma does not say something, this document says so instead of guessing.

What exists today (kept as is, see §9 Migration): `users`, `students`,
`guardians`, `guardianLinks`, `admissions`, `demoRequests`, `consents`,
`invitations`, `auditLogs`, `disabledAccounts`. Roles come from server-set
custom claims (`role`, `branches`, `guardianId`, `studentId`). All client writes
are denied; every change goes through a Cloud Function that writes an audit
record. **This proposal keeps that rule.** The only possible exception is
listed in §3.3.

---

## 1. Principles taken from the designs

1. **Words, not marks.** Growth observations are free text tagged with one of
   six areas: Shruti, Laya, Technique, Expression, Confidence, Overall growth
   (TE12: "no marks or scores"; T09: "No scale yet").
2. **Parents see what their child sees.** Student questions, recordings and
   feedback are readable by the linked parent (SE16, TE16, SE06, TE08).
3. **Teachers are shown by role and staff ID to families** ("Vocal teacher 1
   (VT-01)"). Real names live in the staff record, which only admins can open
   (AE10).
4. **First names only** in demo bookings and the waitlist (AE02, AX04).
5. **The app never assumes yes** to a consent (AE12). No answer means no.
6. **Families hear about a change only once it is decided** — "never 'class
   cancelled' first" (AX06, TX01).
7. **Every money or consent change is server-written and logged**, with a
   24-hour undo and a correction entry after that (AE15, A12).
8. **No student gets fee information or reminders** (AX08: "Never sent: … or
   reminders to the student"). This matches the current Student build (D87).

---

## 2. Collections, fields and relationships

Notation: `→ x` is a reference to a document id in collection `x`. Every
document also has `createdAt`, `createdBy`, `updatedAt` (server timestamps) and,
while the academy is on synthetic data, `synthetic: true`. These are not
repeated below.

### 2.1 Accounts and roles

| Collection | Key fields | Figma |
|---|---|---|
| `users/{uid}` (exists) | `role` (admin · staff · teacher · guardian · student), `branchIds[]`, `staffId?` → staff, `guardianId?`, `studentId?`, `disabled` | A08, A11 |
| `staff/{staffId}` **new** | `fullName` (admins only), `displayRole` ("Vocal teacher 1"), `staffCode` ("VT-01"), `kind` (teacher · branchStaff · admin), `courseIds[]`, `branchIds[]`, `levels[]` (which levels they teach, AX07 "teaches Intermediate only"), `workEmail`, `phone`, `uid?`, `status` (invited · active · disabled) | A08, A09, AE10, AX07 |
| `staffPublic/{staffId}` **new** | `displayRole`, `staffCode`, `courseIds[]`, `branchIds[]` only. A copy written by functions so families and students can resolve "your Vocal teacher" without reading `staff`. | AE10 principle |

**OPEN — how teachers sign in.** AA01 says teachers "sign in with their own
phone number"; A09 invites staff by work email. The current build uses email
and password for staff. One must be chosen (academy decision 3).

### 2.2 People: students and guardians

| Collection | Key fields | Figma |
|---|---|---|
| `students/{id}` (exists) | add: `dateOfBirth` or `ageBand` (needed for the under-18 rules, SE09), `branchId`, `courseIds[]`, `photoConsentDefault` (none), `status` (active · paused · left), `startDate`, `guardianIds[]`, `authUid?` | P01, A04–A06, AE11 |
| `guardians/{id}` (exists) | `name`, `phone`, `branchIds[]`, `notificationPrefs` (see 2.12) | P07, PN01 |
| `guardianLinks/{studentId_guardianId}` (exists) | add `relationship` (Mother · Father · Other, A07 / P09) if not already stored | A07, P09 |

A guardian links to many students (P01 Testchild One + Testchild Two); a student links to
one or more guardians (A04 "2 guardians"). No change to that shape.

### 2.3 Academy structure

| Collection | Key fields | Figma |
|---|---|---|
| `branches/{id}` **new** | `name` (one of the five), `address`, `phone`, `mapsUrl`, `frontDeskHours` | PA01 "Save your branch contact", PE02 Maps link |
| `courses/{id}` **new** | `name` (Vocal · Violin · Keyboard), `levels[]` (Beginners, Juniors, Intermediate, Advanced as seen in AE10/AX04) | AA01, AE10 |
| `batches/{id}` **new** — a recurring class | `name` ("Vocal Beginners B"), `branchId`, `courseId`, `level`, `days[]`, `startTime`, `durationMin` (45), `capacity`, `enrolledCount`, `teacherStaffId?` ("No teacher yet" allowed), `room?`, `status` | AE10, AE11, TE02 |
| `enrolments/{id}` **new** | `studentId`, `batchId`, `branchId`, `courseId`, `startDate`, `endDate?`, `status` (active · ended), `feePlanId?` | PA03 "starts Sat 12 Dec", A05 |
| `sessions/{batchId_date}` **new** — one class meeting | `batchId`, `date`, `start`, `end`, `teacherStaffId` (after cover), `status` (scheduled · covered · moved · cancelled · done), `runSheet[]` ({title, minutes}), `classNotes` (teacher and branch only), `coverId?`, `movedTo?` | TE03, T03, AX07, PX04 |

`sessions` are generated ahead by a scheduled job (§4) from `batches`, so
attendance, absence and cover all hang off a concrete date.

### 2.4 Attendance, absence, lateness and make-ups

| Collection | Key fields | Figma |
|---|---|---|
| `sessions/{id}/attendance/{studentId}` **new** | `status` (present · late · absent), `informed` (bool: parent told us), `lateMinutes?`, `markedBy`, `markedAt`. Default present (T04, TE04). | TE04, PE06 |
| `absenceReports/{id}` **new** | `studentId`, `sessionId`, `guardianId`, `reason?` (Unwell · Travelling · Exams · Something else), `wantsMakeup`, `status` (sent · undone), `undoUntil` (+10 s) | PE03, PE05 |
| `lateNotices/{id}` **new** | `studentId`, `sessionId`, `guardianId`, `minutes` (5 · 10 · 15 · 15+) | PE04, TE03 |
| `makeupRequests/{id}` **new** | `studentId`, `missedSessionId`, `requestedSessionId`, `status` (requested · confirmed · otherTimeOffered · declined · attended), `offeredSessionIds[]`, `noteToParent?`, `decidedBy` | PE07, PE08, AE04, AE05 |

A confirmed make-up adds the student to the target session's attendance list
with `makeup: true` (TX03 "make-up student").

### 2.5 Practice

| Collection | Key fields | Figma |
|---|---|---|
| `practiceAssignments/{id}` **new** | `batchId`, `studentIds[]` (empty = whole class), `title`, `instructions`, `steps[]`, `due`, `askRecording` (bool), `referenceAudioPath?`, `setByStaffId` | TE11, SE05, PE02 "Practice set by the teacher" |
| `students/{id}/practiceLogs/{id}` **new** | `start`, `minutes`, `assignmentId?`, `whatPractised`, `howItWent` (easy · okay · hard), `note?` (student only), `source` (timer · manual) | SE03, PH03 |
| `students/{id}/practiceProgress/{assignmentId}` **new** | `stepsDone[]` with dates | SE05 "Done Mon" |
| `encouragements/{id}` **new** | `studentId`, `fromGuardianId`, `text` | PH03 "Send Testchild One some encouragement" |

Today the timer saves on the phone only (D87). Moving logs to the server is a
change in who can see them (teacher + parent, PH03 / TE06), so it needs
consent wording first (§6). **OPEN:** is the student's own "note for yourself"
private from the parent? SE03 says "for yourself"; PH03 shows the parent the
minutes but not the notes. Proposal: notes stay student-only.

### 2.6 Recordings and feedback

| Collection | Key fields | Figma |
|---|---|---|
| `recordings/{id}` **new** | `studentId`, `assignmentId?`, `storagePath`, `durationSec`, `noteToTeacher?`, `status` (waitingForParent · sent · reviewed · deleted), `sentAt`, `teacherStaffId` | SE06, SE07, SE09, TE08 |
| `feedback/{id}` **new** | `recordingId`, `studentId`, `staffId`, `text`, `areas[]` (the six), `nextPracticeAssignmentId?`, `undoUntil` | TE09, TE10, SE10 |

See §5 for storage, permission and retention.

### 2.7 Lessons

| Collection | Key fields | Figma |
|---|---|---|
| `lessons/{id}` **new** | `courseId`, `level`, `order` ("Lesson 4"), `title`, `whatItIs`, `howToPractise`, `notation` (text), `referenceAudioPath?` | SE12, SE05 |

Academy-supplied content (SE12 note: "the academy supplies the real notes").
Published lessons only; no drafts in client builds (content approval rule).

### 2.8 Growth observations

| Collection | Key fields | Figma |
|---|---|---|
| `students/{id}/observations/{id}` **new** | `area` (shruti · laya · technique · expression · confidence · overall), `text`, `staffId`, `source` (direct · feedback), `feedbackId?`, `date` | TE07, TE12, SE14, P04 |

Free text only. No score field exists, so none can leak into a UI later.

### 2.9 Questions (student → teacher, parent can read)

| Collection | Key fields | Figma |
|---|---|---|
| `questionThreads/{studentId_staffId}` **new** | `studentId`, `staffId`, `courseId`, `guardianIds[]` (copied for rules), `status` (waiting · answered), `lastMessageAt` | TE16, SE16 |
| `questionThreads/{id}/messages/{id}` **new** | `from` (student · teacher), `text`, `recordingId?`, `sentAt`, `deliverAt`, `delivered` (bool) | SE16, SE17, TE17 |

Delivery rule (TE16): "Messages after 9 pm wait until morning". The function
that saves a message sets `deliverAt` = next morning when sent after 21:00
IST, and the scheduled job in §4 flips `delivered` and sends the notification.
Teachers only see delivered messages; the sender sees their own at once
("sent", SE17). **OPEN:** the morning time. PN01 uses 7 am for quiet hours;
proposal: 7:00 IST.

Text and practice recordings only. No calls, no phone numbers (TE16 house
rules). The parent is a reader, not a writer, in this thread.

### 2.10 Messages and announcements

| Collection | Key fields | Figma |
|---|---|---|
| `conversations/{id}` **new** — parent ↔ teacher, parent ↔ branch | `kind` (teacher · branch), `guardianId`, `studentId?`, `staffId?` or `branchId`, `lastMessageAt`, `unread` map | PH01, TE13 |
| `conversations/{id}/messages/{id}` **new** | `fromUid`, `fromRole`, `text`, `sentAt`, `seenAt?` | PH02, TE14 |
| `announcements/{id}` **new** | `title`, `body`, `audience` ({branchIds[] or batchId, roles[]: parents · teachers}), `sendPush` (bool), `sentBy` | TE15, AE13 |
| `announcements/{id}/reads/{guardianId}` **new** | `readAt` | TE13 "read by 5 of 6 families" |

TE13 and PH02 say fees and timings go to the branch, not the teacher; that is
a UI rule, not a data rule.

### 2.11 Fees, invoices, payments and receipts

| Collection | Key fields | Figma |
|---|---|---|
| `feePlans/{id}` **new** | `courseId`, `branchId?`, `amountPaise`, `period` (monthly), `dueDay` | PF01, PX03 "first month due on joining" |
| `invoices/{id}` **new** — one fee for one period | `studentId`, `guardianIds[]`, `enrolmentId`, `branchId`, `period` ("2026-12"), `amountPaise`, `dueDate`, `status` (due · paid · toCheck · overdue · void) | PF01, AE06, PE01 |
| `payments/{id}` **new** | `invoiceId`, `amountPaise`, `method` (upiApp · upiId · cash · card · upiAtDesk), `upiRef?`, `status` (pending · succeeded · failed · toCheck · reversed), `recordedByStaffId?`, `paidByNote?` ("Paid by grandparent"), `attemptedAt`, `confirmedAt?`, `undoUntil` (+24 h) | PF02–PF05, AE07, AE09, AE15 |
| `receipts/{id}` **new** | `number` (pattern from AE15: `SMV-<branch>-<yymm>-<seq>`), `paymentId`, `invoiceId`, `studentName`, `course`, `period`, `amountPaise`, `paidBy`, `paidOn`, `branchId`, `pdfPath` | PF06, AE08 |
| `counters/receipts-{branch}-{yymm}` **new** | `next` (transaction-only, functions) | AE15 |

Money is stored in paise (integers). Receipt numbers are allocated in a
transaction so they never repeat. **Students never get a read path to any of
these** (principle 8).

### 2.12 Consents

| Collection | Key fields | Figma |
|---|---|---|
| `consentForms/{id}` **new** | `kind` (recordingSharing · eventPhotos · dataProcessing · …), `version`, `effectiveDate`, `text` (approved wording only), `status` (draft · approved) | P09 "approved text, version, effective date" |
| `consentRequests/{id}` **new** | `formId`, `scope` (academy-wide, or `eventId`), `studentIds[]`, `closesAt?` | AE12 "closes 18 Dec" |
| `consents/{id}` (exists, extend) | `studentId`, `guardianId`, `formId`, `formVersion`, `eventId?`, `answer` (yes · no), `method` (app · paper), `paperPhotoPath?`, `dateSigned?`, `recordedByStaffId?`, `withdrawnAt?` | P04, PX01, AE12, AE16 |

No answer = no consent (AE12, PX01). Withdrawal is a new record, never an
edit (P04 / AE16: "can change it at any time"). Paper consent needs a photo
of the signed form (AE16) and is shown to the parent in their app.

Consent capture is refused today (`recordGuardianConsent`); it stays refused
until academy decision 2 approves the wording.

### 2.13 Events and recitals

| Collection | Key fields | Figma |
|---|---|---|
| `events/{id}` **new** | `name`, `type` (recital · openPractice · workshop · holidayNotice), `startsAt`, `venue?` ("venue to confirm"), `branchIds[]`, `childrenPerform`, `askPhotoConsent`, `status` (draft · invitesSent · past), `rehearsals[]` (sessionIds or dates) | AX01–AX03 |
| `events/{id}/performers/{studentId}` **new** | `staffId` (chooser), `piece`, `mode` (solo · group), `status` (proposed · sentToAdmin · confirmed) | TX04, SX01, AX02 |
| `events/{id}/rsvps/{guardianId}` **new** | `studentIds[]`, `guestCount`, `photoAnswer` (yes · no, also written to `consents`) | PX01 |

Nobody is told "not chosen" (TX04): non-chosen students have no performer
document at all.

### 2.14 Waitlist

| Collection | Key fields | Figma |
|---|---|---|
| `waitlist/{id}` **new** | `batchId`, `childFirstName`, `guardianId?` or `demoRequestId?`, `courseId`, `joinedAt`, `source` (demo · existingFamily), `status` (waiting · offered · accepted · declined · expired · removed) | AX04, PX02 |
| `waitlistOffers/{id}` **new** | `waitlistId`, `batchId`, `startDate`, `expiresAt` (+48 h), `sendWhatsApp`, `status` (open · accepted · declined · expired) | AX05, PX03 |

A family can read only its own entry and position (AX04). Position is
computed by a function (count of earlier `waiting` entries), not stored, so it
cannot drift.

### 2.15 Leave and cover

| Collection | Key fields | Figma |
|---|---|---|
| `leaveRequests/{id}` **new** | `staffId`, `branchId`, `date`, `reason` (Unwell · Appointment · Other; **admin only**), `notesForCover?`, `sessionIds[]`, `status` (requested · coverPlanned · covered · declined) | TX01, TX02, AX06 |
| `covers/{id}` **new** | `leaveRequestId`, `sessionId`, `kind` (substitute · move), `coverStaffId?`, `movedTo?`, `familyMessage`, `familiesAccepted?` | AX07, TX03, PX04 |

Family notice is written only when the cover is confirmed (AX06 rule).

### 2.16 Demo bookings and admissions

`demoRequests` and `admissions` exist. Additions seen in AE02/AE03:
`childFirstName`, `childAge`, `requestedSlot`, `heardAbout`, demo `status`
(toConfirm · confirmed · attended · noShow), `confirmedSlot`. Demo requests
stay separate from confirmed classes (brand rule).

### 2.17 Notifications

| Collection | Key fields | Figma |
|---|---|---|
| `notifications/{uid}/items/{id}` **new** | `kind` (classReminder · classChange · teacherMessage · feeReminder · makeupConfirmed · consentNeeded · digest · event · questionAnswered), `title`, `body`, `link`, `createdAt`, `readAt?` | PN02 |
| `notificationPrefs` on `guardians` / `users` | `classReminders`, `teacherMessages`, `feeReminders`, `weeklyDigest`, `events`; class changes always on (PN01) | PN01, PA02 |
| `devices/{uid}/tokens/{token}` **new** | FCM token, platform, `lastSeen` | PA02 "Turn on reminders" |

Push needs Firebase Cloud Messaging (FCM). That is a new package
(`firebase_messaging`) — **not added without approval**.

### 2.18 Activity log

`auditLogs` (exists) stays the one activity log: `actorUid`, `actorRole`,
`action`, `target` ({collection, id}), `before?`, `after?`, `at`,
`undoUntil?`, `undoneBy?`. Read-only, server-written (A12). AE15's "undo from
the activity log within 24 hours" is a function that writes a reversing
entry; it never edits or deletes the original.

### 2.19 Relationship sketch

```
branch ─┬─ batch ─┬─ session ─┬─ attendance/{student}
        │         │           ├─ absenceReport · lateNotice · makeupRequest
        │         │           └─ cover ← leaveRequest ← staff
        │         └─ enrolment ── student ──┬─ guardianLink ── guardian
        │                                    ├─ practiceLogs · observations
        │                                    ├─ recording ── feedback
        │                                    ├─ questionThread ── staff
        │                                    ├─ invoice ── payment ── receipt
        │                                    └─ consent ── consentForm
        └─ waitlist ── waitlistOffer
event ─┬─ performers/{student}   announcement ── reads/{guardian}
       └─ rsvps/{guardian}       notifications/{uid}   auditLogs
```

---

## 3. Security rules, per role

Same pattern as today: claims decide the role, `request.auth.token` carries
`branches`, `guardianId`, `studentId`, `staffId`. Client writes stay denied.

### 3.1 Read matrix

✓ = read; **B** = own branches only; **M** = only rows that are theirs (own
child, own class, own thread); — = none.

| Data | Admin | Branch staff | Teacher | Guardian | Student |
|---|---|---|---|---|---|
| `staff` (real names, phone) | ✓ | B (no phone of other branches) | own record | — | — |
| `staffPublic` | ✓ | ✓ | ✓ | ✓ | ✓ |
| `branches`, `courses`, published `lessons` | ✓ | ✓ | ✓ | ✓ | ✓ |
| `batches`, `sessions` | ✓ | B | M (teaches, or covers) | M (child enrolled) | M (enrolled) |
| `sessions.classNotes` | ✓ | B | M | — | — |
| attendance | ✓ | B | M | M | M |
| absence, late, make-up | ✓ | B | M | M | M (own) |
| practice assignments | ✓ | B | M | M | M |
| practice logs, progress | ✓ | B | M (own students) | M | own |
| recordings + feedback | ✓ | — (no need seen in Figma) | M (own students) | M | own |
| observations | ✓ | B | M | M | own |
| question threads | ✓ (support) | — | M | M (read only) | own |
| conversations (parent↔teacher/branch) | ✓ | B (branch threads) | M | M | — |
| announcements | ✓ | B | M (to their classes) | M (audience) | M if audience includes students — none in Figma, so **—** |
| fees, invoices, payments, receipts | ✓ | B | — | M | **—** |
| consents | ✓ | B (status only, AE11 roster) | status only for own students (TX03 "photos: yes/no") | M | — |
| events | ✓ | B | M | M (invited) | M (performing, SX01) |
| performers | ✓ | B | M (own classes) | M (own child) | own |
| waitlist | ✓ | B | — | own entry only | — |
| leave + cover | ✓ | B (reason hidden) | own requests; cover briefs they take | family notice only | family notice only |
| leave **reason** | ✓ only | — | own | — | — |
| notifications | own | own | own | own | own |
| `auditLogs` | ✓ | — | — | — | — |

Notes:

- Branch staff do not see leave reasons (TX01: "only the admin sees it").
- Teachers see consent **status** for their students, never the form or
  parent identity, via a derived field written by functions on the roster
  (`sessions/{id}/attendance/{student}.photoConsent`), so the rules stay simple.
- Rules can't hide single fields. Anything a role must not see (leave reason,
  staff real name, class notes) lives in a separate doc or sub-collection.
  That is why `staffPublic` and `leaveRequests/{id}/private/reason` exist.

### 3.2 Children's data

- Every child-linked read checks the link: `myGuardianId() in
  resource.data.guardianIds` (copied onto the doc by functions), or
  `claim('studentId') == resource.data.studentId`, or the teacher's
  `staffId in resource.data.staffIds`.
- Recordings of under-18 students are readable by a teacher **only after**
  a `recordingSharing` consent says yes (SE09). Enforced twice: the function
  that moves a recording to `sent` checks consent, and Storage rules check
  `recordings/{id}.status == 'sent'`.
- No child's data is readable by another family. Waitlist and demo lists
  carry first names only (AX04, AE02).
- Students get **no fee, payment or receipt read path** at all.

### 3.3 Writes

All through Cloud Functions with audit entries, as today. One possible
exception, **OPEN**: practice logs are high-volume and low-risk; writing them
straight from the student's app (rule: `isStudent() && studentId matches &&
fields valid`) would work offline through Firestore's cache. Recommendation:
keep functions-only for now, and queue offline logs on the phone (the timer
already stores locally).

---

## 4. Cloud Functions and scheduled jobs

### 4.1 Callable functions (one per user action, each audited)

Grouped by flow; names are proposals.

- **Class:** `generateSessions` (admin), `markAttendance`, `saveClassNotes`,
  `reportAbsence`, `undoAbsence` (10 s window), `reportLate`,
  `requestMakeup`, `confirmMakeup`, `offerOtherTime`.
- **Practice:** `setPractice`, `logPractice`, `markStepDone`,
  `sendEncouragement`.
- **Recordings:** `createRecordingUpload` (returns a Storage path),
  `sendRecording` (checks consent), `sendFeedback`, `undoFeedback`,
  `addObservation`.
- **Questions and messages:** `askQuestion`, `answerQuestion`,
  `sendMessage`, `sendAnnouncement`, `markAnnouncementRead`.
- **Fees:** `startUpiPayment`, `checkPayment`, `recordDeskPayment`,
  `resolvePaymentToCheck` (paid · not received), `undoPayment` (24 h).
  `recordDeskPayment` and `resolvePaymentToCheck` require a re-auth within
  10 minutes (O6) — the current admin re-auth rule is "last hour" (G09).
  **OPEN:** which window.
- **Consent:** `answerConsent`, `withdrawConsent`, `recordPaperConsent`
  (with photo), `remindConsent`. All refused until decision 2.
- **Events:** `createEvent`, `sendInvites`, `proposePerformers`,
  `confirmPerformers`, `answerRsvp`.
- **Waitlist:** `joinWaitlist`, `offerPlace`, `answerOffer`.
- **Leave:** `requestLeave`, `planCover`, `confirmCover`.

### 4.2 Scheduled jobs (Cloud Scheduler, IST)

| Job | When | What | Figma |
|---|---|---|---|
| `feeReminders` | daily 09:00 | For each unpaid invoice: **5 days before** due → in-app; **on the due date** → in-app + WhatsApp; **3 days after** → in-app, then flag for the front desk to call. Only to guardians, never students. Fixed wording, no late-fee threats, no lists. Inside 9 am–8 pm. | AX08 |
| `waitlistExpiry` | every 15 min | Offers past `expiresAt` (48 h) → `expired`, offer the next family automatically. | AX05 |
| `deliverQuestions` | 07:00 daily (+ every 15 min for safety) | Messages with `deliverAt <= now` → `delivered`, notify the teacher. | TE16 |
| `classReminders` | every 15 min | Notify guardians 1 hour before each session (if on). | PA02, PN01 |
| `weeklyDigest` | Sunday evening (**OPEN** time, proposal 18:00) | Per family: classes, practice minutes, make-ups, one teacher note, next week, fee due. | PH04 |
| `generateSessions` | nightly | Keep sessions created 8 weeks ahead from batches. | — |
| `markOverdue` | daily 00:30 | `due` invoices past due date → `overdue`. | AE06 |
| `recordingRetention` | daily | Apply §5 retention. | — |
| `quietHours` | (inside the notification sender) | Hold non-urgent pushes between 9 pm and 7 am. Class changes are urgent. | PN01 |

**Conflicts in Figma to settle (OPEN):**
1. PA02 and PN01 say fee reminders go "three days before"; AX08 (admin
   setting) says 5 days before, on the day, 3 days after. Proposal: AX08 is
   the rule; fix PA02/PN01 wording.
2. Quiet hours: PN01 says 9 pm – 7 am; AX08 says reminders only 9 am – 8 pm.
   Proposal: fee reminders 9 am – 8 pm, everything else 7 am – 9 pm.

### 4.3 Triggers

- On `payments` → `succeeded`: issue receipt, mark invoice paid, notify family
  (AE08 "receipt is in their app straight away").
- On `covers` → confirmed: notify families with the fixed message (AX07).
- On `makeupRequests` → confirmed: notify parent, student and that class's
  teacher (AE04).
- On consent change: refresh derived `photoConsent` on rosters.

---

## 5. Storage for recordings

| Item | Proposal | Figma |
|---|---|---|
| Path | `recordings/{studentId}/{recordingId}.m4a` | — |
| Upload | Only by the student (or the parent on their behalf — **OPEN**), size ≤ 10 MB, `audio/*` only, via a path issued by `createRecordingUpload` | SE06 |
| Parent permission | Students under 18: stays on the phone until a `recordingSharing` consent is yes; then sends by itself. "Keep on this phone only" stays possible. | SE07, SE09 |
| Who can listen | The student, their linked guardians, the teacher(s) of their batch, admins. Not branch staff (no Figma need). Not other families. | SE06, SE07, TE08 |
| Reference audio | `lessons/{lessonId}/reference.m4a`, readable by anyone signed in | SE05, SE12 |
| Paper consent photos | `consents/{consentId}/form.jpg`, admin + that guardian only | AE16 |
| Retention | **OPEN, academy decision 2.** Not in Figma. Options: (a) delete 90 days after review; (b) keep for the term, delete at term end; (c) keep until the student leaves + 30 days. Recommendation: (a), with the feedback text kept. Deleting a consent stops new sharing and removes unreviewed recordings. | — |
| Download | No download button for teachers; stream only. | — |

Storage needs the real Firebase project with billing (academy decision 1, T08
note "Needs file storage on the real Firebase project").

---

## 6. Payments — UPI options (no choice made)

Figma's flow: pay with a UPI app on this phone, a UPI ID, or at the branch
(PF02); "We check the payment automatically" (PF03); success with UPI
reference (PF04); failure that tells the family not to pay twice (PF05);
admin "payment to check" against the bank statement (AE09).

| Option | How it works | Pros | Cons |
|---|---|---|---|
| **A. UPI intent / deep link only** (`upi://pay?pa=…&am=…&tr=…`) | App opens the family's UPI app with the academy's VPA and amount. | No gateway fee; no new company to sign with. | The app **cannot verify** the payment: the return value from the UPI app is not trustworthy. PF03's "we check automatically" is impossible; every payment becomes AE09 manual checking against the bank statement. Risk of disputes. |
| **B. Payment gateway with UPI** (for example Razorpay, Cashfree, PayU — names for comparison only) | Server creates an order; the gateway's SDK or intent flow collects; gateway calls our webhook; function marks paid. | Verified status, automatic receipts, refunds, settlement reports; supports PF02's UPI app + UPI ID; AE09 only for rare edge cases. | Fees (UPI is often low/zero MDR for small merchants, but plans vary — **to confirm** with providers), KYC onboarding, a new SDK package (needs approval), webhook secret management. |
| **C. Bank's own UPI collect / dynamic QR with API** | Bank gives a merchant VPA and a status API. | Can be cheapest; money goes straight to the academy's bank. | Depends on the academy's bank offering an API; integration varies widely. |
| **D. Desk only (cash, card, UPI at desk)** | AE07 only. | Nothing to integrate; available now once invoices exist. | No in-app payment. |

Points to confirm before choosing (not legal or commercial advice):
- Whether "A UPI ID" (collect request) is still offered for merchant payments
  under current NPCI rules — collect requests have been restricted; check with
  the chosen provider.
- Who issues receipts (app vs gateway), and GST on fees, if applicable.

Recommendation for discussion only: **D now, B later**. D needs only invoices
and receipts; B is the only option that makes PF03 true.

---

## 7. India DPDP Act 2023 — questions for the academy

These are questions, not legal conclusions. The academy should confirm the
answers with a qualified adviser.

1. **Who is a child?** The Act treats anyone under 18 as a child. Does the
   academy agree that every student under 18 needs verifiable consent from a
   parent or lawful guardian before their data is processed?
2. **How is the parent verified?** Options: (a) the parent signs in with
   their own phone number that the academy already holds from admission
   (today's `claimGuardianAccess`); (b) a signed paper form recorded with a
   photo (AE16); (c) in person at the desk with ID. Which are acceptable?
3. **What is the notice?** What exact text, in which languages, explains what
   is collected (names, attendance, practice, recordings, photos, payments),
   why, and how to withdraw? (P09 already reserves a place for it.)
4. **Separate consents?** Should recordings and event photos be separate,
   optional consents from the basic consent to run classes? (AE12 already
   treats them separately.)
5. **Tracking and monitoring.** The Act restricts tracking or behavioural
   monitoring of children. Do practice-minute logs and the weekly digest
   count? Proposal: they are educational records shown to the parent; confirm.
6. **No targeted advertising** to children — confirm the app never uses
   student data for marketing (the current app does not).
7. **Retention.** How long are records kept after a student leaves? After a
   demo that never converts? (Needed for §5 and for `demoRequests`.)
8. **Erasure and correction.** Who handles a parent's request to correct or
   erase data, and in what time?
9. **Breach notice.** Who is the contact, and who tells the Data Protection
   Board and families?
10. **Data location and processors.** Firebase region (functions run in
    asia-south1 today), WhatsApp provider, payment gateway — are these
    acceptable processors, and is there a contract with each?
11. **Students signing in themselves** (academy decision 4): from what age,
    and does the parent's consent cover the student's own account?
12. **Commencement.** Which obligations already apply on the dates the
    academy goes live, given the Rules' phased start? (Confirm with adviser.)

Until answered, the current refusal to store real data or capture consent
stays in place.

---

## 8. Indexes

Composite indexes the screens will need (add to `firestore.indexes.json` when
built):

| Collection | Fields | For |
|---|---|---|
| `sessions` | `batchId` ↑, `date` ↑ | TE02, SE15, PE06 |
| `sessions` | `teacherStaffId` ↑, `date` ↑ | TE01, TE02 |
| `sessions` | `branchId` ↑, `date` ↑ | AE01 "today at this branch" |
| `makeupRequests` | `branchId` ↑, `status` ↑, `createdAt` ↑ | AE04 |
| `recordings` | `teacherStaffId` ↑, `status` ↑, `sentAt` ↑ | TE08 oldest first |
| `questionThreads` | `staffId` ↑, `status` ↑, `lastMessageAt` ↓ | TE16 |
| `invoices` | `branchId` ↑, `period` ↑, `status` ↑ | AE06 |
| `invoices` | `guardianIds` (array) , `dueDate` ↑ | PF01 |
| `invoices` | `status` ↑, `dueDate` ↑ | fee reminder job |
| `payments` | `status` ↑, `attemptedAt` ↑ | AE09 |
| `waitlist` | `batchId` ↑, `status` ↑, `joinedAt` ↑ | AX04, position |
| `waitlistOffers` | `status` ↑, `expiresAt` ↑ | expiry job |
| `leaveRequests` | `branchId` ↑, `date` ↑ | AX06 |
| `announcements` | `audience.batchId` ↑, `createdAt` ↓ | TE13 |
| `consents` | `formId` ↑, `answer` ↑ | AE12 counts |
| `events` | `branchIds` (array), `startsAt` ↑ | AX01 |
| `auditLogs` | `at` ↓ (single-field, exists) | A12 |

---

## 9. Migration from current data

Current data is synthetic only (enforced on the server), so migration is
low-risk. Proposed order, each step its own commit, emulator-tested:

1. **No breaking renames.** Existing collections and fields stay. New fields
   are optional and back-filled by a one-off admin function.
2. Add `branches` and `courses` from the fixed lists (five branches, three
   courses). Existing `students.branchId` / `courseIds` values are checked
   against them; mismatches are reported, not fixed silently.
3. Add `staff` + `staffPublic`; back-fill from `users` where `role` is
   staff/teacher/admin; assign `staffCode`s (admin enters them).
4. Add `staffId` custom claim for staff and teachers (claims refreshed on next
   sign-in; nothing in the app breaks without it).
5. Replace `students.teacherUids` with enrolments → batch → teacher. Keep
   `teacherUids` in step (written by functions) until the rules move over,
   then drop it.
6. Copy `guardianIds` onto child-linked docs at write time for rules.
7. `consents`: add `formId`/`formVersion` fields; current refusal stays.
8. Practice: the on-phone timer store (D87) gets an "upload my saved
   sessions" step once server logs are approved; nothing is uploaded silently.
9. Rules and indexes deploy together with each step; the existing rules test
   suite (`firebase-tests`) gets a case per new collection and role.

---

## 10. Decisions (owner delegated them on 2026-12-08, recorded as D90)

The owner approved the proposal and asked for the best choice on each open
item. Items marked **academy** are legal or business facts only the academy
can supply; they stay blocked and the app keeps its safe default.

| # | Decision | Choice | Why |
|---|---|---|---|
| 1 | Teacher sign-in | Work email + password (as built) | Already built and tested; no SMS cost; staff phones stay private. Figma AA01 wording to be aligned. |
| 2 | Consent wording and verification | **Academy.** Capture stays refused. | Legal text can't be invented. |
| 3 | Recording retention | Delete the audio 90 days after the teacher's review; keep the written feedback. Unreviewed recordings are deleted when consent is withdrawn. | Smallest amount of children's audio kept. |
| 4 | Parent uploads a recording for the child | No: student only | Fewer paths to children's audio. |
| 5 | Student practice notes | Private to the student | SE03 says "for yourself". |
| 6 | Practice-log writes | Through functions only | Keeps the "no client writes" rule; the phone already queues sessions. |
| 7 | Payments | Option D (record desk payments and receipts) now; a payment gateway later, after the academy picks a provider | Only real records, no money flows through the app yet. No real payments. |
| 8 | Fee reminder schedule | AX08: 5 days before, on the day, 3 days after | Admin setting is the rule; PA02/PN01 copy follows it. |
| 9 | Quiet hours | Fee reminders 9 am–8 pm; other non-urgent notices 7 am–9 pm; late questions delivered at 7:00 IST | Combines PN01 and AX08. Class changes are never held. |
| 10 | Weekly digest | Sunday 18:00 IST | "Sunday evening" (PH04). |
| 11 | Re-auth window | 10 minutes for money and consent actions; 1 hour stays for other admin actions | Stricter where it matters (O6). |
| 12 | Push notifications | Deferred: in-app notification centre first | FCM needs Android/iOS config changes and the real project; both are outside the current rules. |
| 13 | WhatsApp | Off. The flag is stored; nothing is sent | No provider or approved templates. |
| 14 | Student sign-in age | **Academy.** Unchanged | Decision 4. |
| 15 | Branch staff hear recordings | No | No Figma need. |
| 16 | Levels and capacity | Levels: Beginners, Juniors, Intermediate, Advanced. Capacity set per batch by the admin (1–30) | As drawn in AE10/AX04. |
| 17 | Firebase project, billing, Storage | **Academy.** Built and tested on the emulators until then | Decision 1. |

Build order: §9, starting with batches, enrolments, sessions and attendance.
