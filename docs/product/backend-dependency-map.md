# SaMaVeDa — backend dependency map

What each feature needs from the backend, and what is stopping it. Evidence:
`docs/qa/academy-decisions-evidence-audit.md` (code-level audit) and
`docs/academy-decisions.md` (decisions D1–D5 below refer to its sections 1–5).

Legend:
- **A — Implemented:** the backend capability exists and is tested on the emulator.
- **B — Needs backend work:** no academy decision blocks it; code is missing.
- **C — Blocked by academy policy:** cannot be built correctly until the academy decides.
- **D — Ready for UI, not for integration:** the UI can be built now with pending states; the data source is not available yet.

Everything below runs on the local emulator only. Nothing works in
production until academy decision 1 (real Firebase project) is made, and the
default release build does not connect to Firebase at all.

## Platform-wide

| Capability | Status | Evidence / blocker |
|---|---|---|
| Real Firebase project, deployment, budgets | C | Decision 1. No `.firebaserc`/platform config; `backend.dart` uses placeholder options. |
| App Check | B + C | Functions set `enforceAppCheck: !EMULATOR`; client never activates App Check. Needs provider setup (B) on a real project (C, decision 1). Until then, client calls to a real project are expected to fail. |
| Session revocation in production | B | Not verified; Auth emulator does not enforce refresh-token revocation. |
| Open screens after access loss | Known limit | Listeners keep last results until the app re-checks on resume/launch. |
| Push notifications | B + C | No messaging service; needs real project. Screen G10 is pending. |
| File storage (recordings, documents) | B + C | No Storage rules or bucket; needs real project. |
| Physical-device access to local emulators | B | FlutterFire `automaticHostMapping` rewrites 127.0.0.1 to 10.0.2.2; needs `automaticHostMapping: false` when `EMULATOR_HOST` is set (review D-1) |
| Offline vs expired session classification | B | Non-network auth errors from an unreachable backend end the session (review D-2) |
| Live personal data | C | `LIVE_PERSONAL_DATA` off; server refuses non-synthetic records (decision 2). |

## By feature

| Feature | Screens | Status | What exists | What is missing |
|---|---|---|---|---|
| Public content (courses, branches, events, community, about) | Guest B03–B12, P06, S05 | A (bundled) | Bundled catalogs; verified-content gating (`Pending<T>`) | Unverified contact details, faculty, FAQ, gallery, testimonials need academy content (GU02–GU04) |
| Demo booking | B14–B17 | A | `submitDemoRequest` (synthetic only), `SMV-` references | Real submissions need decisions 1 and 2 |
| Parent phone sign-in and linking | G02–G03, P01 | A | Phone Auth, `claimGuardianAccess` | Real SMS needs decision 1 |
| Staff sign-in, reset | G04 | A | Email/password Auth | Admin two-step sign-in: C (decision 3) |
| Account states (not linked, disabled, expired) | G05–G07 | A | `SessionGate`, `disabledAccounts` marker in rules | Production revocation verification |
| Admin re-auth | G09 | A | `requireCaller(fresh)` + `runPrivileged` | — |
| Guardian: children, links, consent status | P01–P04 | A | Rules allow own children and own links | — |
| Guardian consent capture | P09 | C | `recordGuardianConsent` refuses (empty approved list) | Decision 2: wording, version, verification |
| Privacy and terms page | GU01, P07 | C | Pending page | Decision 2 |
| Family Engagement Hub (messages, announcements) | P05, T10 | B + C | Nothing | Messaging data model, rules, functions (B); who may message whom and retention (C, decisions 2 and 5) |
| Musical Growth display | P04, S04, T06 | D | Dimension names only | Observation records (B); scale/frequency, if any (C) |
| Musical Growth recording | T09 | B + C | Nothing | Observation model and teacher write function (B); needs assignments (C, decision 5) |
| Practice (set, submit, review) | S02–S03, T07–T08 | B + C | Nothing | Practice model, functions, storage for recordings (B); teacher assignment (C, decision 5) |
| Schedule and attendance | P03, S06, T02–T04 | C | Nothing | Class/batch/schedule model and attendance owner (decision 5), then backend (B) |
| Students Management / Profile Workspace | T05–T06 | B + C | `teacherUids` field exists, never set; rules let assigned teachers read | Assignment function (B) after decision 5 |
| Academy Intelligence Center | T11 | D | Nothing to aggregate | Attendance, practice and observation records |
| Student accounts | S00–S06 | C | Rules recognise `student` role; no provisioning; student records have `authUid: null` | Decision 4 (age, guardian control, verification), then provisioning function (B) |
| Admissions | A02–A03 | A | `createAdmission`, `updateAdmissionStatus` (ordered transitions) | — |
| People: students, guardians, linking | A04–A07 | A (synthetic) | `createStudent`, `createGuardian`, `linkGuardian`, `unlinkGuardian` | Real records need decision 2 |
| Staff invitation | A08–A10 | A (saved, not sent) | `inviteStaff` creates account + role; status `pending_delivery` | Email provider and sender: C (decision 3) |
| Disable/enable account | A11 | A | `setAccountDisabled` + rules marker | Production revocation verification |
| Activity log | A12 | A | Server-written `auditLogs`, admin read | — |
| Academy setup status | A13 | D | Static list of open decisions | Could read flags from config later (B) |
| Teaching setup (teachers, classes, schedules) | A14 | C | Nothing | Decision 5 |
| Notifications center | G10 | B + C | Nothing | Messaging service (B) on a real project (C) |

