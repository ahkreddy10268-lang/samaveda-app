# SaMaVeDa — Academy decision register

Status as of 2026-11-27, branch `feature/guest-home-integration`.

This register lists the decisions the academy must make before the backend
foundation can move beyond the local synthetic environment. It describes
current behaviour only; it does not change it. Evidence for the current state
is in `docs/qa/backend-foundation-qa.md` and `docs/design-inventory.md`.

**This is the authoritative academy decision register.** The supporting
technical evidence for its statements is in
`docs/qa/academy-decisions-evidence-audit.md`. That audit records what the
code and configuration show; it makes no decisions. If the two ever differ,
correct the audit to match this register's decisions and the code's facts.

**The backend foundation is not production-ready.** It has only run against
the local Firebase Emulator Suite (project `demo-samaveda`) with synthetic
seed data. No real Firebase project, billing, deployment or real person's data
has been used.

Each decision is split into:

- **Academy decision** — policy, legal, commercial or organisational choices
  only the academy can make.
- **Technical follow-up** — implementation work that can only start once the
  academy decision is made. These are not decisions for the academy.

Blocker types:

- **Production-release blocker** — the app must not be released to real users
  until this is resolved.
- **Feature-development blocker** — a feature cannot be built or completed
  until this is resolved.

---

## Summary

| # | Area | Blocker type | Decision-maker |
|---|---|---|---|
| 1 | Firebase project and deployment | Production-release | Not assigned |
| 2 | Privacy, guardian consent and data retention | Production-release (**blocked**) | Not assigned |
| 3 | Staff invitation and administrator security | Production-release | Not assigned |
| 4 | Student independent sign-in | Feature-development and production-release | Not assigned |
| 5 | Teaching structure | Feature-development | Not assigned |
| 6 | Waiting-list offer hold (open, 48 h for now) | Neither: a default is in place | Owner |

---

## 1. Firebase project and deployment

**Responsible academy decision-maker:** Not assigned
**Blocker type:** Production-release blocker

### Academy decisions

| Decision | Why it is needed |
|---|---|
| 1.1 Does the academy approve creating a real Firebase project for SaMaVeDa, and who owns the Google account and project? | Every backend feature currently runs only on local emulators. A real project is the only way to host data, sign-in and functions for real users. |
| 1.2 Does the academy approve the Blaze (pay-as-you-go) billing plan? | Cloud Functions (`functions/index.js`: invitations, admissions, guardian linking, demo booking, account disable) require Blaze. Without it none of the server logic can be deployed. |
| 1.3 What monthly budget, budget alert thresholds and alert recipients does the academy set? | Blaze billing has no automatic spending cap. Budget alerts notify but do not stop spending, so the academy must decide the limits and who acts on alerts. |
| 1.4 Who is authorised to deploy to production and to approve each release? | Deploying changes security rules and server logic that guard children's records; ownership must be clear. |
| 1.5 Does the academy accept App Check (device attestation) as a production requirement, and the platforms to support (Android, iOS, web)? | All callable functions are declared with `enforceAppCheck: !EMULATOR`, so once deployed they are configured to reject calls without a valid App Check token. The app does not activate App Check, so its function calls to a real project would be expected to fail (not yet observed on a real project). |

### What happens now

- The app talks only to the local Emulator Suite, and only in debug builds made
  with `--dart-define=BACKEND=emulator`. The default release build is
  Guest-only and contains no emulator address (QA closure).
- There is no `firebase_options.dart` and no `.firebaserc`; `flutterfire configure`
  has not been run.
- Functions are configured for region `asia-south1` with `maxInstances: 10`
  (a technical default, not an academy-approved cost limit).
- The `firebase_app_check` package is listed in `pubspec.yaml`, but App Check
  is not activated anywhere in the app code, and no debug provider or token is
  configured. The default build never initializes Firebase at all.
  Evidence: `docs/qa/academy-decisions-evidence-audit.md`.

### Blocked

- Any deployment of Firestore rules, indexes or Cloud Functions.
- Real parent phone sign-in, staff email sign-in and admin tools for real users.
- Demo booking submitted to the academy (guests currently see a preview/result
  only against the emulator).
- App Check enforcement and production verification.
- Every item in the "must be verified against a real Firebase project" list below.

### Needed to unblock

- Written approval for the project and Blaze billing, the named owner, the
  budget figure, alert thresholds and alert recipients.
- Named person(s) allowed to deploy and approve releases.
- Confirmation of supported platforms for App Check.

### Technical follow-up (not academy decisions)

- Create the project, run `flutterfire configure`, set budget alerts.
- Choose App Check providers per platform (for example Play Integrity on
  Android, App Attest / DeviceCheck on iOS, reCAPTCHA Enterprise on web),
  register debug tokens for development, and activate App Check in the app.
- Verify App Check in monitoring mode before enforcing it.
- Review `maxInstances` and other cost limits against the approved budget.

---

## 2. Privacy, guardian consent and data retention

**Responsible academy decision-maker:** Not assigned
**Blocker type:** Production-release blocker

