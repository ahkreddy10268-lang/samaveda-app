# Student experience audit

Date: 2026-11-27. Branch `feature/guest-home-integration`. Figma file `9q3aLFM0XFYc8Di9fMVThU`.

## 1. Sources inspected

| Source | Where | What it is |
|---|---|---|
| **AcademyOS — Student Experience v1.0 • Product Blueprint** | Page "Student Experience — Product Blueprint" (`12475:10987`), single top frame `12475:15281` (10126 × 58827, 301 children) | 209 screen frames (402 wide) in 14 modules, plus title and divider text. Its own subtitle: "209 screens • 14 modules". |
| student prototype | Page `12232:5162` | 30 frames: 15 `screen-*` (dashboard, learn, course details, lesson, riyaz, assignments, downloads, schedule, attendance, progress, certificates, discover, profile, notifications, search) and 15 learning frames `12259:38057–39191`. **This is where Learning, Practice (riyaz), Schedule and Progress are designed**; the blueprint has none of them. |
| learning | Page `12259:63257` | 15 frames, an exact duplicate of the learning frames on the student prototype page. Counted once. |
| SaMaVeDa Product Blueprint v2 (`12701:1542`) | The URL in the brief | Earlier role blueprint; already covered by D22 (Student tabs and vocabulary). |

Inspection method: Figma MCP `use_figma` walks of every frame (layer tree to depth 3, component instances, text), full layer tree with fills and type for `Dashboard / Home`, screenshots of key frames. Not just page screenshots.

### Structure of every blueprint frame

- `StatusBar` (iOS 9:41 instance)
- `PageHeader`
- `ContentScroll` (or `BodyScroll`, `ContentWrapper`)
- `bottom-nav-container`: `Rectangle`, `nav-bar` instance (`role=student, activeTab=…`), `Home Indicator`

Overlays use `DimmedContent`, `DimOverlay` and `BottomSheet` / `DialogCard` over a copy of the parent screen. Components: the `nav-bar` (variants `activeTab=Profile|Progress`), Phosphor-style icon instances (`style=regular, keywords=…`), `Device=iPhone` frame instances, `check_small`, `Type=Selected` chips.

Tokens on `Dashboard / Home`:

- Canvas `#FFFDF7`, card `#F5F0E8`, maroon `#5C1A1B`, ink `#2D2D2D`, muted `#6B6360`, gold text `#8B6508`.
- Cormorant Garamond 22/18 and Manrope 14/12/10.

The app keeps the newer blush canvas and maroon gradient hero (D48) so Student matches Guest.

### Important nested layers (Dashboard / Home `12475:15282`)

`ContentScroll`:

- `HeaderCard` (`AvatarWrap`, `Meta` › `StudentName`, `StudentID`, `Badge`)
- `QuickStats` (`StatItem-Attendance`, `-Streak`, `-Lessons`, `-Certificates`)
- `EnrollmentCard` (`EnrollmentRow-Course`, `-Batch`, `-Teacher`, `-Branch`)
- `QuickServices` (`ActionCard-Attendance`, `-FeeStatus`, `-Certificates`, `-Support`)
- `MenuList` (`MenuListItem-PersonalInfo`, `-Membership`, `-Achievements`, `-Downloads`, `-Settings`, `-HelpFeedback`)
- `FooterContent` (`Log Out`, version)

Despite its name, this frame is a Profile hub: its nav shows `activeTab=Profile`.

### Blueprint defects found

- `Profile / Sheet — Change Photo` (`12558:76592`) contains the Support ticket list, not a photo sheet.
- The Support dialogs (`12542:75397`, `75585`, `75626`, `75664`, `75699`) show unrelated template content: "History of Architecture", "Enrollment Portal", "Dr. Alistair Vance".
- `Notifications / Dialog — Mark All Read` (`12558:77006`) sits on a Membership screen.
- *Corrected 2026-11-28:* `Support / Sheet — Category`, `Filter Tickets`, `Sort Tickets` and `Attachments` do contain their sheets (`bottom-sheet-container`); only their backgrounds are a different Support list.
- `Support / Ticket Pending` (`12526:89445`) and `Ticket Reply` (`12526:89230`) show another product's thread ("Julian V.", JS sandbox, 403).
- `Contact Support` (`12526:87645`) shows invented contacts (`+91 40 1234 5678`, `support@saamaveda.academy`); preview only.
- Bottom-nav labels (Home · Progress · Schedule · Messages · Profile) differ from the academy's terms (D22). There is no Messages or Progress module in the blueprint.

