# SaMaVeDa — complete screen inventory

Updated 2026-11-27 (Stage 1 blueprint). Figma file `9q3aLFM0XFYc8Di9fMVThU`.
Blueprint v2 frames are on page **SaMaVeDa Product Blueprint v2 (2026-11)**
(`12701:1542`); node ids below open the exact frame.

## Figma audit (what already existed)

| Page | Phone frames (≈402×874) | Notes |
|---|---|---|
| Guest | 35 | Source for the built guest app |
| guest prototype | 16 | Duplicates of Guest |
| final User flow screens | 144 + 36 desktop admin (1440 px) + 3 hub boards | Mostly duplicates of the role pages; Sprint 8 admin is desktop |
| Teacher Experience | 251 | Many sub-states and sheets |
| student prototype | 30 | Duplicated in final User flow screens |
| Student Experience — Product Blueprint | 209 | Membership, fees, attendance, certificates, settings, security, support |
| Parent Experience — Product Blueprint | 164 | Dashboard, child profile, progress, practice, fees, events, support |
| learning | 15 | Duplicated in final User flow screens |
| communication hub | 33 | Notifications centre and details |
| **Total** | **897 phone frames + 36 desktop frames** | Heavy duplication; much sample content conflicts with confirmed requirements (D13) |

Design system in Figma: 27 SaMaVeDa token variables, 10 SaMaVeDa paint
styles, 36 motion tokens, 6 AcademyOS components; the remaining ~80 pages
are a generic UI kit (HeroUI/Tailwind).

## Required product: 74 screens

Origin key: **Figma** = existing Figma frame used as designed · **New v2** =
designed in Blueprint v2 because Figma lacked it or its content was not
usable · **Flutter** = designed directly in the app (no Figma frame).
Design status: Designed (visual frame exists) · Designed-layout (full layout
with placeholders, data pending). Implementation: Built+device · Built+tests
· Not built.

> **Device terminology (corrected 2026-11-27).** "Built+device" means checked
> on the **Pixel 8 Android emulator (AVD)**. No screen has been tested on a
> physical Pixel 8 yet; see `docs/qa/mobile-visual-review.md` (finding D-1
> blocks it).

States key: L loading · E empty · X error/offline · R restricted · P pending
· S success · V validation.

### Global / shared (10, all New v2)

| ID | Screen | Nav location | Purpose | Figma | Layout & components | Interactions | States | Backend | Academy decision | Design | Impl. |
|---|---|---|---|---|---|---|---|---|---|---|---|
| G01 | Sign-in chooser | Journey › Sign in | Choose parent or staff sign-in | `12703:1564` | Back, title, 2× NavRow, student note | Pick account type | — | — | 4 (student note) | Designed | Built+device |
| G02 | Phone number | G01 › Parent | Enter mobile number | `12703:1606` | Field (focus), Pill pinned bottom | Send code | V, X | Phone Auth | 1 (real SMS) | Designed | Built+device |
| G03 | Verify code | G02 | Enter OTP | `12703:1626` | Field (error), resend timer, Pill | Verify, resend | V, X, L | Phone Auth, `claimGuardianAccess` | 1 | Designed | Built+device |
| G04 | Staff sign-in | G01 › Staff | Email + password | `12703:1647` | 2 Fields, reset link, Pill | Sign in, reset password | V, X | Email Auth | 3 (2-step) | Designed | Built+device |
| G05 | Not linked | SessionGate | Number not on an academy record | `12703:1673` | EmptyState centred | Sign out | — | `claimGuardianAccess` | — | Designed | Built+device |
| G06 | Account disabled | SessionGate | Access removed | `12703:1691` | EmptyState | OK → guest | — | rules marker | — | Designed | Built+device |
| G07 | Session expired | SessionGate | Token rejected | `12703:1709` | EmptyState | Sign in again | — | Auth | — | Designed | Built+device |
| G08 | Offline / error | Any data screen | Network or load failure | `12703:1727` | EmptyState | Try again | X | — | — | Designed | Built+tests (`AsyncContent`) |
| G09 | Confirm password | Any admin write | Fresh sign-in for admin actions | `12703:1745` | Dialog over scrim | Confirm, Cancel | V, X | `requireCaller(fresh)` | — | Designed | Built+tests |
| G10 | Notifications | Bell / More | Notification list | `12703:1810` | EmptyState + PendingCard | — | E, P | none | 1 | Designed | Built (`notifications_screen.dart`; Teacher More; tests, emulator) |