> **Status: BLOCKED.** Nothing in this area can progress until the academy
> supplies approved content and policy decisions. No legal wording has been
> or will be drafted by the development side; the items below only describe
> what is missing.

### Academy decisions

| Decision | Why it is needed |
|---|---|
| 2.1 Who in the academy is authorised to approve the Privacy Policy, Terms and Conditions, consent wording and retention policy? | Approval must come from someone with authority to bind the academy. Without a named approver nothing below can be accepted. |
| 2.2 Supply an academy-approved Privacy Policy. | The app will hold children's and guardians' personal data (names, phone numbers, relationships, admissions). |
| 2.3 Supply academy-approved Terms and Conditions. | Needed before real users sign in or submit bookings. |
| 2.4 Supply approved guardian consent wording, with a version identifier. | Consent records are stored against a specific approved version. |
| 2.5 Decide how the academy verifies that a person giving consent is the child's guardian. | Linking and consent grant access to a child's records. |
| 2.6 Decide retention and deletion periods for each kind of record (enquiries, demo requests, admissions, students, guardians, consents, invitations, audit logs) and what happens when a guardian asks for deletion. | The backend currently keeps every record indefinitely; there is no deletion schedule. |

### What happens now

- **Synthetic data only, enforced on the server.** `createGuardian`,
  `createStudent` and `submitDemoRequest` refuse any record not flagged `synthetic: true` unless the
  server flag `LIVE_PERSONAL_DATA` is set. It is not set.
- **Consent capture is refused.** `recordGuardianConsent` rejects every request
  with `consent-not-configured`, because the list of approved consent versions
  (`APPROVED_CONSENT_VERSIONS`) is empty. Guardian links are created with
  `consent: null`.
- The Figma `screen-privacy-terms` screen is **Held**: legal text must come
  from the academy. The guardian Hub and consent screens are placeholders.
- No retention or deletion job exists.

### Blocked

- Storing any real child's or guardian's data.
- Guardian consent screens and consent recording.
- The privacy/terms screen.
- Any production release.

### Needed to unblock

- Named approver.
- Final approved Privacy Policy, Terms and Conditions and consent wording,
  each with a version and effective date.
- A written guardian-verification process.
- A retention and deletion schedule per record type.

### Technical follow-up (not academy decisions)

- Add approved consent version(s) to the server, build the consent and
  privacy/terms screens from the supplied text.
- Implement deletion and retention per the approved schedule.
- Only then enable `LIVE_PERSONAL_DATA` in production.

---

## 3. Staff invitation and administrator security

**Responsible academy decision-maker:** Not assigned
**Blocker type:** Production-release blocker

### Academy decisions

| Decision | Why it is needed |
|---|---|
| 3.1 Does the academy approve paid email delivery for staff invitations? | Invited staff need to receive a sign-in link. Production invitations are currently saved but not sent. |
| 3.2 Which email provider, and what sender name and address (on an academy-owned domain)? | Invitations must come from an identity staff recognise and trust. |
| 3.3 Does the academy approve Identity Platform (paid Firebase Authentication upgrade) or another supported approach for stronger administrator sign-in? | Administrators can create records, invite staff and disable accounts; a password alone is weak protection. |
| 3.4 What two-step sign-in policy applies to administrators (required or optional; which second factor; recovery when a device is lost)? | Determines what must be built and how locked-out admins regain access. |

### What happens now

- `inviteStaff` creates the account, sets the role and branches, and records
  the invitation. In production configurations no link is generated and the
  invitation status is `pending_delivery`; the app shows "Invitation saved,
  not sent". A test link is shown only in non-release emulator builds under a
  `demo-*` project, and is never stored, logged or audited.
- The invited account and its role are created when the invitation is saved.
- Admin-role callers of staff/admin functions must have signed in within the
  last hour (`auth_time` check, `ADMIN_FRESH_SECONDS`); this check does not
  apply to staff-role callers. There is no two-step sign-in.

### Blocked

- Onboarding real staff, teachers and additional admins.
- Admin two-step sign-in.

### Needed to unblock

- Approval of email cost, the chosen provider, sender identity and domain.
- Approval of Identity Platform (or alternative) and the admin two-step policy,
  including recovery.

### Technical follow-up (not academy decisions)

- Integrate the approved email provider, configure the sender domain
  (SPF/DKIM), and switch invitation delivery on.
- Enable and enforce multi-factor sign-in for the admin role.

---

## 4. Student independent sign-in

**Responsible academy decision-maker:** Not assigned
**Blocker type:** Feature-development blocker (student home) and
production-release blocker (any student account)

No age threshold is proposed here. The academy must decide it, with its own
legal advice.

### Academy decisions

| Decision | Why it is needed |
|---|---|
| 4.1 What is the minimum age at which a student may have their own independent account? | Determines whether student accounts exist at all and for whom. |
| 4.2 Below that age, what must remain guardian-controlled (sign-in, what the student can see, who can contact them)? | Defines the access model for younger students. |
| 4.3 How does the academy verify a student's age and the guardian's authority to approve the account? | Account creation grants access to records; the check must be reliable. |

### What happens now