### Invented sample data (never shown in the app)

- "Ananya Sharma" and ID SAM-2024-0142.
- 92 % attendance, a 7-day streak, 20 lessons.
- ₹5,000 to ₹70,800 amounts, GST, coupons.
- "Guru Lakshmi", "Jayanagar Branch" (not a SaMaVeDa branch).
- The 75 % attendance policy, "A — Distinction" grade, QR verification, 2FA backup codes, ticket numbers.

## 2. Module inventory and status

Status key:

- **Built**: implemented with real data.
- **Pending**: designed honest state, waiting on a decision or backend.
- **Empty**: designed empty state.
- **Not built**: no app screen. The Me page that leads there says why.

| # | Module | Frames | Unique screens / states | Flutter | Status | Backend needed | Academy decision |
|---|---|---|---|---|---|---|---|
| 1 | Dashboard | 2 | Home (profile hub), Loading | Student Home tab (`student_home.dart`); Me tab takes the hub role | Built | Student record and enrolment for name, course, batch | Student accounts (decision 4) |
| 2 | Profile | 5 | Personal info, Edit, Edit success; photo sheet and save dialog | `StudentPages.profile`: shows account label and role; details "kept by the academy" | Pending | Student profile read and edit | What students may edit |
| 3 | Membership | 22 | Overview with Expiring, Expired and No membership variants; benefits; compare; upgrade; renewal; payment flow; invoice, receipt, history; 3 sheets, 3 dialogs | `StudentPages.membership` | Pending (no payments) | Plans, billing, payment gateway | Whether fees and plans appear in the app; pricing |
| 4 | Attendance | 17 | Overview, week view, day detail, session detail, history, analytics, leave request, confirmation and history, policy, course detail, empty; 2 sheets, 3 dialogs | `StudentPages.attendance` (empty), `StudentSchedulePage` (week view with real dates) | Empty | Classes, batches, attendance marking | Attendance policy, leave process |
| 5 | Fees | 15 | Overview with Overdue, Partial, Pending and Clear variants; detail, history, installments; payment review, processing, success, failed; sheets, dialog | Folded into Membership and fees | Pending | Fee ledger, payments | Fee visibility; payments in app |
| 6 | Certificates | 14 | Overview, detail, preview, verification (ok, failed, expired), search, empty, download and share flows | `StudentPages.achievements` (empty) | Empty | Certificate issuing and verification | What certificates exist and their criteria |
| 7 | Achievements | 11 | Overview, detail, badge, milestone, timeline, search, celebration, share | Same page as Certificates | Empty | Badge rules | Whether badges exist (no criteria invented) |
| 8 | Downloads | 21 | Library, viewer, detail, audio preview, queue, progress, failed, offline, storage full, empty, sheets, dialogs | `StudentPages.downloads` (empty) | Empty | Published lesson content | Lesson content publishing |
| 9 | Notifications | 4 | Centre, detail, empty, mark-all dialog | `StudentPages.notifications` (empty), opened from the Home bell | Empty | Push and in-app notifications | Which notifications are sent |
| 10 | Settings | 20 | Main, notification preferences, privacy, accessibility, storage, about, devices, 3 sheets, 7 dialogs, saved, account deleted, sign out all | `StudentPages.settings`: display follows the phone, notification preferences pending, privacy and terms | Built, partly pending | Preference storage | Account deletion process |
| 11 | Security | 27 | Password, 2FA, login activity, alerts, recovery, biometrics, devices | Not built. Sign-in and recovery live in the shared entry flow. | Not built | Student auth model | Student sign-in method |
| 12 | Support | 29 | Centre, FAQ, search, tickets (list, detail, states), contact, sheets, dialogs | `StudentPages.help`: branch contact and About; support requests pending | Pending | Ticketing | Support channel and contact details |
| 13 | Help & Feedback | 16 | Hub, send feedback, bug, feature, rate app, history, states | Part of Help: feedback pending | Pending | Feedback store | Whether feedback is collected in the app |
| 14 | Shared States | 6 | Empty and success collections, network error, session expired, list loading, filter sheet | `BrandEmptyState`, `PendingFeatureCard`; `SessionGate` handles expired and disabled sessions; offline keeps the cached session | Built | n/a | n/a |