### Guest (22)

Built screens follow the existing Figma frames (`docs/design-inventory.md`).

| ID | Screen | Nav | Figma | Origin | States | Backend | Design | Impl. |
|---|---|---|---|---|---|---|---|---|
| B01 | Splash | Launch | 12652:20627 | Figma | L | — | Designed | Built+device |
| B02 | Onboarding (3 pages) | First run | 12652:20650/20676/20702 | Figma | — | local prefs | Designed | Built+device |
| B03 | Guest Home | Home tab | 12652:20730 | Figma | — | bundled | Designed | Built+device (redesigned 2026-11-27: Figma `12713:1543`; phone + emulator) |
| B04 | Course directory (+ no results) | Courses tab | 12652:20822, 20982 | Figma | E | bundled | Designed | Built+device |
| B05 | Course detail | Courses › course | 12652:20904/21028/21099 | Figma | P (draft copy) | bundled | Designed | Built+device |
| B06 | Branches | Courses › Our branches | 12652:21372 | Figma | — | bundled | Designed | Built+device |
| B07 | Branch detail | Branches › branch | 12652:21451 | Figma | P (address/phone/hours gated) | bundled | Designed | Built+device |
| B08 | Events | Events tab | 12110:63794 | Figma | E, L, X | bundled | Designed | Built+device |
| B09 | Event detail | Events › event | 12652:21607 | Figma | — | bundled | Designed | Built+device |
| B10 | Community (public) | Community tab | 12652:21543 | Figma | R (student/alumni groups) | bundled | Designed | Built+device |
| B11 | About | Journey › About | 12652:21727 | Figma | P | bundled | Designed | Built+device |
| B12 | My Journey | Journey tab | 12652:22343 | Figma | — | — | Designed | Built+device |
| B13 | Locked Learning / Schedule | Journey › locked | 12652:22404/22459 | Figma | R | — | Designed | Built+device |
| B14 | Book demo — class | Any CTA | 12652:22023 | Figma | V | — | Designed | Built+device |
| B15 | Book demo — your details | B14 | — | Flutter | V | — | Designed (Flutter) | Built+device |
| B16 | Book demo — review | B15 | 12652:22267 | Figma | L, X | — | Designed | Built+device |
| B17 | Booking result (reference) | B16 | 12652:22100 | Figma | S, X | `submitDemoRequest` | Designed | Built+device |
| B18 | Loading / empty patterns | All | 12205:12921, 12652:22589 | Figma | L, E | — | Designed | Built+device |
| GU01 | Privacy and terms | Journey, Account | `12703:1846` | New v2 | P | — | 2 | Designed | Built+device (P1) |
| GU02 | Contact the academy | About | `12703:1866` | New v2 | P | — | content | Designed | Not built |
| GU03 | Our gurus | Home, About | `12703:1906` | New v2 | P | — | content | Designed | Built: unavailable state (Figma `12717:1543`; tests, emulator) |
| GU04 | Course questions | Course detail | `12703:1930` | New v2 | P | — | content | Designed | Not built |

Held, not designed (and why): Veena course (not approved), gallery (no
approved photos), testimonials (no consent), enrolment preview (shows fees),
event registration success (rules undefined), booking manage/WhatsApp
(number unverified, no lookup backend).

### Parent / Guardian (9)

