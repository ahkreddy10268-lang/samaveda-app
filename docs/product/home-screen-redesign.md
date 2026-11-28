# Five-role Home redesign

Status as of 2026-11-27, branch `feature/guest-home-integration` (uncommitted).
Figma: page **SaMaVeDa — Five Role Home Redesign** (`12713:1542`) in file
`9q3aLFM0XFYc8Di9fMVThU`. Decisions: D39–D42 in `design-decisions.md`.

## 1. Why the Homes felt empty

| Role | What the code did before |
|---|---|
| Guest | Hero plus one Featured Courses carousel. "Why choose" and faculty render only verified content, and none is verified, so nothing else showed. |
| Student | No Home. The session gate showed a "Your student space is being prepared" status card. |
| Parent | One page: title, child cards, and the Hub/Discover/Account tabs. No overview or updates, and no explanation of what is still pending. |
| Teacher | No Home. The same "being prepared" status card. |
| Admin | Four counts and four quick-action rows. No pipeline, recent activity, branch view or sense of what needed attention. |

## 2. Section order per role

Each Home has one maroon hero (D15), and the hero holds something different for each role.

**Guest — discover the academy** (`guest_home_screen.dart`)
1. Image hero with the supplied logo, "Where Tradition Meets Excellence" and the gold "Book a Free Demo Class".
2. Intro: "Vocal, Violin and Keyboard, across five Hyderabad branches." (verified facts only).
3. Featured Courses carousel.
4. "Why choose" and faculty, shown only when verified (still hidden).
5. "Begin with a free demo": the three real booking steps (Class, Details, Review) and the CTA.
6. "Our five branches": tappable branch pills that open the branch pages, plus View all.
7. "Discover more": Academy events and Community news.
8. Closing maroon band with the CTA, then the footer.

**Student — personal learning space** (`student/presentation/student_home.dart`, tabs Today, Practice, Growth, Discover, Me)
1. "Namaste" and the weekday.
2. "Latest from the academy" first (D22): Announcements and Events.
3. Hero "[Course] at [Branch]" with a gold layout-preview note.
4. Practice (pending card).
5. Musical Growth: the six dimensions, each "No observations yet".
6. Discover the academy.

**Parent — family dashboard** (`guardian/presentation/guardian_home.dart`, tabs unchanged)
1. "My Family" and "Namaste. Your children at SaMaVeDa."
2. Test-records notice when records are synthetic.
3. Hero "Your family at SaMaVeDa": number of children linked, their branches, and course tags.
4. Child cards: name, branch, courses and a consent tag from the guardian's own link.
5. Academy updates: Announcements, and the Family Engagement Hub (switches to the Hub tab).
6. Musical Growth and practice (pending card).
7. Waiting on the academy: consent (pending card).
8. Visit a branch.

No children linked: a hero explaining that the academy links children at admission, then "While you wait": courses, announcements and branches.

**Teacher — teaching workspace** (`teacher/presentation/teacher_home.dart`, tabs Today, Calendar, Students, Families, More)
1. "Pranam", with "Teacher" and the assigned branches.
2. Hero "Teaching assignments not configured yet", with tags for what will open: Schedule, Students, Attendance, Practice reviews.
3. Today's schedule: [bracketed] layout preview, announced as a preview.
4. Today's work: Attendance to mark, Practice to review (pending cards).
5. Student Musical Growth: the six dimension tags.
6. Quick links: Family Engagement Hub, Calendar & Schedule, Academy notices.

The Calendar, Students and Families tabs show pending cards using the confirmed module names (D23, D25). More holds Discover links, privacy and sign-out.

**Admin — operations centre** (`admin/presentation/admin_shell.dart`, Home tab)
1. "Academy Overview" with the role's scope.
2. Synthetic-data banner.
3. Hero "New enquiries waiting" or "Admissions", with the count in the body line (D40) and Review enquiries.
4. Live overview: the four existing counts.
5. Admission pipeline: count per status.
6. Recent enquiries: up to three, names only (D30).
7. Branches: students per branch in scope.
8. Quick actions: Add student, Add guardian, Invite staff, Staff team with its count, Activity log.
9. Waiting on the academy: Academy setup.

## 3. Reusable components