### student prototype frames (Learning, Practice, Growth)

| Prototype frame | Flutter | Status |
|---|---|---|
| screen-dashboard `12232:5164` (greeting, riyaz goal, live class, continue learning) | Home: greeting, Discover first, practice hero, Today card | Built; no invented class, goal or percentage |
| screen-learn `12232:5242`, my-learning-hub `12259:38057` | Learning tab | Built (approved courses), own course Pending |
| screen-course-details `12232:5318`, course-detail-full, curriculum | Course detail via Discover (approved name and images only) | Built; curriculum Pending |
| screen-lesson `12232:5397`, lesson-detail, video-player | "Lessons and notes" | Pending (no published content) |
| screen-riyaz `12232:5464`, practice-studio `12259:38422` | Practice tab: practice timer | **Built** (local only, D62) |
| screen-assignments `12232:5547`, learning-assignments | "Practice from your guru" and "Send your practice" | Pending (no assignments) |
| screen-schedule `12232:5667` | `StudentSchedulePage` | Built (dates), classes Empty |
| screen-attendance `12232:5740` | Attendance page | Empty |
| screen-progress `12232:5920`, progress-dashboard | Growth tab: six areas and area detail | Built; observations Empty |
| screen-certificates `12232:6024`, certificates-achievements | Certificates and achievements | Empty |
| screen-discover `12232:6110` | Home "From the academy" and the Discover page | Built (public content) |
| screen-profile `12232:6180` | Me tab | Built |
| screen-notifications `12232:6251`, learning-notifications | Notifications | Empty |
| screen-search `12232:6310`, search, bookmarks | Not built | No searchable content yet |
| screen-downloads, learning-downloads | Downloads | Empty |
| empty-states, success-states | Shared empty and pending widgets | Built |

## 3. Unique screens

- **Blueprint:** 209 frames are about 70 unique screens. The rest are sheets, dialogs and state variants.
- **Prototype:** 30 frames are 22 unique screens.
- **Flutter Student experience:** 5 tabs and 11 pushed pages:
  - Discover, Schedule, Attendance, Notifications
  - Personal information, Membership and fees, Certificates and achievements, Downloads, Settings, Help and support
  - Growth area
- **Entry flow:** Welcome, Sign in (role), Activate (role), Student access, 3 activation guides, plus the existing Parent and Staff sign-in screens.

## 4. Full blueprint frame list (209)

Each module is listed as `name` and `frame id`.

### Dashboard (2)

- Home `12475:15282`
- Loading State `12558:77066`

### Profile (5)

- Personal Info `12475:15426`
- Edit Info `12558:76470`
- Sheet — Change Photo `12558:76592`
- Edit Success `12558:76798`
- Dialog — Save Changes `12558:76869`

### Membership (22)

- Overview `12475:15510`
- Expiring `12512:74016`
- Expired `12512:74166`
- Benefits Detail `12512:73335`
- Compare Plans `12512:72164`
- Upgrade Plan `12512:72346`
- Renewal `12503:75265`
- Sheet — Select Duration `12512:74316`
- Payment Method `12512:72493`
- Sheet — Payment Method `12512:73816`
- Sheet — Apply Coupon `12512:73907`
- Payment Processing `12512:72648`
- Payment Success `12512:72764`
- Payment Failed `12512:72887`
- Invoice Detail `12512:73195`
- Receipt Viewer `12512:73487`
- Sheet — Share Invoice `12512:74368`
- History `12512:73033`
- Dialog — Confirm Renewal `12512:73639`
- Dialog — Confirm Upgrade `12512:73698`
- Dialog — Cancel Renewal `12512:73757`
- No Membership `12558:77248`

### Attendance (17)

