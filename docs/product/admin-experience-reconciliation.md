# Admin portal — Figma reconciliation and QA (2026-12-01, D81)

The Figma file has no page named "Admin". Admin frames were found by
searching every app-design page for frames named Admin, Owner or A01–A14.

| Source | Page | Frames | Role in this build |
|---|---|---|---|
| Blueprint v2 A01–A14, G09, M01 | SaMaVeDa Product Blueprint v2 (`12701:1542`) | 16 | **Approved mobile source** |
| Admin Home — Academy operations | Five Role Home Redesign (`12713:1542`) | 1 (`12714:1643`) | Approved, supersedes A01 layout (2026-11-27) |
| Admin · Admissions / People / Staff | Complete Mobile Experience Refinement (`12717:1542`) | 3 (`12722:1543`, `12722:1617`, `12722:1687`) | Approved refinements of A02, A04, A08 |
| Sprint 8 Academy Operations + Enterprise Operations (admin-*) | final User flow screens (`12103:6492`) | 36 desktop (1440 px) | **Reference only** (D24): finance, revenue, RBAC, task boards, multi-branch compare. Not a mobile build target and full of unapproved sample data |
| Admin & System Communication Hub | final User flow screens | 1 desktop (`12139:68963`) | Reference only (D24) |

Totals: 20 mobile frames reviewed against Flutter renders; 37 desktop
frames classified as obsolete for this build.

## Mobile frame inventory

Status: **Complete** = implemented and compared; **Equivalent** = same
content and behaviour, built with the shared component; **Blocked** =
designed pending state, waiting for an academy decision.

| Frame | Node | Purpose | Entry → exit | Controls | States | Flutter | Status |
|---|---|---|---|---|---|---|---|
| G09 Confirm password | `12703:1745` | Fresh sign-in before admin writes | any privileged action → retry | password, Cancel, Confirm | error | `_PasswordDialog` (`admin_common.dart`) | Complete (copy aligned) |
| A01 / Admin Home | `12706:2861`, `12714:1643` | Live counts and shortcuts | Home tab | hero action, pipeline Open, enquiry rows, branch rows, quick actions, setup | loading `…`, error `–`, zero | `_HomeTab` (`admin_shell.dart`) | Complete (Staff tile restored) |
| A02 Admissions | `12706:2961`, `12722:1543` | Enquiries and admissions | Admissions tab → A03 / enquiry details | Start admission, Details, filter chips, rows | empty, error, skeleton | `AdmissionsTab`, `_EnquiryCard` | Complete (avatar, parent line, masked number, Details, "n waiting") |
| A03 Admission detail | `12706:3038` | Status and next move | A02 row → note dialog | Move to rows, Open student record | complete | `AdmissionDetail`; `EnquiryDetail` for a demo request | Complete (info card, "Move to" rows) |
| A04 People — students | `12706:3102`, `12722:1617` | Students and guardians | People tab → A05 | segments with counts, search, rows, Add | empty, error | `PeopleTab` | Complete (counts, guardian tag) |
| A05 Student detail | `12706:3195` | Record, guardians, teaching | A04 row → A07 | Link guardian, Unlink, Start an admission | no guardian, pending teaching | `StudentDetail` | Complete (info card, empty card, "Teacher and class" pending) |
| A06 Add student — validation | `12706:3248` | Create a record | A04 Add | fields, branch, courses, Create | field errors | `StudentForm` | Equivalent (branch as chips; shared name validator wording) |
| A07 Link guardian — sheet | `12706:3290` | Choose guardian + relationship | A05 → linked | guardian picker, relationship chips, Link guardian | — | `_linkGuardian` bottom sheet | Complete (was a dialog) |
| A08 Staff | `12706:3323`, `12722:1687` | Staff list | Staff tab (admin only) → A11 | rows, Invite staff | empty, error | `StaffTab` | Complete (role line, then email) |
| A09 Invite staff | `12706:3407` | Create staff account | A08 → A10 | email, name, role, branches, Save invitation | validation | `InviteStaffForm` | Complete (email first; role as segments = Equivalent) |
| A10 Invitation saved, not sent | `12706:3451` | Honest result | A09 → Back to staff | Back to staff | pending card (decision 3) | `InvitationSavedScreen` | Complete (was a dialog) |
| A11 Disable account | `12706:3486` | Remove access | A08 row | Cancel, Disable | — | `StaffTab._manage` | Complete (copy aligned) |
| A12 Activity log | `12706:3559` | Audit trail | Home / More → back | none (read-only) | empty, error | `ActivityLogScreen` | Complete (was a list inside More) |
| A13 Academy setup | `12706:3588` | Open decisions | Home / More → A14 | Teaching structure | pending | `AcademySetupScreen` | Equivalent (shared PendingFeatureCard is tonal, Figma outlined) |
| A14 Teaching setup (layout) | `12706:3670` | Teachers, classes, schedules | A13 | none | layout preview | `TeachingSetupScreen` | Blocked (decision 5); rows have no chevrons so they do not look tappable |
| M01 Admin home 360×640 | `12708:3422` | Narrow layout | — | — | — | `_CountRow` flexes; 2× text test at 320 dp | Complete |

