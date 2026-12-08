# SaMaVeDa — design decision record

Decisions made by the design/development side. Academy policy decisions are
in `docs/academy-decisions.md` and are never made here. Earlier owner
decisions are recorded in `lib/core/theme/` and `docs/design-inventory.md`.

Figma blueprint page: **SaMaVeDa Product Blueprint v2 (2026-11)** (page id
`12701:1542`) in file `9q3aLFM0XFYc8Di9fMVThU`.

## Sources and authority

| # | Decision | Reason |
|---|---|---|
| D1 | The authoritative design system is the Figma **Saamaveda Design Tokens** collection (27 variables) plus the **Saamaveda/** paint styles. The HeroUI/Tailwind collections and the ~80 UI-kit pages are a generic library and are not used for SaMaVeDa screens. | They are the only brand-specific tokens; the kit pages carry no SaMaVeDa decisions. |
| D11 | Where a Figma token fails WCAG AA for its use, a new AA token is added beside it instead of changing the original: `color/text-secondary-aa` #6B6360 (Figma #8A8480 is 3.6:1 on ivory), `success-aa` #2E7D32 (Figma #27AE60 ≈ 2.9:1), `error-aa` #C62828 (Figma #EB5757 ≈ 3.4:1), `gold-700` #8B6508 for gold text and the guest CTA (gold #B8860B behind white is 3.25:1). `icon-inactive` #8A8480 and `divider` #EDE6DA are named for icons and hairlines. Info stays Figma #2C5B7C (passes). | Keeps Figma's original values intact and traceable while every rendered text passes AA. Flutter already uses these AA values. |
| D12 | Radius naming: Figma `radius/xl` (16) = Flutter `AppRadius.lg`; Figma `radius/2xl` (24) = Flutter `AppRadius.xl`. Values are identical; only names differ. Flutter names stay. | Avoids a rename across shipped code. |
| D13 | The existing Figma role pages (Student/Parent Product Blueprints, Teacher Experience, final User flow screens, Sprint 8 admin) are the **visual** reference. Their sample content is **not approved** and is superseded by Blueprint v2: ₹ fees and payments, a Veena course, Bangalore branch names (Koramangala, Indiranagar, Jayanagar), named gurus and students, "Join/Enter Live Classroom" video, attendance %, Riyaz streaks and 🔥 emoji, "Assign HW", revenue figures. | Each conflicts with a confirmed requirement or invents academy facts. |

## Layout and components

| # | Decision | Reason |
|---|---|---|
| D2 | Every role has one shell with 4–5 bottom-nav tabs and identical scaffolds (status bar, Cormorant title, 16 pt margins, `bp/NavItem` bar). | One product, not five apps. |
| D3 | A feature waiting on an academy decision or backend is still designed, using `bp/PendingCard`: gold outline icon, Cormorant title, one-line purpose, one line saying what it waits for, **no button**. | Honest and calm; never a dead control. |
| D14 | Screens whose data does not exist yet show the full intended layout with **[bracketed] placeholder labels** and a gold "Layout preview" line, plus a pending card. Brackets are never replaced by invented names, times or scores. | "Design the full intended screen" without inventing academy facts. |
| D15 | One memorable element per home screen: `bp/HeroCard` (maroon, gold accent line, Cormorant title) holds the single next step. Everything else is sand cards and rows. | The brand's moment of emphasis, used once. |
| D16 | Numbers (counts, dates, steps) use **Manrope Bold**, not Cormorant. | Cormorant's old-style figures make 1 read as I and 0 as o. Found in visual review. |
| D17 | Status chips (`bp/Chip`) are white with a hairline on sand cards; status is always text plus colour. | Sand-on-sand chips vanished; colour alone fails colour-blind users. |
| D18 | Eyebrow labels (small gold text above a title) appear only on `bp/HeroCard` and only when they name the card's category. Sentence case, not all caps, in new screens. | Figma overuses tracked all-caps eyebrows; one meaningful label is enough. |
| D19 | Dialogs: `bp/Dialog`, action button names the action ("Sign out", "Disable", "Confirm"); destructive actions use `error-aa`; scrim is charcoal at 45 % opacity on the frame. | D8 plus readable backdrop. |
| D20 | Forms: label above, 52 pt field, helper below; errors appear under the field in `error-aa` with the fix ("Enter at least 2 letters."); validate on submit, then live. | Matches existing Flutter forms. |
| D21 | Bottom sheets for short choices tied to the current record (link guardian, filters); full pages for multi-field creation (add student, invite staff). | Sheets keep context; long forms need the keyboard space. |

## Roles and navigation

| # | Decision | Reason |
|---|---|---|
| D4 | Guardian tabs: Family, Hub, Discover, Account. | Family first; Hub for communication; Discover keeps public content; Account for privacy and sign-out. |
| D22 | Student tabs: Today, Practice, Growth, Discover, Me. | Practice and Musical Growth are the confirmed core; Discover stays after login with latest first; schedule/attendance live under Today and Me until data exists. |
| D23 | Teacher tabs: Today (Teacher Dashboard), Calendar (Calendar & Schedule → Live Teaching Workspace → Smart Attendance), Students (Students Management → Student Profile Workspace → Practice Management / Review / Musical Growth & Assessment), Families (Family Engagement Hub), More (Academy Intelligence Center, notifications, Discover, privacy, sign out = Global System Experience). | Maps all 12 confirmed teacher modules into 5 destinations by the job the teacher is doing. |
| D24 | Admin/Owner is designed **mobile-first in the Flutter app** (Home, Admissions, People, Staff (admin only), More). The Sprint 8 desktop (1440 px) admin frames are a reference for a possible future web console, not this build. | The product ships as one Flutter mobile app; desktop admin has no build target yet. |
| D25 | Live Teaching Workspace is a class run sheet (segments, notes, attendance, set practice). No video. | Confirmed requirement. |
| D5 | Musical Growth shows the six dimension names and written observations only; no scale, bar or number. | Scoring scale and frequency are not approved. |
| D6 | Consent status is shown from the guardian link; the consent screen exists as a layout with no legal text; "Give consent" is disabled. | Consent wording must come from the academy. |
| D7 | Signed-in roles reach public content through Discover, reusing the guest screens; the demo CTA stays. | Single source; no fees anywhere. |
| D8 | Sign out always confirms. | Prevents accidental sign-out. |
| D10 | Initials disc is the person avatar everywhere; no photos of children. | No photo policy. |
| D26 | Deferred, not designed in v2: fees, membership and payments; certificates and achievements; support tickets; downloads/offline library; video player; wellness, streaks, referral, merchandise; lesson planner, resource vault, custom reports, custom roles. Each is listed with its blocker in `backend-dependency-map.md`. | Each needs an academy policy (fees, certificates, data) or backend that does not exist; designing them now would invent policy. |

## From the device review (2026-11-27)

| # | Decision | Reason |
|---|---|---|
| D27 | "Book a Free Demo Class" is always the gold-700 pill, including empty states and sticky bars. | Seen in two colours on the emulator (V-4). |
| D28 | The sign-in entry says "Sign in", not "Sign in / Register". | Accounts are created by the academy; there is no registration (V-10). |
| D29 | Staff invitation button says "Save invitation"; success says "Invitation saved, not sent" until email delivery exists. | "Send" promised an email that production never sends (V-13). |
| D30 | List rows never show phone numbers; contact details live on the detail page. | Privacy on shared screens (V-11). |
| D31 | Bottom-nav labels scale to at most 1.2× and wrap rather than truncate. | "Admissio…" at 1.3× on 360 dp (V-3). |
| D32 | A failed network check never ends a session; only explicit server rejections do. Offline shows a banner over the last data. | False "Session expired" when the backend was unreachable (D-2). |
| D33 | Account-status screens use one full-width card that owns its action. | Mismatched widths (V-14). |
| D34 | Loading lists use `bp/Skeleton`, not a spinner. | Calmer, shows the shape of what is coming (V-15). |

## From the debugging pass (2026-11-27, continued)

| # | Decision | Reason |
|---|---|---|
| D35 | Fields keep the Material outlined field with a floating label (56 pt, 16 radius, white fill). Figma `bp/Field` was changed to match; D20's "label above" is superseded. | All 18 app fields already share `brandInputDecoration`; the pattern is accessible and compact; changing code and tests gave no user benefit. |
| D36 | Local preview mode is a debug-only design tool: any non-empty sign-in, locally chosen role, synthetic read-only data, persistent "Preview Mode — Synthetic Data" badge in a reserved strip. | Lets every role be reviewed on a phone without real authentication or server access. |
| D37 | The guest demo CTA is an explicit component variant (`PillButton.cta`, `DetailScaffold.demoCta`, `BrandEmptyState.demoAction`), never chosen by matching label text. | Implements D27 without hidden magic. |
| D38 | Booking stepper: current step is a maroon disc with a white number and a bold label. | Matches Blueprint C02; the done/current/next states stay distinguishable without relying on gold. |

## Batch order

| # | Decision | Reason |
|---|---|---|
| D9 | Implementation order: Parent/Guardian (done), Admin refinements, Global states, then Student and Teacher shells in pending state. | Follows what the backend can actually support today. |

## Five-role Home redesign (2026-11-27)

| # | Decision | Reason |
|---|---|---|
| D39 | Each role Home has its own order: Guest leads with the image hero and the demo path; Student puts Discover first (D22); Parent leads with the family overview; Teacher leads with the "Teaching assignments not configured yet" hero; Admin leads with what needs attention (new enquiries). Shared parts live in `lib/core/widgets/home_widgets.dart`. | One product, five purposes; avoids five copies of one dashboard. |
| D40 | A hero title never starts with a number. Counts go in the Manrope line under it ("1 demo request is waiting…"). | Cormorant's 1 read as I on the device (extends D16). |
| D41 | Teacher and Student roles now open their Homes instead of the "being prepared" status screen. Neither Home reads any record; every unavailable part is a pending card or a [bracketed] layout preview (D3, D14). | Lets the shells exist (D9) without inventing data or widening data access. |
| D42 | Home discovery rows never reuse a tab label as their title (Guest "Academy events", "Community news"). | Duplicate labels confused navigation and tests. |

## Guest journey and launch (2026-11-27, continued)

| # | Decision | Reason |
|---|---|---|
| D43 | Branch detail always offers "Open {branch} in Maps" for the confirmed locality; the street address, "Get directions" and tap-to-call appear only for verified data. | Guests can find the area today without the app inventing an address (Figma sources conflict). |
| D44 | "Our gurus" exists as an intentional unavailable state until faculty profiles are approved; no sample teachers. | Completes the journey without fabricating people (D13). |
| D45 | `REPLAY_ONBOARDING_EVERY_LAUNCH` and `PREVIEW_ROLE` are debug-only compile-time design-review aids; both are inert in profile and release builds. | Onboarding and every role can be reviewed on a phone without touching real sign-in or stored state. |
| D46 | Local emulators bind to 127.0.0.1; a USB phone reaches them with `adb reverse` and `EMULATOR_HOST=127.0.0.1`; FlutterFire host mapping is off in emulator mode. | Not exposed to Wi-Fi; the phone no longer gets rewritten to 10.0.2.2. |
| D47 | Launch and normal Android themes opt out of force-dark and keep the ivory window. | Avoid a black flash on dark-mode phones (MIUI). |

| D48 | The role Homes and the shared theme follow the user-supplied Figma Guest-page Home frames (`12710:*`): blush canvas `#FFF8F6`, blush card and tonal fills, maroon gradient hero, gold `#F5C752` CTA with maroon text. Figma copy that conflicts with verified facts (Bengaluru campuses, named teachers, counts) is not used. | Matches the approved look without importing unverified content. Supersedes the ivory canvas of earlier decisions for fills; D16 typography unchanged. |
| D49 | Admin lists show an initial disc, tags and a summary strip (`SummaryStrip`, `RecordTile`); the Staff tab states that it is admin-only. The first Admissions count adds new demo requests to admissions at the enquiry step. | Admins see the pipeline at a glance; the permission rule is visible, not just enforced. |
| D50 | Empty Events and Courses pages link onward (branches, free demo); Course detail shows three verified facts (5 branches, free demo, 3 courses). No claim ties a course to a branch. | No dead ends; per-branch course lists stay unverified. |
| D51 | The branch page shows an abstract map tile; it is decoration with the confirmed area name and no street data. | Location feel without an invented address. |
| D52 | Branch street addresses stay hidden until the academy confirms one set: Figma's Branch listing and Contact Us frames disagree. Maps opens the confirmed area (owner choice, 2026-11-27). | A wrong address sends a parent to the wrong place. |
| D53 | Guest Home has two demo CTAs: the hero, and a closing card that carries the three demo steps. The separate demo-path block is removed. | Less repetition and a shorter page; the steps are kept. |
| D54 | My Journey explains where a guest's booking reference lives; it never lists requests, because guests have no account to look them up securely. | Honest, and no one else's enquiries are exposed. |
| D55 | The demo date and time are a guest **preference** (next 14 days; morning, afternoon or evening), validated by the server and never shown as a booked slot. | The Figma flow needs a schedule step; real availability does not exist. |
| D56 | Branch design addresses are shown with their exact Figma text, labelled "awaiting academy confirmation"; Maps stays at area level and phone numbers stay hidden. | Owner instruction to use the Figma text, without presenting conflicting data as verified. |
| D57 | WhatsApp uses `wa.me/?text=` (the guest picks the chat) and never reports "sent"; the device keeps only the reference and choices of the last request. | No confirmed academy number; no personal data stored. |

## Student experience and shared entry (2026-11-27)

| # | Decision | Reason |
|---|---|---|
| D58 | First run is Splash → Onboarding → **Welcome** → Sign in / Activate → role → that role's sign-in or activation guide → role Home. Welcome splits members ("Already with SaMaVeDa?": Sign in, Activate my account) from visitors ("New to SaMaVeDa?": Explore as a guest, Book a free demo class). Returning users skip Welcome: signed in → role Home, signed out → Guest Home. Choosing the demo on the last onboarding page still goes straight to booking. | One cohesive entry for all five roles; guests are never forced through account screens twice. |
| D59 | Student entry is a designed pending state ("Student accounts aren't open yet") with ways forward (sign in as a parent, ask at a branch, explore as a guest). No student self-registration. Preview builds add "Preview as a student" (synthetic, debug-only). | Academy decision 4 (age and account rules) is open; the app must not invent an account policy. |
| D60 | "Activate my account" explains, per role, what the backend actually does: parents sign in with the number registered at admission (`claimGuardianAccess` links them); teachers accept an email invitation (set-password link, or "Set or reset your password"); admins are created by the owner only. No public sign-up form exists for any role. | Activation must match the real security model, including when email delivery is unavailable. |
| D61 | Student tabs are **Home · Learning · Practice · Growth · Me** (academy terms; the blueprint's Home · Progress · Schedule · Messages · Profile is not used). Discover is the first Home section and reachable in full via "View all". Schedule, Attendance, Notifications and the Me pages (personal information, membership and fees, certificates and achievements, downloads, settings, help) are pushed pages with honest empty or pending states. | Keeps the approved vocabulary (Discover, Learning, Practice, Musical Growth) and gives every blueprint module an entry point without fabricated records. |
| D62 | Practice has a working practice timer. Sessions of one minute or more are saved **on the phone only**, per account, and labelled "Your guru doesn't see it yet". No streaks, goals or completion are inferred. | A new student gets something genuinely useful on day one; the data is the student's own, not a fabricated teacher record. |
| D63 | Blueprint modules that depend on unapproved policy or missing backend are not built as working flows: membership plans and prices, payments, invoices, coupons; attendance percentages, leave requests and attendance policy; grades, verifiable certificates and badges; 2FA, biometrics, device management and account deletion; support tickets, feedback forms and app rating; downloads. Each has a pending or empty state with what it waits for. | Every blueprint figure (₹ amounts, 92 %, 75 % policy, named gurus, the sample student) is invented sample data. |

## Student blueprint implementation (2026-11-28, owner direction: Figma is the source of truth)

| # | Decision | Reason |
|---|---|---|
| D64 | Student is "AcademyOS — Student Experience v1.0 • Product Blueprint" implemented faithfully: the blueprint's ivory/sand/maroon kit (`bp_kit.dart`), Lucide icons (`lucide_icons_flutter`), and bottom nav Home · Progress · Schedule · Messages · Profile. The tab roots are Dashboard / Home, Attendance / Overview, Attendance / Week View, Notifications / Center and Profile / Personal Info (the blueprint has no prototype links, so they are mapped from the section titles). Supersedes D59–D63 for Student screens. | Owner: "use the exact screens and flow". |
| D65 | The blueprint's sample values (Ananya Sharma, ₹ amounts, Guru Lakshmi, 92 %, the 75 % policy) appear only in debug preview builds (`StudentData.preview`). Real builds use `StudentData.forAccount` and the blueprint's own empty or unavailable states. Backend actions (pay, renew, submit, 2FA, delete …) walk the full Figma flow with synthetic results in preview, and show "Not available yet" in real builds (`bpAct`). | Owner choice, 2026-11-27: synthetic in preview only; simulate in preview only. |
| D66 | Where the blueprint draws a screen but no button that reaches it, a minimal header "⋮" menu or row is added: Attendance (Log, Analytics, Leave, Policy), Membership (Compare, Renew, History), Downloads (Queue, Offline Library, Progress), Security (actions sheet). | Every frame must be reachable without redesigning its parent. |
| D67 | State-variant frames (Membership Active/Expiring/Expired/None, Fee Normal/Overdue/Partial/Pending/Cleared, Certificate Verification, Security Dashboard, the Shared States) can be switched with preview-only "Preview state" chips or a link. Real builds never show them. | Lets the owner review every frame on the phone. |
| D68 | Figma frames containing another product's content are recorded, not reproduced: `12558:76592`, `12542:75585`, `12542:75626`, `12542:75664`, `12542:75699`, `12526:89445`, `12526:89230`, `12558:77006`. Their dialog or sheet wording is used, and threads show the surrounding #TKT-1042 context. | Owner: do not reproduce obviously erroneous content. |
| D69 | Preview rules that make failure frames reachable: Net Banking fails payments; the first attachment upload fails; a ticket subject containing "fail" fails; a High-priority bug report fails; 2FA accepts only code 528194. | Every success and failure frame in the blueprint can be exercised on the phone. |

## Fresh and Established Student (2026-11-28)

| # | Decision | Reason |
|---|---|---|
| D70 | One Student app with three data configurations: **Fresh** (preview: enrolled, no history; the Home shows a welcome notice in the Membership `RenewalNotice` style; history modules show their Figma empty states), **Established** (preview: the blueprint sample), and **Real** (only the account's data). `StudentData.history` gates attendance, certificates, achievements, downloads, tickets and feedback. No new components. | Owner request; reuses the blueprint layout. |
| D71 | Two debug-preview Student accounts, recognised only by `PreviewIdentityService.signInStaff`: `fresh.student@samaveda.test` / `Fresh@123` → Fresh, and `existing.student@samaveda.test` / `Existing@123` → Established. A wrong password is rejected. Reached through the existing Student entry ("Student preview sign-in" opens the existing Staff sign-in form, titled "Student sign-in") or any preview sign-in form. `PREVIEW_ROLE=student-fresh` / `student` open each experience directly, for device screenshots. | Owner request; no new login screens. |
| D72 | Sample data is compile-time excluded from release builds (`!kReleaseMode` in `StudentData.synthetic` / `history`), and a release artifact check enforces it (`tool/check_release_isolation.py`). | Owner: do not just hide sample data while still bundling it. |
| D73 | Guest screens use the original Figma ivory/sand theme (`AppTheme.guest()`, `GuestTheme`, `guestRoute`); other roles keep their theme. | Owner choice, 2026-11-28. |
| D74 | Original Guest frames keep every section in place; content the academy has not approved shows a pending line (faculty, quotes, phone, email, hours, FAQ answers, legal text, photos). Necessary additions (booking Details step, Sign in, latest request, Explore, events SEE ALL when none are upcoming) are documented, not hidden. Veena, registration success and enrollment preview are blocked. | Never invent academy content; guests never see fees. |
| D75 | Figma Guest sample content (gurus, faculty profile, testimonials, gallery/community/event/About/Contact photos, contact details, FAQ demo answer, privacy text) is shown exactly, framed "Draft · not verified", only in content-review builds (`CONTENT_REVIEW=true`, the owner's phone). Data lives in `lib/features/guest/data/figma_drafts.dart`; every value compiles to empty in store builds. Branch cards keep the drawn backdrop (no AI branch photos). | Owner decision 2026-11-28: screens looked "not designed" but the content is unconfirmed. |
| D76 | No "Draft · not verified" badges anywhere in the app. Content-review builds (the owner's phone) show the Figma sample content plainly, and also hide the "Address awaiting academy confirmation" notes and the internal "Figma sample event" note. Client and store builds are unchanged: unverified content stays hidden, and their address notes remain. | Owner request 2026-11-28 ("remove all not verified badges"). |
| D77 | (1) Every app open: Splash → the signed-in role's Home, or when signed out Onboarding → Login (role chooser with Guest) → chosen Home. Onboarding shows on every signed-out open; Back on Login returns to onboarding; "Book a Free Demo Class" on onboarding opens booking as a guest. The separate Welcome screen is removed. (2) Guest Home = Figma "SaMaVeDa — Guest Home" (`12710:1639`) in the ivory/maroon/gold Guest theme, with the confirmed 3 courses and 5 Hyderabad branches (the frame's Bengaluru branches and Veena & Harmonium course are not used). Unconfirmed claims (hero kicker/body, trust items, ethos, Why Study points, Riyaz description, Baithak card, Call Admissions Desk) render only in content-review builds and compile out of store builds; client builds show verified facts in the same places. The bottom navigation stays the app's 5 tabs. | Owner request 2026-11-28. |
| D78 | Login (Sign in) also carries "First time? Activate your account" below Guest, because D77 removed Welcome, the only route to Activate. Teacher Calendar, Students, Families, More › Insights, shared Notifications, Admin Academy setup and Teaching setup, and the Parent consent layout follow Blueprint v2 frames T02, T05, T10, T11/T12, G10, A13, A14 and P09 exactly; they show designed empty or pending states because teaching structure (decision 5), consent wording (decision 2) and notifications (backend) are not in place. | Full-application audit 2026-11-28: Activate was unreachable; designed v2 frames were not implemented. |
| D79 | The Teacher app uses the exact frames of the Figma page "Teacher Experience" (`12252:6970`): bottom navigation Dashboard · Students · Schedule · Messages · Profile; Dashboard, Schedule, Live Class, Attendance Saved, My Students, Student Profile (Overview, Progress, Journal, Readiness), Practice Reviews, Review Workspace, Assignments, All Conversations, Chat and Guru Workspace. Figma's sample shows only in debug preview (`TeacherData.preview`, compiled out of release); real accounts see the frames' empty states and "Not available yet" for flows needing teaching structure. Sample corrected to the confirmed scope (Veena → Violin, Hindustani → Carnatic). Profile adds Notifications, Discover, Privacy and Log Out rows (required in every role). Supersedes the Blueprint v2 teacher tabs of D78; G10 Notifications stays shared. Frame-by-frame status: `teacher-experience-reconciliation.md`. | Owner request 2026-11-28: "use the exact screens from the teacher experience page". |
| D80 | The Parent app uses the frames of the Figma page "Parent Experience - Product Blueprint" (`12578:20014`): bottom navigation Home · Progress · Schedule · Communication · Profile (the tab each frame highlights; the page has no prototype links). Implemented: Dashboard with Family Switcher and Switch Child, Today's Class, Join Class, Action Required, Quick Actions sheet; Child Profile and Teacher Profile; Learning Progress, Riyaz & Practice, Supporting Your Child, Certificates; Attendance with Request Leave and Contact Teacher; Events & Sabhas; Academy Messages, Message Detail, Mark All Read; Notifications and Notification Detail; Fees; Help & Support; Settings and Sign Out; Search; Dashboard Empty/Loading, Loading Skeleton, Connection Lost and the per-module empty states. Figma's sample shows only in debug preview (`ParentData.preview`, compiled out of release) and only for the first child; real accounts see only children linked by the academy (server rules, plus a client re-check) and the frames' empty states. Payment, online class joining, event registration and certificate files never run in any build; leave requests and message sending are simulated in preview only. Kept from Blueprint v2: the consent card and P09 layout (Give consent disabled). Added for reachability: MORE on Quick Actions, a Settings icon on Child Profile. Supersedes D4 (Family/Hub/Discover/Account); Discover stays reachable from Messages (View Announcements), Events (past events) and branch links (View on Map). Frame status: `parent-experience-reconciliation.md`. | Owner request 2026-11-30: implement the complete approved Parent experience from Figma. |
| D81 | The Admin portal follows the mobile Blueprint v2 frames A01–A14 and G09, with Admin Home from `12714:1643` and Admissions/People/Staff from the refinement frames `12722:1543/1617/1687`. A12 Activity log is its own read-only screen (latest 50 server-written entries), A07 is a bottom sheet, A10 is a result page, enquiry lists mask the mobile number (full number on the enquiry's Details page). The Sprint 8 desktop admin frames stay reference-only (D24). More adds Notifications (shared G10) and Academy setup. | Full Admin audit 2026-12-01: `docs/product/admin-experience-reconciliation.md`. |

## Canonical Figma page is the source of truth (2026-12-08)

| # | Decision | Reason |
|---|---|---|
| D82 | The canonical Figma page "SaMaVeDa — Canonical" (`9q3aLFM0XFYc8Di9fMVThU`, page `12701:1542`, sections 01–17) is the source of truth for every role. It supersedes D64 (Student), D79 (Teacher) and D80 (Parent); the pages those decisions used are archived there ("do not build"). The change is a migration, not a rebuild: existing screens are reused inside the canonical tabs. Parent: Home → Family, Communication → Hub, Progress and Schedule move inside child profile and class detail, Profile → Account, Discover is new. Student: Progress → Growth, Schedule is reached from Home (SE15), Profile → Me, the Messages tab is removed (replaced by SE16 "Ask your teacher"), Learning and Practice are new. Teacher: Dashboard → Today, Schedule → Calendar, Messages → Families, Profile moves inside More. Admin: Staff becomes a section inside People (A08), Fees (AE06) and More (AM01) are new. The canonical Parent Family shell and Teacher tabs on `main` (`4a31ade`) are reused where still correct. Phase 2/3 screens are not built until a data model is approved. Theme stays light. | Owner decision 2026-12-08, after the design coverage audit: the Phase 2/3 designs (88 missing items) are built on the canonical information architecture; the canonical Student IA removes open messaging for safeguarding (SE16 "Ask your teacher" instead); and `main` `4a31ade` already had the canonical Parent and Teacher shells. |
| D83 | Signed-out start screen is Figma section 01 Welcome (`WelcomeScreen`): Splash → Welcome → Choose role → G02–G04 sign-in, Activate (G03) and Student access; "Explore as a guest" opens Guest Home and "Book a Free Demo Class" opens booking over it. The role always comes from the backend session (`AppAuthPort` over the existing `IdentityService`; one shared session stream via `SharedSessionService`, so `claimGuardianAccess` runs once). The gate shows G05 Not linked (phone accounts), G06 Disabled and G07 Session expired; "Sign in again" returns to Welcome. Supersedes D77 (1) and the Login part of D78. The old Onboarding and `SignInScreen` stay in the code, unused by the signed-in-capable builds, until the owner confirms removing them; builds without a backend keep Onboarding → old Login. | Owner decision 2026-12-08 (canonical page, D82). |