- Overview `12475:15596`
- Day Detail `12516:84760`
- History `12516:84903`
- Analytics `12516:85092`
- Leave Request `12516:85271`
- Leave Confirmation `12516:85402`
- Leave History `12516:85528`
- Session Detail `12516:86076`
- Week View `12516:86292`
- Dialog — Warning `12516:86477`
- Policy `12516:86508`
- Empty State `12516:86638`
- Sheet — Select Month `12516:86964`
- Sheet — Session Summary `12516:87166`
- Dialog — Cancel Leave `12516:87353`
- Dialog — Session Info `12516:87524`
- Course Detail `12516:87710`

### Fees (15)

- Overview `12475:15783`
- Overdue `12514:73881`
- Partially Paid `12520:73551`
- Pending Payment `12520:73862`
- No Outstanding `12514:74062`
- Payment Detail `12514:72885`
- Payment History `12514:73035`
- Installment Schedule `12514:73215`
- Payment Review `12514:73485`
- Payment Processing `12520:73734`
- Payment Success `12514:73626`
- Payment Failed `12514:73751`
- Dialog — Confirm Payment `12514:74229`
- Sheet — Filter History `12514:74351`
- Sheet — Download Receipt `12514:74410`

### Certificates (14)

- Overview `12475:15875`
- Detail `12503:74825`
- Preview `12515:76763`
- Sheet — Download `12515:76806`
- Download Success `12515:76856`
- Sheet — Share `12515:76975`
- Share Success `12515:77026`
- Sheet — Actions `12515:77145`
- Sheet — Filters `12515:77207`
- Verification `12515:77481`
- Verification Failed `12515:77527`
- Verification Expired `12515:77563`
- Search `12515:77601`
- Empty State `12515:77735`

### Achievements (11)

- Overview `12475:15959`
- Detail `12519:73309`
- Badge Preview `12519:73469`
- Milestone Detail `12519:73599`
- Timeline `12523:73935`
- Search `12523:74129`
- Celebration `12523:74298`
- Sheet — Actions `12523:74388`
- Sheet — Filters `12523:74564`
- Dialog — Share `12523:74760`
- Shared Success `12523:75002`

### Downloads (21)

- Overview `12475:16147`
- Resource Viewer `12503:75127`
- Resource Detail `12549:4434`
- Progress `12549:76149`
- Failed `12549:76328`
- Empty State `12549:76412`
- No Results `12549:76443`
- Offline Library `12549:76622`
- Sheet — Filters `12549:76799`
- Sheet — Sort `12549:76869`
- Sheet — Resource Actions `12549:76924`
- Dialog — Delete `12549:76985`
- Dialog — Cancel `12549:77045`
- Dialog — Storage Warning `12549:77105`
- Resource Unavailable `12549:77165`
- Queue `12549:77208`
- Storage Full `12556:4860`
- Sheet — Share Resource `12556:4932`
- Dialog — Confirm Download `12556:4983`
- Dialog — Retry `12556:5038`
- Audio Preview `12556:5093`

### Notifications (4)

- Center `12558:76202`
- Empty State `12558:76326`
- Detail `12558:76396`
- Dialog — Mark All Read `12558:77006`

### Settings (20)

- Main `12475:16241`
- Notification Preferences `12475:16356`
- Privacy `12527:74175`
- Accessibility `12527:74345`
- Storage Management `12527:74643`
- About Saamaveda `12527:74817`
- Connected Devices `12527:74987`
- Sheet — Language `12527:75144`
- Sheet — Appearance `12527:75244`
- Sheet — Timezone `12527:75334`
- Dialog — Confirm Logout `12527:75555`
- Dialog — Delete Account `12527:75740`
- Dialog — Remove Device `12527:75925`
- Dialog — Sign Out All `12527:76110`
- Dialog — Clear Cache `12527:76295`
- Dialog — Discard Changes `12527:76480`
- Dialog — Reset Preferences `12527:76665`
- Saved Confirmation `12527:76996`
- Account Deleted `12527:77116`
- Sign Out All Success `12538:78106`

### Security (27)