| ID | Screen | Nav | Purpose | Figma | Layout & components | Interactions | States | Backend | Decision | Design | Impl. |
|---|---|---|---|---|---|---|---|---|---|---|---|
| P01 | My Family | Family tab | See linked children | `12704:1808` (ref: Parent Dashboard 12119:63288) | Title, TestBanner, PersonRow per child | Open child | L, E, X | `students` (own) | — | Designed | Built (redesigned 2026-11-27: Figma `12713:1732`; emulator verified) |
| P02 | My Family — none linked | Family tab | Explain the wait | `12704:1872` | EmptyState | — | E | — | — | Designed | Built+device |
| P03 | Child profile — classes | P01 › child | Branch, courses, schedule | `12704:1927` (ref 12119:63356) | Back, title, NavRows, PendingCard | Open branch/course | P | `students` | 5 | Designed | Built+device |
| P04 | Child profile — growth, practice, consent | P03 scroll | Growth names, practice, consent status | `12704:1988` | Growth card, PendingCards | — | E, P, X | `guardianLinks` (own) | 2, 5 | Designed | Built+device |
| P05 | Family Engagement Hub | Hub tab | Messages with academy | `12704:2050` | EmptyState with action | Open Discover | P | none | 2, 5 | Designed | Built+device |
| P06 | Discover | Discover tab | Public content | `12704:2102` | NavRows | Open public screens | — | bundled | — | Designed | Built+device |
| P07 | Account | Account tab | Identity, privacy, help, sign out | `12704:2211` | Card, NavRows, outlined Pill | Privacy, branches, sign out | — | session | — | Designed | Built+device |
| P08 | Sign out — confirm | P07 | Prevent accidental sign-out | `12704:2290` | Dialog | Cancel / Sign out | — | Auth | — | Designed | Built+device |
| P09 | Consent (layout) | P04 › consent | Future consent form | `12704:2341` | PendingCard, preview card, disabled Field, disabled Pill | none until approved | P | `recordGuardianConsent` (refuses) | 2 | Designed-layout | Built (`ConsentLayoutScreen`, opens from "Not requested yet"; button disabled; tests) |

### Student (7) — blocked on student accounts (decision 4)

| ID | Screen | Nav | Purpose | Figma | Layout & components | States | Backend | Decision | Design | Impl. |
|---|---|---|---|---|---|---|---|---|---|---|
| S00 | Student space — current | SessionGate | What a student claim sees today | `12704:2378` | EmptyState | P | — | 4 | Designed | Built (placeholder) |
| S01 | Today | Today tab | Next class, practice due, latest news | `12704:2397` (ref 12105:72060) | HeroCard, PendingCard, NavRow | L, P | schedules, practice | 4, 5 | Designed-layout | Built in preview (Figma `12713:1644`; emulator verified) |
| S02 | Practice | Practice tab | Practice set by teacher | `12704:2489` | EmptyState | L, E, X | practice model | 4, 5 | Designed | Not built |
| S03 | Practice detail | S02 › item | Teacher note, recording, feedback | `12704:2551` | Card, PendingCard, NavRow | L, P, S | practice + storage | 1, 4, 5 | Designed-layout | Not built |
| S04 | Musical Growth | Growth tab | Six dimensions, observations | `12704:2599` | Growth card, note | E | observations | 4, 5 | Designed | Not built |
| S05 | Discover | Discover tab | Latest first, student community | `12704:2671` | NavRows | L, R | bundled + student audience | 4 | Designed | Not built |
| S06 | Me | Me tab | Profile, schedule, certificates, privacy, sign out | `12704:2797` | PendingCards, NavRow, Pill | P | profile | 4 | Designed | Not built |

### Teacher / Guru (12) — blocked on teaching structure (decision 5)

> **Superseded 2026-11-28 (D79).** The Teacher app now implements the Figma page "Teacher Experience" (`12252:6970`) instead of these v2 frames. Status of all 251 frames: `teacher-experience-reconciliation.md`. The rows below are kept for history.

