# SaMaVeDa — complete navigation map

Updated 2026-11-28 (D77, D78). Every arrow is covered by a widget test unless
marked *manual*. Files are under `lib/features/`.

## App entry (every open)

```
Splash ─┬─ valid session ──────────────► role Home (below)
        └─ signed out ─► Onboarding (3 pages; Skip / Next)
                           ├─ "Book a Free Demo Class" (page 3) ─► Guest Home + demo booking
                           └─ Skip / finish ─► Login (Sign in)
                                 ├─ Student ─► Student access (pending; debug preview sign-in)
                                 ├─ Parent or guardian ─► Mobile number ─► Code ─► Parent Home
                                 ├─ Teacher or guru ─► Teacher sign-in ─► Teacher Home
                                 ├─ Admin or owner ─► Admin sign-in ─► Admin Home
                                 ├─ Guest ─► Guest Home
                                 ├─ Activate your account ─► per-role activation guide
                                 └─ Back ─► Onboarding
```

Session gate outcomes: not linked, account disabled (OK → Guest), session
expired (Sign in again), offline (Try again). Sign-out from any role asks for
confirmation and returns to the entry flow. Files: `identity/presentation/`.

## Guest (5 tabs, `guest/guest_shell.dart`)

| Tab | Destinations |
|---|---|
| Home | Portal/person → Sign in; Book demo → booking (Course → Branch → Schedule → Details → Review → Result); Curriculum → Courses tab; Explore {course} → course detail; branch cards → branch detail (Maps, course chips, book); RSVP → Events tab; Call → dialer (review builds) |
| Courses | search, filters, no-results with popular searches; course detail → book; Our branches → branches → branch detail |
| Events | event list → event detail |
| Community | posts, testimonials; View events → Events |
| Journey | offer rows (e.g. Expert Gurus → Faculty → profile in review builds); Common Questions → FAQ; WhatsApp enquiry; About (→ gallery, testimonials, contact, privacy); Find a branch; locked Learning and Class Schedule; Your demo request |

Unknown routes → Not found (Go to Home / Contact Support).

## Student (`student/blueprint/`)

Home, Progress, Schedule, Messages, Profile; Quick Services open the
blueprint modules (attendance, membership, fees, payment, certificates,
achievements, downloads, notifications, settings, security, support, help).
Real accounts see empty or pending states; Fresh and Established are
debug-only previews. Details: `student-experience-audit.md`.

## Parent (`guardian/blueprint/`, Figma "Parent Experience", D80)

Tabs: Home · Progress · Schedule · Communication · Profile (Android Back on another tab → Home).

| Tab | Destinations |
|---|---|
| Home (Dashboard) | Search · Notifications (header) · child card → Your Family sheet → Switch Child dialog · Today's Class → Today Class Detail / Join dialog (not connected) · stat boxes → Schedule / Practice · Quick Actions (8 tiles; MORE → sheet of 11) · Action Required → detail (Pay Now unavailable, View Homework → Practice, Confirm → Mark Complete) · Upcoming Events → Events · weekly insight → Supporting Your Child. Real, no child: Dashboard Empty → Link Child Profile (explains academy linking) / Contact Academy → Support |
| Progress (Learning Progress) | period chips · timeline/feedback "View All" (unavailable) · Achievements → Certificates · Quick Actions → Attendance, Practice, Certificates, Messages, Schedule, Assessments (unavailable, decision), Events, Analytics (unavailable) |
| Schedule (Attendance) | Recent classes · Leave Records → Request Leave dialog → Leave Request Submitted (preview) · Quick Actions → Progress, Practice, Today's Class, Request Leave, Contact Teacher sheet, Events. Real: No Attendance Records → View Events |
| Communication (Academy Messages) | search, chips · teacher Message → Message Detail · Book PTM (unavailable) · Mark All Read dialog · Notifications VIEW ALL → Notifications → Notification Detail → Message Teacher / Attendance · Quick Actions → Support, Schedule, Discover community. Real: No Messages → View Announcements (Discover) / Notifications |
| Profile (Child Profile) | Switch → family sheet · Settings icon → Settings (preferences explain why fixed, Licenses, Sign Out dialog) · Teacher Message / View Profile → Teacher Profile · View on Map → Discover branch page · Your consent → Consent layout (P09, disabled) · Quick Actions |

Pushed from Quick Actions: Practice, Fees, Certificates, Events, Notifications, Support, Settings, Search.


## Teacher (`teacher/blueprint/`, Figma "Teacher Experience", D79)

| Tab | Destinations |
|---|---|
| Dashboard | Mark Attendance → Schedule tab; Review Practice → Practice Reviews → Review Workspace → Review Submitted; Assign HW → Assignments (+ → "Not available yet"); VIEW ALL → Schedule; Start Session → Live Class (preview); Students Needing Attention → Student Profile |
| Students | search, course/level chips → Student Profile (Overview, Progress, Journal, Readiness; Message Parent → Chat). Real: No Students Yet → Contact Academy Administration → branches |
| Schedule | week strip, date picker; Enter Classroom → Live Class → End Classroom Session (confirm) → Attendance Saved → Back to Schedule. Real: No Classes Today → Review Practice Submissions, Plan Upcoming Lessons ("Not available yet") |
| Messages | search, filters → Chat (preview: typed messages stay local). Real: No Messages Yet → Review Assignments, Plan Lessons, Open Student Profiles, Review Follow-ups (Notifications) |
| Profile | Edit Profile (managed by academy), View Schedule, Documents ("Not available yet"), Notifications, Discover, Privacy and terms, Log Out (confirm) |

## Admin (`admin/presentation/`)

Tabs (D81): Home · Admissions · People · Staff (admins only) · More.

| Tab | Leads to |
|---|---|
| Home | hero → Admissions; pipeline Open → Admissions; enquiry rows → Admissions; branch rows → People; Add a student / Add a guardian / Invite staff forms; Staff team → Staff; Activity log (A12); Academy setup (A13) → Teaching setup (A14) |
| Admissions | enquiry Start admission (confirm, fresh sign-in) · Details → enquiry detail; filter chips; admission row → A03 → Move to (note dialog) / Open student record |
| People | Students / Guardians segments, search, Add; student → A05 → Link guardian sheet (A07), Unlink (confirm), Start an admission; guardian → detail |
| Staff | row → Disable / Re-enable confirm (A11) → G09 if sign-in older than 1 h; Invite staff (A09) → A10 result → Back to staff |
| More | Activity log (admins), Notifications (G10), Academy setup, Sign out (confirm) |

Branch staff: no Staff tab, no Activity log, Home shows New enquiries instead of Staff.