- Overview `12475:16456`
- Change Password `12527:74500`
- Password Success `12532:74803`
- Password Error `12532:74919`
- Password Strength `12532:75076`
- 2FA Setup `12536:74918`
- 2FA Verify `12536:75064`
- 2FA Backup Codes `12536:75191`
- 2FA Success `12536:75322`
- Login Activity `12538:75068`
- Alerts `12538:75237`
- Session Detail `12538:75392`
- Account Recovery `12538:75573`
- Biometric Setup `12538:75715`
- Recommendations `12538:75847`
- Dialog — Disable 2FA `12538:76355`
- Dialog — Password Confirm `12538:76514`
- Dashboard Complete `12538:77748`
- 2FA Verify Failed `12538:77972`
- Device Removed `12538:78233`
- Forgot Password `12538:77250`
- Reset Link Sent `12538:77370`
- 2FA Disabled `12538:77490`
- Rename Device `12538:77608`
- Sheet — Verification Method `12538:76689`
- Sheet — Device Actions `12538:76844`
- Sheet — Security Actions `12538:76999`

### Support (29)

- Center `12475:16068`
- FAQ Categories `12526:87845`
- FAQ Article `12526:86908`
- Search Results `12526:87045`
- No Results `12526:87559`
- Raise Ticket `12503:74979`
- My Tickets `12526:86733`
- No Tickets `12526:87498`
- Ticket Detail `12526:86850`
- Ticket Pending `12526:89445`
- Ticket Resolved `12526:87733`
- Ticket Reply `12526:89230`
- Attachment Preview `12526:87808`
- Ticket Submitted `12526:86973`
- Ticket Failed `12526:87015`
- Contact Support `12526:87645`
- Sheet — Priority `12526:89341`
- Sheet — Contact Options `12526:89389`
- Review Ticket `12541:75238`
- Ticket Closed `12541:75304`
- Dialog — Upload Failed `12542:75397`
- Dialog — Submit Ticket `12542:75585`
- Dialog — Close Ticket `12542:75626`
- Dialog — Reopen Ticket `12542:75664`
- Dialog — Discard Draft `12542:75699`
- Sheet — Category `12542:75951`
- Sheet — Filter Tickets `12542:76056`
- Sheet — Sort Tickets `12542:76164`
- Sheet — Attachments `12542:76257`

### Help & Feedback (16)

- Help & Feedback `12475:16533`
- Send Feedback `12550:89004`
- Report Bug `12550:89158`
- Feature Request `12550:89314`
- Submitted `12550:89456`
- Failed `12550:89500`
- Rate App `12550:91822`
- Rating Thank You `12550:91941`
- History `12550:91984`
- Detail `12550:92100`
- Empty State `12550:92400`
- Sheet — Category `12550:92733`
- Sheet — Attachments `12550:92808`
- Dialog — Discard Draft `12550:92864`
- Dialog — Rate Later `12550:92910`
- Dialog — Submitted `12550:92958`

### Shared States (6)

- Filter Sheet `12516:86226`
- Empty States Collection `12475:16620`
- Success States Collection `12475:16685`
- Network Error `12558:76704`
- Session Expired `12558:76773`
- List Loading `12558:77318`

## 5. New Figma page

**SaMaVeDa — Student Experience Complete** (`12737:1542`), with editable auto-layout frames and the uploaded app logo.

**Row 1, Entry:**

- Welcome `12738:1542`
- Sign in (choose role) `12738:1572`
- Activate (choose role) `12738:1623`
- Student access, pending activation `12738:1663`

**Row 2, Student tabs:**

- Home `12740:1542`
- Learning `12740:1647`
- Practice `12740:1721`
- Musical Growth `12740:1780`
- Growth area, Shruti `12740:1854`

**Row 3:**

- Me `12741:1542`
- Schedule `12741:1643`
- Attendance, empty `12741:1683`
- Membership and fees, pending `12741:1698`
- Activate a parent account `12741:1723`
- Accept teacher invitation `12741:1751`

**Scope note:** `12741:1779`.

The prototype flow "Entry → Student" starts at Welcome and has 12 links.


## 6. Superseded (2026-11-28)

Sections 2–3 described my first Student design, which the owner replaced: Student is now the blueprint itself. See `docs/product/figma-to-flutter-mapping.md` and D64–D68.

## 7. Fresh and Established (2026-11-28)

The Student app now has three data configurations over the same 209-frame blueprint: Fresh, Established and Real (D70–D72). The clickable audit covers 971 controls, documented in `docs/qa/student-functionality-audit.md`. Preview test accounts are in `docs/qa/student-experience-validation.md`.