| ID | Screen (confirmed module) | Nav | Purpose | Figma | Layout & components | Interactions | States | Backend | Design | Impl. |
|---|---|---|---|---|---|---|---|---|---|---|
| T01 | Teacher Dashboard | Today tab | Today's work | `12705:2423` (ref 12129:77953) | HeroCard, PendingCards, NavRow | Open notices | L, E, P | assignments, schedules | Designed-layout | Built in pending state (Figma `12714:1542`; emulator verified) |
| T02 | Calendar & Schedule | Calendar tab | Week of classes | `12705:2528` | Day strip, EmptyState | Pick day, open class | L, E | schedules | Designed | Built (real current week, selectable day, empty; tests, emulator) |
| T03 | Live Teaching Workspace | T02 › class | Run sheet in the room (not video) | `12705:2614` | Run-sheet card, notes Field, 2 small pills | Mark attendance, set practice, save notes | P, S, X | classes, lesson segments | Designed-layout | Not built |
| T04 | Smart Attendance | T03 | One-pass attendance | `12705:2651` | Pending, student rows + Chip, Pill | Toggle status, save | P, S, X, offline | attendance model | Designed-layout | Not built |
| T05 | Students Management | Students tab | Assigned students | `12705:2699` | Search Field, EmptyState | Search, open student | L, E, X | `teacherUids` | Designed | Built (search + empty state; tests, emulator) |
| T06 | Student Profile Workspace | T05 › student | Growth, practice, family contact | `12705:2769` | Growth card, NavRows | Add observation, history, message | L, P | observations, practice | Designed-layout | Not built |
| T07 | Practice Management | T03, T06 | Set practice | `12705:2832` | 4 Fields, disabled Pill | Fill, set | V, P, S | practice model | Designed-layout | Not built |
| T08 | Practice Review & Coaching | T01, T06 | Review a submission | `12705:2879` | PendingCard (recording), feedback Field, Pill | Send feedback | P, S, X | practice + storage | Designed-layout | Not built |
| T09 | Musical Growth & Assessment | T06 | Write observations | `12705:2928` | PendingCard (no scale), Fields per dimension, Pill | Save | V, S, X | observation model | Designed-layout | Not built |
| T10 | Family Engagement Hub (teacher) | Families tab | Message families | `12705:2973` | EmptyState, PendingCard | — | E, P | messaging | Designed | Built (tests, emulator) |
| T11 | Academy Intelligence Center | More › Insights | Patterns from own classes | `12705:3049` | 3 PendingCards | — | P | aggregates | Designed | Built (`TeacherInsightsScreen`; tests) |
| T12 | More (Global System Experience) | More tab | Profile, insights, notifications, Discover, privacy, sign out | `12705:3106` | Card, NavRows, Pill | Navigate, sign out | — | session | Designed | Built (tests, emulator) |

### Admin / Owner — mobile (14)

| ID | Screen | Nav | Purpose | Figma | Layout & components | Interactions | States | Backend | Decision | Design | Impl. |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A01 | Admin home | Home tab | Counts and shortcuts | `12706:2861` (ref desktop 12135:80340) | TestBanner, 4 StatTiles, NavRows | Open setup, log | L, X | counts from queries | — | Designed | Built (redesigned 2026-11-27: Figma `12714:1643`; emulator verified) |
| A02 | Admissions | Admissions tab | Enquiries and admissions | `12706:2961` | Chips (filter), PersonRows | Filter, open | L, E, X | `demoRequests`, `admissions` | — | Designed | Built+device (redesigned 2026-11-27: Figma `12722:1543`; emulator) |
| A03 | Admission detail | A02 › item | Status and next steps | `12706:3038` | InfoRows, NavRows (moves) | Move status (note for Close) | V, X, S | `updateAdmissionStatus` | — | Designed | Built+device |
| A04 | People — students | People tab | Students list | `12706:3102` | Chips, search, PersonRows, Pill | Search, add | L, E, X | `students` | — | Designed | Built+device |
| A05 | Student detail | A04 › student | Record, guardians, teaching | `12706:3195` | InfoRows, EmptyState, PendingCard | Link guardian | E, P | `linkGuardian` | 5 | Designed | Built (info card, empty card, teaching pending; D81 tests) |
| A06 | Add student | A04 › Add | Create record | `12706:3248` | Fields, course chips, TestBanner, Pill | Save | V, X, S | `createStudent` | 2 | Designed | Built+device |
| A07 | Link guardian (sheet) | A05 | Choose guardian + relationship | `12706:3290` | Bottom sheet, Field, chips, Pill | Link | V, X, S | `linkGuardian` | — | Designed | Built as bottom sheet (D81, tests) |
| A08 | Staff | Staff tab (admin) | Staff list | `12706:3323` | PersonRows, Pill | Invite, open | L, E, X | `users` | — | Designed | Built+device |
| A09 | Invite staff | A08 › Invite | Create staff account | `12706:3407` | Fields, role/branch chips, Pill | Save invitation | V, X | `inviteStaff` | 3 | Designed | Built+device |
| A10 | Invitation saved, not sent | A09 result | Honest result | `12706:3451` | EmptyState, PendingCard | Back to staff | S, P | `pending_delivery` | 3 | Designed | Built+tests |
| A11 | Disable account | A08/People | Remove access | `12706:3486` | Destructive Dialog | Cancel / Disable | X, S | `setAccountDisabled` | — | Designed | Built (Figma copy, D81 tests) |
| A12 | Activity log | More / Home | Audit trail | `12706:3559` | InfoRows card | Scroll | L, E, X | `auditLogs` | — | Designed | Built as own screen (D81, tests) |
| A13 | Academy setup | Home | Open academy decisions | `12706:3588` | 5 PendingCards | — | P | static | 1–5 | Designed | Built (`admin_setup.dart`, from Admin Home; tests) |
| A14 | Teaching setup (layout) | A13 | Teachers, classes, schedules | `12706:3670` | PendingCard, NavRows | — | P | none | 5 | Designed-layout | Built (layout preview, rows not actionable; tests) |