| Component | File | Figma equivalent |
|---|---|---|
| `HomeGreeting`, `HomeHeroCard`, `HeroActionButton`, `HomeSection`, `LayoutPreviewNote`, `HomeTag`, `MusicalGrowthCard`, `HomeScroll` | `lib/core/widgets/home_widgets.dart` | `bp/HeroCard`, `bp/SectionHeader`, `bp/Chip`, `bp/GrowthRow` |
| `RoleShell` (tabs, Back returns to the first tab) | `lib/core/widgets/role_shell.dart` | `bp/NavItem` bar |
| `DiscoverTab` (shared by Parent and Student) | `lib/features/discover/discover_tab.dart` | — |
| `AccountTab` (Parent Account, Student Me, Teacher More) | `lib/features/identity/presentation/account_tab.dart` | — |

`PrivacyTermsScreen` moved to `identity/presentation/`. The Musical Growth list now lives once, in `home_widgets.dart`.

## 4. Data sources

| Shown | Source |
|---|---|
| Courses, branch names, booking steps | Bundled verified catalogues and the booking flow |
| Parent children, consent tag | `childrenOf(guardianId)` and `linksOfGuardian(guardianId)`, the guardian's own records only |
| Admin counts, pipeline, recent enquiries, branch counts, staff count | Existing `students`, `guardians`, `admissions`, `enquiries` and `staff` queries, scoped by role |
| Student and Teacher | Nothing is read. Greeting, weekday and the session's branches only. |

Nothing shows fees, revenue, attendance, scores, progress percentages or invented people. Preview mode uses `PreviewAcademyRepository`: synthetic and read-only. While testing I found that it returned an unmodifiable list to a screen that sorts it, and I fixed that.

## 5. Unavailable features and what they wait for

| Feature | Waits for |
|---|---|
| Schedules, attendance, Live Teaching Workspace | Class schedules (academy decision 5) |
| Practice, Musical Growth observations, teacher's students | Teacher assignments (decision 5) |
| Family Engagement Hub messages | Assignments and the Hub backend |
| Consent capture | Approved consent wording (decision 2) |
| Real student sign-in | Decision 4; Student Home is reachable only in preview today |
| Branch photos and details, faculty, "Why choose" | Owner-verified content |

## 6. Figma frames

All on page `12713:1542`, 412 pt wide, bound to the "Saamaveda Design Tokens" variables:
- Guest Home: `12713:1543`
- Student Home: `12713:1644`
- Parent Home: `12713:1732`
- Teacher Home: `12714:1542`
- Admin Home: `12714:1643`

Limitations of the frames:
- They are built from token-bound primitives, not instances of the `bp/*` components.
- Icons are placeholders; the app uses Material outlined icons.
- Images are slots, and the logo is a gold placeholder box.

## 7. Testing and device review

- `flutter analyze`: no issues.
- `flutter test`: 213 passed, including the new `test/features/role_homes_test.dart`:
  - Student: Discover comes first; no scores.
  - Teacher: no invented classes; the Hub link switches tab.
  - Admin: hero, pipeline and branches come from records.
  - Student and Teacher: no overflow at 320 dp with 2× text.
- The Guest goldens were regenerated on purpose.
- `tool/verify_preview_isolation.sh` passes. The debug preview build contains the preview code; both release builds (with and without `PREVIEW_AUTH`) contain none. The Android release build succeeds.
- **Physical phone** (Redmi 22101316UP, Android 14): the preview APK installed and launched. Only the Guest Home above the fold was captured (`docs/qa/home-redesign-screens/phone_redmi_guest_home.png`). MIUI blocks adb taps and swipes unless "USB debugging (Security settings)" is on, so sign-in and scrolling were not driven on the phone.
- **Emulator** (Android 16 AVD, not the phone): every Home was signed into through preview and scrolled. Captures are the `emulator_*_home.png` files in the same folder.
- **Fixed during review:**
  - Branch pills stretched to full width.
  - Hero titles started with a Cormorant numeral (D40).
  - A discovery row duplicated a tab label (D42).
  - The preview repository crashed the People tab.

## 8. Remaining issues

- Phone review of Student, Parent, Teacher and Admin, including large text and offline, still needs "USB debugging (Security settings)" turned on, or a manual pass on the handset.
- The Figma frames should be refactored to use `bp/*` instances.
- The Admin pipeline labels use the small tracked label style, and "Demo scheduled" wraps to two lines.
- Firestore streams are re-subscribed when a Home rebuilds. That is acceptable at current sizes; revisit when real data volumes exist.
