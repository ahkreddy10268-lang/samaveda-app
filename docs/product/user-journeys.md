# SaMaVeDa — user journeys

Start-to-finish workflows. Screen ids refer to
`complete-screen-inventory.md`. **Today** = works end to end on the local
emulator with synthetic data. **Designed** = fully designed; blocked as
stated. No journey works in production yet (academy decision 1).

## Guest

### J1 First visit → free demo class (Today)
1. B01 Splash → B02 onboarding (first run only; Skip or "Book a Free Demo Class").
2. B03 Guest Home → "Book a Free Demo Class".
3. B14 choose course (Vocal, Violin, Keyboard) and branch (one of five) → Next disabled until both chosen.
4. B15 who it's for, name, mobile; invalid mobile shows the fix under the field.
5. B16 review → Send request. Offline: G08 pattern with Try again; nothing is marked sent.
6. B17 result with `SMV-XXXXXX` reference. Default release build: an unsent preview, said plainly.
Exit: back to Home. Fees never appear.

### J2 Explore, then book with context (Today)
B04 courses → B05 course → B07 branch → Book demo (B14 pre-filled with course and branch) → J1 steps 4–6.

### J3 Member-only feature (Today)
B12 Journey → Learning or Schedule → B13 locked screen → Book demo or Explore courses.

### J4 Looking for contact, gurus, FAQs (Designed, content pending)
B11 About → GU02 Contact (pending; branch list works) / GU03 Gurus (pending) / GU04 Questions (pending) → Book demo.

## Parent / Guardian

### J5 First sign-in (Today)
B12 Journey → G01 → Parent → G02 number → G03 code (wrong code: error under field; resend after timer) → server matches the number to an academy guardian record →
- matched: P01 My Family;
- not matched: G05 "This account isn't linked yet" → Sign out.

### J6 Check on a child (Today; growth/practice/schedule pending)
P01 → child → P03 classes (branch and course open public pages; Back returns) → P04 Musical Growth (six names, "No observations yet"), Practice (pending), consent status read from the link ("Not requested yet"). Load failure: inline message; rest of the profile stays usable.

### J7 Hear from the academy (Today in pending form)
P05 Hub "opens soon" → Open Discover → P06 → Latest from the academy.

### J8 Give consent (Designed; blocked by decision 2)
P04 consent card → P09 consent screen: approved text and version → confirm relationship → Give consent → success → P04 shows "Consent given, version X". Today the button is disabled and the server refuses capture.

### J9 Privacy and sign-out (Today)
P07 → Privacy and terms (GU01 pending) → Back → Sign out → P08 confirm → Guest Home. Cancel keeps the session.

### J10 Lost access (Today)
Academy disables the account → on next resume G06 → OK → Guest app; open pages close. Token rejected → G07 → Sign in again → G01.

## Student (Designed; blocked by decision 4)

### J11 Daily practice loop
Sign in (method set by decision 4) → S01 Today: next class (hero), practice due → S03 practice detail: teacher's note → record or upload → Send → "Sent to [Teacher]" → later, feedback appears on S03 and S01.

### J12 Follow growth
S04 Growth: six dimensions with the latest written observation each; no scores. Tap a dimension → observation history.

### J13 Stay in the loop
S05 Discover: latest updates first, then student community (restricted to students), events, courses, branches.

Today: a student claim sees S00 only; no student accounts can be created.

## Teacher / Guru (Designed; blocked by decision 5)

### J14 Teach a class
T01 Today → next class → T03 Live Teaching Workspace (run sheet, notes) → Mark attendance → T04 Smart Attendance (all Present by default, tap absences) → Save → toast "Attendance saved" → back to T03 → Set practice → T07 → Set practice → toast "Practice set" → T03.
Offline during attendance: changes kept on the device, "Saved on this phone; will send when online", never shown as sent.

### J15 Review practice
T01 "Practice to review" → T08 → listen → feedback → Send feedback → optional T09 observation.

### J16 Record Musical Growth
T05 Students → T06 profile → Add observation → T09 written observation per dimension → Save. No scale until the academy defines one.

### J17 Talk to families
T10 Families → family thread → message (Hub backend required).

### J18 See patterns
T12 More → T11 Insights (attendance, practice follow-through, observations over time), computed only from real records.

## Staff / Admin

### J19 Enquiry to admission (Today)
A01 → A02 enquiries (with reference) → A03 → Demo scheduled → Applied → Admitted (each move audited; Close asks for a reason). Admin actions older than an hour: G09 re-auth, then the action retries once.

### J20 Set up a family (Today, synthetic only)
A04 → Add student (A06; validation under fields; saved as test record) → A05 → Link guardian (A07 sheet: choose guardian, relationship) → guardian signs in (J5) and sees the child.

### J21 Invite staff (Today, not sent)
A08 → Invite (A09: email, name, role, branches) → A10 "Invitation saved, not sent" → the academy shares sign-in steps another way until decision 3.

### J22 Remove access (Today)
A08/People → Disable → A11 confirm → account loses access on next check; open screens may show last results until then.

### J23 See what the academy still has to decide (Designed)
A01 → Academy setup (A13): five open decisions → Teaching setup (A14, pending).

## Launch and development review (2026-11-27)

- **Cold launch:** Splash → (first install: Onboarding) → session gate.
  - Signed out → Guest Home.
  - Real persisted Firebase session → that role's Home (Parent Family, Student Today, Teacher Today, Admin/Staff Overview).
  - Disabled or expired → account-status screen.
  - Offline never signs out (D32).
- **Resume from background:** no splash (the splash is the app's first route only).
- **Debug only:**
  - `REPLAY_ONBOARDING_EVERY_LAUNCH=true` shows Splash and onboarding on every cold launch, then resolves the session as above.
  - `PREVIEW_AUTH=true` enables synthetic sign-in; `PREVIEW_ROLE=<role>` starts already signed in.
  - Preview sessions are in memory, so a preview user returns to Guest after a restart.
- **Guest:** see `guest-journey-audit.md`.


## Guest discovery links (2026-11-27)

- Home → About SaMaVeDa (Discover more) → courses, gurus, events, community, branches, demo.
- My Journey → Find a branch → branch → Maps or demo; Back returns to My Journey.
- Events (empty) → See our branches; Back returns to Events.
- Courses → "Not sure which course?" → demo.
- Our gurus → Find a branch.