## Totals

| Role | Screens | Figma (existing, used) | New v2 | Flutter-only |
|---|---|---|---|---|
| Global / shared | 10 | 0 | 10 | 0 |
| Guest | 22 | 17 | 4 | 1 |
| Parent / Guardian | 9 | 0 | 9 | 0 |
| Student | 7 | 0 | 7 | 0 |
| Teacher / Guru | 12 | 0 | 12 | 0 |
| Admin / Owner | 14 | 0 | 14 | 0 |
| **Total** | **74** | **17** | **56** | **1** |

### Mobile-standard and review-correction frames (7, New v2)

Not separate product screens: they specify responsive, keyboard, text-scale,
loading and offline behaviour, and the corrections from the device review.

| ID | Frame | Figma | Fixes |
|---|---|---|---|
| M01 | Admin home at 360×640, flexing grid | `12708:3422` | V-1, V-2 |
| M02 | Phone number, keyboard open | `12708:3495` | V-16 pattern |
| M03 | Bottom nav at large text | `12708:3518` | V-3 |
| M04 | My Family loading skeleton | `12708:3576` | V-15 |
| M05 | Admissions enquiry row corrected | `12708:3624` | V-11, V-12 |
| M06 | Offline, still signed in | `12708:3704` | D-2 |
| M07 | Session expired, aligned | `12708:3769` | V-14 |

## Status summary

| Category | Count | Screens |
|---|---|---|
| Existing Figma screens used | 17 | B01–B14, B16–B18 |
| New screens designed (visual frames in Figma) | 56 | G01–G10, GU01–GU04, P01–P09, S00–S06, T01–T12, A01–A14 |
| Plus mobile-standard frames | 7 | M01–M07 |
| Completed visual designs (all of the above + B15 in Flutter) | 74 screens + 7 standard frames | — |
| Designed, not implemented | 31 | G10, GU02–GU04, P09, S01–S06, T01–T12, A13, A14, plus refinements listed in the review |
| Implemented, not visually reviewed against v2 | 0 | All implemented screens were captured on the emulator in this or earlier reviews |
| Checked on the Pixel 8 emulator (AVD) | 43 | Guest B01–B18, G01–G08, GU01, P01–P08, A01–A12 (A07 as dialog) |
| Tested on a physical Pixel 8 | 0 | Blocked: phone not connected; finding D-1 |
| Verified only by automated tests | G09 re-auth, A10 production invitation state, 2× text and 320 dp layouts | — |
| Blocked by backend work | G10, S03, T03–T04, T07–T09, T10, T11, P05 (threads) | see `backend-dependency-map.md` |
| Blocked by academy decisions | P09 (2), S00–S06 (4), T01–T12 and A14 (5), A10 email (3), everything live (1) | see `docs/academy-decisions.md` |