Additions not in Figma, kept because they are working features: Home
"Staff team" row, Student detail "Start an admission", More rows for
Notifications (shared G10 `12703:1810`) and Academy setup, branch-staff
variant of the Home tiles (New enquiries instead of Staff, because staff
records are admin-only).

## Functionality and backend

| Function | Class | Backend |
|---|---|---|
| Admin and branch-staff sign-in, session restore, expiry, disable, sign-out | Connected (local emulator) | Firebase Auth custom claims; session gate |
| Home counts, pipeline, branches | Connected | Firestore queries scoped by role/branch |
| Enquiries → admissions → status moves with notes | Connected | `createAdmission`, `updateAdmissionStatus` (ordered transitions, audited) |
| Students, guardians, link/unlink | Connected (synthetic records only) | `createStudent`, `createGuardian`, `linkGuardian`, `unlinkGuardian` |
| Staff invitation | Connected, **saved not sent** | `inviteStaff`; status `pending_delivery`; link shown only in debug emulator builds |
| Disable / re-enable | Connected | `setAccountDisabled` |
| Activity log | Connected, read-only | server-written `auditLogs`; rules: admin read, no client write |
| Notifications | Awaiting backend | none; designed empty state |
| Academy setup | Blocked by academy (decisions 1–5) | static list |
| Teaching setup | Blocked by academy (decision 5) | none |
| Admin two-step sign-in, invitation email | Blocked by academy (decision 3) | none |
| Real student/guardian records | Blocked by academy (decision 2) | server refuses non-test personal data |
| Preview Admin (debug `PREVIEW_AUTH`) | Preview only | `PreviewAcademyRepository`: every write refused "Preview mode: changes are not saved." |

## Security

- Every privileged write runs through `requireCaller` in
  `functions/index.js`: role from the ID-token claim, disabled check
  against Auth, branch check for staff, and for admins a sign-in within
  the last hour (`ADMIN_FRESH_SECONDS = 3600`). App Check is enforced
  outside the emulator. Firestore rules were not changed.
- The client shows G09 when the server answers `reauth-required`, then
  retries once; tested.
- Staff tab and Activity log are hidden from branch staff, and the staff
  query is not even made for them (tested); the rules refuse it anyway.
- Lists mask enquiry mobile numbers; the full number is only on the
  record's detail page.

## Not done, and why

- Sprint 8 desktop features (finance, revenue, RBAC editor, task board,
  exports, multi-branch compare): not approved for mobile (D24), and
  they depend on payments and data the academy has not provided.
- A13 outlined card style: changing the shared `PendingFeatureCard` would
  change every other role.
