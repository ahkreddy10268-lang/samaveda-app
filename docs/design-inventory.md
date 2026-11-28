# SaMaVeDa — Figma ↔ Flutter inventory

Figma file `9q3aLFM0XFYc8Di9fMVThU`. Node ids are `page › section › frame`.
Status: **Built** (in app) · **Draft-only** (content shown only with
`--dart-define=CONTENT_REVIEW=true`) · **Held** (deliberately not built,
reason given) · **Next** (role batches).

## Guest (page `Guest` 12215:14251 unless noted)

| Figma frame | Node | Flutter | Status |
|---|---|---|---|
| screen-splash | 12652:20627 | `features/onboarding/presentation/splash_screen.dart` | Built |
| screen-onboarding-1…3 | 12652:20650 / 20676 / 20702 | `features/onboarding/presentation/onboarding_screen.dart` | Built (body copy draft-only) |
| screen-guest-home | 12652:20730 | `features/guest_home/presentation/guest_home_screen.dart` | Built |
| screen-courses-listing | 12652:20822 | `features/courses/presentation/courses_screen.dart` | Built (marketing copy draft-only) |
| screen-course-detail (+ -violin, -keyboard) | 12652:20904 / 21028 / 21099 | `features/courses/presentation/course_detail_screen.dart` | Built (curriculum draft-only) |
| screen-course-detail-veena | 12652:21170 | — | Held: Veena is not an approved course |
| screen-search-no-results | 12652:20982 | `courses_screen.dart` (`_NoResults`) | Built |
| screen-faculty, -faculty-profile | 12652:21241 / 21304 | — | Held: faculty identities unverified |
| screen-branch-listing, -branch-detail | 12652:21372 / 21451 | `features/branches/presentation/` | Built (address/phone/hours gated) |
| screen-gallery | 12652:21501 | — | Held: no approved photos |
| screen-community | 12652:21543 | `features/community/presentation/community_screen.dart` | Built (samples draft-only) |
| screen-event-detail | 12652:21607 | `features/events/presentation/event_detail_screen.dart` | Built (samples draft-only) |
| screen-event-registration-success | 12652:21685 | — | Held: registration rules undefined |
| screen-events (`final User flow screens`) | 12110:63794 | `features/events/presentation/events_screen.dart` | Built |
| Empty States (`final User flow screens`) | 12205:12921 | `core/widgets/brand_page.dart` (`BrandEmptyState`) | Built |
| screen-about-academy | 12652:21727 | `features/about/presentation/about_screen.dart` | Built (story/stats/awards draft-only) |
| screen-testimonials | 12652:21776 | — | Held: no consented testimonials |
| screen-contact-academy | 12652:21834 | `about_content.dart` (draft fields) | Draft-only: phone/email conflict with branch data |
| screen-course-faq | 12652:21903 | — | Held: answers unverified |
| screen-privacy-terms | 12652:21976 | — | Held: legal text must come from the academy |
| screen-demo-booking, -booking-review | 12652:22023 / 22267 | `features/booking/presentation/` | Built (no dates; preview until backend) |
| screen-booking-success, -booking-manage, -whatsapp-confirmation | 12652:22100 / 22163 / 22223 | `booking_result_screen.dart` (result only) | Partly held: needs backend, WhatsApp number |
| screen-my-journey | 12652:22343 | `features/guest/screens/my_journey_screen.dart` | Built |
| screen-locked-learning, -locked-schedule | 12652:22404 / 22459 | `features/guest/screens/locked_feature_screen.dart` | Built (feature promises draft-only) |
| screen-enrollment-preview | 12652:22490 | — | Held: shows fees (guests must never see fees) |
| screen-loading, screen-404 | 12652:22589 / 22624 | `core/widgets/async_content.dart` | Loading built; 404 not needed (no deep links) |
| (no design) Your Details booking step | — | `booking_details_screen.dart` | Built, new screen in booking style |
| (no design) Our Branches entry card | — | `courses_screen.dart` (`_BranchesEntry`) | Built, proposed addition |

Not in Figma at all: login, registration, OTP, language selection.
Demo booking confirmation now shows a server-made reference (`SMV-XXXXXX`).
QA evidence: `docs/qa/backend-foundation-qa.md`.

## Identity and Admin (no Figma screens; built from the shared design system)

| Screen | Flutter | Status |
|---|---|---|
| Sign-in chooser (parent / staff) | `identity/presentation/sign_in_screens.dart` | Built, verified on Pixel 8 (emulator backend) |
| Parent phone + OTP | `sign_in_screens.dart` (`PhoneSignInScreen`) | Built, verified |
| Staff email sign-in, set/reset password | `sign_in_screens.dart` (`StaffSignInScreen`) | Built, verified |
| Not linked / disabled / expired states | `session_gate.dart` (`AccountStatusScreen`) | Built, all three verified on Pixel 8 (QA closure) |
| Family shell: My Family, Child profile, Hub, Discover, Account | `guardian/presentation/` | Built, verified on Pixel 8 (batch P1, `docs/qa/guardian-batch-qa.md`); Hub, practice, schedule and consent capture are pending states |
| Admin shell: Home, Admissions, People, Staff, More | `admin/presentation/admin_*.dart` | Built, verified (uses Figma admin tab-bar 12125:197); enquiries and admissions show the booking reference |
| Invite staff: pending-delivery state | `admin_staff.dart` | Built; production state widget-tested only (emulator build shows the test link) |
| Teacher, student homes | `teacher/presentation/teacher_home.dart`, `student/presentation/student_home.dart` | Built with pending states (no class or assignment data yet); see `docs/product/home-screen-redesign.md` |

## Other roles (to map in their batches)

`final User flow screens` 12103:6492 (discover, profile, attendance,
certificates, achievements, notifications, child-profile, assignments) ·
`student prototype` 12232:5162 · `Student Experience — Product Blueprint`
12475:10987 · `Parent Experience - Product Blueprint` 12578:15489 ·
`Teacher Experience` 12252:6970 · `learning` 12259:63257 ·
`communication hub` 12282:67953. Admin: only the admin tab-bar component
(`role=admin, activeTab=…`, 12125:197); no admin screens exist.

## Blocking decisions (owner)

1. Real Firebase project (Blaze for Functions), `flutterfire configure`,
   App Check providers. Everything currently runs on local emulators only.
2. Privacy policy, terms, guardian consent wording and data retention; until
   then only synthetic records (server-enforced) and consent capture is refused.
3. Invitation email delivery (staff) and admin MFA (Identity Platform).
4. Age at which a student may sign in independently.
5. Teacher-to-student assignment and class/batch data.
6. Verified content: addresses, phones, hours, per-branch courses, course
   copy, events, testimonials (with consent), faculty, About facts.
7. Image approval and provenance (all current photos are Figma/AI).
8. Event registration and demo scheduling rules.

## 2026-11-27 — Complete Guest pass

- New Figma frames on `12717:1542`: Guest Home as built (`12727:1542`), My Journey (`12727:1696`). Earlier in the day: Courses, Course detail, Events, Community, About, Event detail, Admin ×3.
- Shared: `HomeHeroCard`, `HomeTonalButton`, `HomeCard`, `HomeIconTile`, `SummaryStrip`, `RecordTile` (initial and tags).

## Guest restoration status (2026-11-28)

Guest page `12215:14251`: 35 frames in sections 01–10.

- **Built to the frame or with honest pending content:** 32 (the faculty screens show an honest unavailable state).
- **Blocked:** 3 (Veena course, event registration success, and enrollment preview, which shows a fee).

Full table: `docs/product/guest-journey-audit.md`.