Older Figma role frames informed layout (references above) but their
content could not be used as-is (D13), so the role screens count as New v2.
Deferred features are listed in `backend-dependency-map.md`.

## Guest screens (2026-11-27)

The Guest rows here are superseded by the per-screen table in `docs/product/guest-journey-audit.md` §7 (Figma, Flutter file, backend, actions, states, test and phone status). Keep Guest status there.

Added 2026-11-27 (evening): Your Booking (`your_request_screen.dart`, Figma `12732:1735`) and the WhatsApp share sheet (`whatsapp_sheet.dart`, `12732:1779`). The booking step 1 date and time preference is in `12732:1543`. Details are in guest-journey-audit §8–10.

## Student and shared entry (2026-11-27)

Full mapping: `docs/product/student-experience-audit.md`.

| Screen | File | Status |
|---|---|---|
| Welcome | `lib/features/identity/presentation/welcome_screen.dart` | Built (first run) |
| Sign in or Activate: choose role | `sign_in_screens.dart` › `SignInScreen` (`EntryMode`) | Built |
| Student access (pending activation) | `sign_in_screens.dart` › `StudentAccessScreen` | Built; preview button in debug only |
| Activation guides (parent, teacher, admin) | `sign_in_screens.dart` › `ActivationGuideScreen` | Built |
| Teacher sign-in, Admin sign-in | `StaffSignInScreen(title:)` | Built (existing auth) |
| Student Home | `lib/features/student/presentation/student_home.dart` | Built |
| Learning, Practice, Musical Growth, Growth area | `student_tabs.dart` | Built (timer local; rest pending or empty) |
| Discover, Schedule, Attendance, Notifications, Personal information, Membership and fees, Certificates and achievements, Downloads, Settings, Help and support | `student_pages.dart` | Built as honest empty or pending states |
| Practice log (data) | `lib/features/student/data/practice_log.dart` | On the phone only |

## Full-application audit (2026-11-28)

Built from Blueprint v2 this round: G10, P09, T02, T05, T10, T11, T12, A13,
A14 (D78). Still not built, and why:

| ID | Screen | Why not |
|---|---|---|
| T03, T04, T06–T09 | Live Teaching Workspace, Smart Attendance, Student Profile Workspace, Practice Management, Practice Review, Growth & Assessment | Reached only from an assigned class or student; none can exist until teaching structure (decision 5) and the attendance, practice and observation models exist. Their entry points show designed empty states instead of dead links. |
| GU04 | Course questions | Answers not approved (content). |
| S00–S06 rows above | Superseded by the 209-frame Student blueprint (`student-experience-audit.md`). |

The Welcome screen row in "Student and shared entry" is superseded by D77/D78:
Login now carries Sign in, Guest and Activate your account.
Status of every screen: `application-functionality-status.md`. Navigation:
`complete-navigation-map.md`.

## Parent Experience (2026-11-30, D80)

The Parent Product Blueprint page holds **167** frames (the 164 above counted an earlier version). Totals: 34 implemented, 12 equivalent, 3 duplicate, 12 need approval, 106 blocked, 0 missing. Per-frame list with node IDs: `parent-experience-reconciliation.md`. Flutter: `lib/features/guardian/blueprint/` (`parent_data.dart`, `pp_shell.dart`, `pp_home.dart`, `pp_child.dart`, `pp_learning.dart`, `pp_schedule.dart`, `pp_comms.dart`); entry `guardian/presentation/guardian_home.dart`. The Family/Hub/Discover/Account screens (D4) are replaced; the P09 consent layout is kept.

## Admin portal (2026-12-01, D81)

20 mobile Admin frames reviewed against Flutter renders; full table with
node IDs in `admin-experience-reconciliation.md`. Complete 14, equivalent
3 (A06, A09 role control, A13 card style), blocked 1 (A14, decision 5),
reference-only desktop frames 37 (Sprint 8, D24). New in this round:
`ActivityLogScreen`, `EnquiryDetail`, `InvitationSavedScreen`, A07 sheet,
A05 detail cards, A03 "Move to" rows.