- Security rules already recognise a `student` role that can read only its own
  student record, but **no server function grants the student role**. Students
  cannot sign in. Student profile records (`authUid: null`) are separate from
  sign-in accounts.
- Guardians sign in by phone and see their linked children under My Family.
- Student home screens are not built.

### Blocked

- Student sign-in and the student home, profile, attendance, certificates and
  assignments screens mapped in Figma.

### Needed to unblock

- The approved age threshold, the guardian-controlled rules below it, and the
  verification process, signed off by the approver named in decision 2.1.

### Technical follow-up (not academy decisions)

- Server function to create or activate student accounts under the approved
  rules; student home screens; tests for the age and guardian checks.

---

## 5. Teaching structure

**Responsible academy decision-maker:** Not assigned
**Blocker type:** Feature-development blocker

No teacher assignments, class names, timings or availability are assumed here.

### Academy decisions

| Decision | Why it is needed |
|---|---|
| 5.1 How are teachers assigned to students, and can a student have more than one teacher? | Teacher access to a student's record depends on this assignment. |
| 5.2 Which courses are offered at which branches, and which teachers teach them? | The app currently allows three courses and five branches as technical lists; per-branch courses are listed as unverified content. |
| 5.3 How are classes and batches structured (individual or group, size, level)? | Needed before schedules and attendance can be modelled. |
| 5.4 Where do class schedules come from, and who records attendance? | Defines ownership of attendance records. |
| 5.5 Who maintains these records day to day, and who approves changes? | Determines app roles and permissions for editing. |

### What happens now

- Student records carry a `teacherUids` list that is always created empty, and
  no function assigns teachers. Rules would let an assigned teacher read the
  student, but no teacher is ever assigned.
- Teachers are given branches when invited, but no courses.
- No class, batch, schedule or attendance data exists.
- Teacher and student homes are not built.

### Blocked

- Teacher home, class lists, schedules, attendance and assignments.
- Student and guardian views of schedules and attendance.

### Needed to unblock

- The academy's actual assignment model, course-by-branch list, class
  structure, schedule source and attendance owner, plus named maintainers.

### Technical follow-up (not academy decisions)

- Data model and server functions for assignments, classes and attendance,
  with rules and tests.

---

## 6. Waiting-list offer hold

**Responsible academy decision-maker:** Owner
**Blocker type:** Neither. The app works with the default; the owner is still
deciding the final value (logged 2026-12-08).

### Academy decision

| Decision | Why it is needed |
|---|---|
| 6.1 How long does a family have to accept an offered place before it can go to the next family? | Sets when an offer expires and what families are told. |

### What happens now

- An offer is held for **48 hours**. The value lives in one constant on each
  side: `WAITLIST_HOLD_HOURS` in `functions/index.js` (what is enforced) and
  `waitlistHoldHours` in `lib/features/events/events_data.dart` (what the
  desk screens say). A Flutter test fails if the two differ.
- After expiry the desk offers the place to the next family by hand; no
  scheduled job does it yet.

### Technical follow-up (not academy decisions)

- Change both constants to the chosen value and rerun the backend and Flutter
  tests. The design-system gallery sample still mentions 48 hours as example
  copy.

---

## Readiness summary

### 1. Safe to continue in the local synthetic environment

- Guest screens and content already Built or Draft-only in `docs/design-inventory.md`.
- UI and widget work on identity, guardian and admin screens using the
  emulator backend.
- Rules, functions and widget tests against the Emulator Suite with
  `firebase-tests/seed.mjs` synthetic data.
- Technical preparation that does not deploy, enable billing or store real
  data (for example, App Check wiring kept behind the emulator/debug path).

### 2. Blocked pending academy decisions

- Real Firebase project, Blaze billing, deployment ownership and budget (§1).
- Privacy Policy, Terms, consent wording, guardian verification, retention and
  deletion — **blocked until the academy supplies approved content** (§2).
- Real data entry (`LIVE_PERSONAL_DATA` stays off) and consent capture (§2).
- Staff invitation email delivery and admin two-step sign-in (§3).
- Student accounts and student screens (§4).
- Teacher assignments, classes, schedules and attendance (§5).

### 3. Must be verified against a real Firebase project before production use

- **Firebase session revocation has not yet been verified.** The Auth emulator
  does not enforce `revokeRefreshTokens` on token refresh. The device "Session
  expired" journey used server-side account removal instead. Revocation must
  be tested on a real project.
- **Already-open screens may keep their last displayed results until the app
  revalidates access.** Firestore listeners opened before an account is
  disabled keep showing their last results until the app re-checks on resume
  or next launch. New queries are refused immediately. Re-checks run at launch
  and on resume, not on a timer while the app stays in the foreground.
- App Check providers on each platform, first in monitoring mode, then enforced.
- Phone (OTP) sign-in with real SMS delivery, and staff email sign-in.
- Deployed Firestore rules and Cloud Functions behaving as in the emulator
  tests (role and branch checks, synthetic-only rule, admin recent sign-in,
  disabled-account refusal).
- The production invitation state ("Invitation saved, not sent") on a release
  build; it has only been widget- and unit-tested.
- Budget alerts firing to the agreed recipients.