## Deferred features (present in older Figma pages, not in v2)

| Feature | Blocker |
|---|---|
| Fees, payments, membership, invoices, scholarships | Academy fee policy and payment provider (financial decision; never shown to guests) |
| Certificates and achievements | Academy must define what is awarded and how it is verified |
| Support tickets, FAQ, feedback | Support process and owner not defined |
| Downloads / offline library, audio player | Approved learning content and storage |
| Video player / live video class | Out of scope: Live Teaching Workspace is not video |
| Wellness, streaks, referral, merchandise, alumni groups | No approved policy; alumni groups stay restricted |
| Lesson planner, resource vault, custom reports, custom roles, finance dashboards | Curriculum, content and finance decisions; later phases |

## Added 2026-11-27

| Feature | Needs | Status |
|---|---|---|
| Branch directions and tap-to-call | Academy-verified address and phone per branch (`verified: true` in `branch_catalog.dart`) | Locality Maps search works now |
| Our gurus profiles | Approved faculty data and photos | Unavailable state |
| Teacher and Student Home data | Assignments, classes, schedules (decision 5); student sign-in (decision 4) | Pending states, no reads |


## Student experience (2026-11-27)

| Student screen | Works today | Needs from the backend | Blocked by academy decision |
|---|---|---|---|
| Student sign-in | Preview only | A student auth method; `student` role claim and `studentId` | Decision 4: student age and account rules |
| Home: Today card, Schedule | Real week dates | Classes, batches, teacher assignment, student enrolment | Batch and schedule publishing |
| Learning: Your course | Approved course list | Enrolment record linked to the account | n/a |
| Learning: Lessons and notes | n/a | Lesson content store, published by teachers | Content approval |
| Practice timer | On the phone (local) | Optional sync to share with the guru | Whether practice is shared |
| Practice from your guru, Send your practice | n/a | Assignments, uploads (Storage), teacher review | Teacher workflow |
| Musical Growth | Six areas | Teacher observations collection, readable by the student and guardians | Scale and frequency (D5) |
| Attendance | n/a | Attendance marking by teachers | Attendance policy |
| Notifications | n/a | FCM and an in-app inbox | Which messages are sent |
| Membership and fees | n/a | Fee ledger; a payment gateway if payments are ever taken | Fee visibility; payments in the app |
| Certificates and achievements | n/a | Issuing and verification | Criteria |
| Downloads | n/a | Published content and offline storage | Content approval |
| Help: support requests, feedback | Branch contact | Ticket and feedback store | Support channel |
| Personal information | Account label | Student profile read and edit rules | What students may edit |
