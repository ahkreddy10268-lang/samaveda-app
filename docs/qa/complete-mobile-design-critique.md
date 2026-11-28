# Complete mobile design critique

- **Date:** 2026-11-27. Branch `feature/guest-home-integration` (uncommitted).
- **Evidence:**
  - Physical Redmi Note 12 Pro+ 5G (`22101316UP`, Android 14) screenshots in `docs/qa/complete-mobile-screens/phone_*.png`.
  - Emulator (Android 16 AVD) screenshots, marked `emulator_*`.
  - Widget tests.
- **Reviewer stance:** an independent senior designer reviewing another team's app. Scores are judgements, not measurements.

## Scope and honesty

- **Scored:** screens I actually saw rendered in this pass.
- **Not re-reviewed in this pass:** Admin Admissions, People, Staff and More; the Course Directory list; the Events and Community empty states. Their last review is `docs/qa/mobile-visual-review.md`; they are listed in §3, not scored.

Score key, 1–10:
- **FI** first impression
- **BR** brand
- **VH** visual hierarchy
- **LS** layout/spacing
- **TY** typography
- **CO** colour/contrast
- **IM** imagery
- **CQ** component quality
- **ID** information density
- **NC** navigation clarity
- **PA** primary action
- **FB** feedback
- **AX** accessibility
- **RS** responsiveness
- **CN** consistency

## 1. Scores (current state, after this pass's fixes)

| Screen | FI | BR | VH | LS | TY | CO | IM | CQ | ID | NC | PA | FB | AX | RS | CN | Seen on |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Splash | 5 | 7 | 7 | 7 | 7 | 7 | 7 | 6 | 7 | – | – | 5 | 7 | 7 | 7 | Phone |
| Onboarding 1 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 7 | 7 | 7 | 7 | 7 | 8 | Phone |
| Guest Home | 8 | 8 | 8 | 7 | 8 | 8 | 7 | 7 | 7 | 8 | 9 | 7 | 8 | 8 | 8 | Phone (top), emulator (full) |
| Branch detail | 6 | 7 | 7 | 7 | 7 | 8 | 4 | 7 | 6 | 8 | 8 | 7 | 8 | 8 | 7 | Emulator |
| Our gurus | 6 | 7 | 7 | 5 | 8 | 8 | – | 7 | 4 | 8 | 8 | 7 | 8 | 8 | 8 | Emulator |
| Booking: Class/Details/Review | 7 | 7 | 8 | 7 | 7 | 8 | – | 7 | 7 | 8 | 8 | 8 | 8 | 8 | 8 | Emulator |
| Booking result (sent / not sent) | 7 | 7 | 8 | 7 | 7 | 8 | – | 7 | 7 | 7 | 7 | 9 | 8 | 8 | 8 | Emulator |
| Preview sign-in | 6 | 6 | 7 | 7 | 7 | 8 | – | 6 | 7 | 7 | 7 | 7 | 8 | 7 | 7 | Emulator |
| Parent Family Home | 8 | 8 | 8 | 8 | 8 | 8 | – | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | Phone (top), emulator (full) |
| Student Home | 7 | 8 | 7 | 7 | 8 | 8 | – | 7 | 6 | 8 | 6 | 7 | 8 | 8 | 8 | Phone (top), emulator (full) |
| Teacher Home | 7 | 8 | 8 | 7 | 8 | 8 | – | 7 | 7 | 8 | 6 | 7 | 8 | 8 | 8 | Phone (top), emulator (full) |
| Admin Home | 8 | 8 | 8 | 7 | 8 | 8 | – | 8 | 8 | 8 | 9 | 8 | 8 | 8 | 8 | Phone (top), emulator (full) |

"–" means not applicable (for example, a screen with no imagery). No screen scores 9–10 across the board, and none should yet.

## 2. Major findings

| # | Screen / component | Problem | Why it hurts | Severity | Fix | Where | Status |
|---|---|---|---|---|---|---|---|
| C1 | App launch, phone in dark mode | ~1.5 s dark window before the Flutter splash (debug cold start). Android force-dark could invert the ivory launch window. | The first second looks broken and off-brand. | High | Opted every launch and normal theme out of force-dark (`forceDarkAllowed=false`); the window background is always the ivory launch drawable. | Android | Partly fixed. The dark interval is still seen on the debug build; a release build is not yet checked on the phone. |
| C2 | Admin and Parent hero titles | Titles began with a number in Cormorant ("1 new enquiry"); the 1 read as "I". | Misreading the key figure on the most prominent card. | High | Counts moved to the Manrope line; D40. | Both | Fixed |
| C3 | Guest Home branch pills | Each pill stretched to full width, so five stacked bars. | Looked like an unstyled list and wasted a screen of scroll. | Medium | Padding-sized pills that wrap. | Flutter | Fixed |
| C4 | Guest Home discovery rows | "Events" and "Community" rows repeated tab labels. | Two identical targets; screen readers announce duplicates. | Medium | Renamed "Academy events" and "Community news"; D42. | Both | Fixed |
| C5 | Branch detail | No location action at all: the street address is unverified, so the section disappeared. | A parent cannot find the branch from the app. | High | "Open {branch} in Maps" for the confirmed locality. Address, directions and phone become links only once verified. | Both | Fixed (locality level) |
| C6 | Faculty | No faculty screen existed; Figma GU03 was unbuilt. | A dead concept in a journey the brief requires. | Medium | "Our gurus" built with an honest unavailable state, linked from Home, About and Discover. | Both | Fixed |
| C7 | Our gurus | The card sits in a mostly empty screen. | Feels unfinished on tall phones. | Low | Leave as is until profiles exist; adding filler would mislead. | Both | Open (accepted) |
| C8 | Branch detail hero | Brand backdrop instead of a photo (no approved branch photos). | The emptiest-feeling detail page. | Medium | Needs approved photography from the academy. | Content | Open (academy) |
| C9 | Student and Teacher Homes | The primary action is weak, because nothing actionable exists before assignments. | The user can't tell what to do today. | Medium | Pending states name what they wait for, and quick links lead somewhere real. A real next step needs data. | Both | Open (data) |
| C10 | Preview sign-in | Functional but plain; the role picker looks like a developer tool. | Only seen in preview builds. | Low | Acceptable: it is a debug tool. | Flutter | Accepted |
| C11 | Booking details (emulator) | Floating keyboard toolbar covers the left edge of fields. | — | Low | Emulator keyboard mode, not the app; the CTA stays above the keyboard. | — | Not an app issue |
| C12 | Admin pipeline | "Demo scheduled" wraps; tracked small labels. | Slight unevenness. | Low | Shorten the label or reduce tracking. | Flutter | Open |
| C13 | Semantics of the back button on pushed pages | The tap region announced to accessibility spans the full row width. | Large focus outline in TalkBack. | Low | Wrap the button so its semantics hug it. | Flutter | Open |

## 3. Not re-reviewed in this pass

Admin Admissions, People, Staff and More; Course Directory; Course detail; Events and Community (empty states, because no content is approved); About; Child profile; Hub; Account; account-status screens. Their earlier findings V-1…V-15 and D-2 are in `docs/qa/mobile-visual-review.md` and were addressed by decisions D27–D38.

## 4. Second critique (design director, parent, owner)

- **Premium?** Guest Home, Parent Home and Admin Home now read as one considered product. The Branch detail and Our gurus pages are still the weakest because they have no real content. That is content debt, not layout debt.
- **Five-second test:**
  - Pass: Guest (book a demo), Parent (your family), Admin (new enquiries waiting).
  - Partial: Student and Teacher, where the honest answer is "nothing to do yet".
- **Template feel?** Pending cards repeat a lot on the Student and Teacher Homes. Each names a different blocker, but visually they are the same card. A future pass should give the not-yet-open state a lighter, single summary once more than two appear.
- **Device reality:** on the phone, typography and contrast hold. The dark launch interval in dark mode (C1) is the most visible first-impression defect remaining.

## 5. Screens reviewed in the 2026-11-27 batch (Figma + emulator)

| Screen | Verdict | Open |
|---|---|---|
| Admin Admissions, People, Staff | Clear hierarchy after the summary strips and cards; the Staff permission rule is now visible | Detail and form screens (student, admission, invite) not re-reviewed |
| Courses listing, Course detail | Next step now exists; detail still has no overview until the academy approves one | Course photography is approved; per-branch courses unverified |
| Events, Community (empty states) | Honest and no longer dead ends | Real content waits on the academy |
| About | Already complete; story, stats and awards stay pending | — |
| Branch detail | Map tile adds place without an address | Photos still missing |
| Our gurus | Course tags give the page a purpose | No faculty until approved |

Previously open C7 (Our gurus empty) and C8 (branch imagery) are improved, not closed. C1 (dark launch): the one dark frame on a release launch is the Xiaomi launcher animation, not the app.

## 6. Complete Guest pass — critique cycles (2026-11-27)

**First critique (design director).**
- Home repeated the demo CTA three times (hero, demo-path block, closing card) and was long.
- Course images were taller than needed.
- About had no route to Events or Community.
- Home had no route to About.
- My Journey ended without branch discovery and said nothing about a sent request.
- Our gurus had no onward link besides courses.

**Second critique (visitor, parent, branch seeker, small screen, large text).**
- Branch seeker: Maps reaches the area, not the door. This stays an academy decision; showing a street address would mislead.
- Parent: no way to see an earlier request. Now explained, without pretending history exists.
- Large text: covered by widget tests at 2× and 320 dp. Not checked on the phone (input blocked).

**Fixed.**
- Demo steps merged into the closing card; course images 168 → 144 dp.
- About now links to Events and Community; Home links to About.
- My Journey gains Find a branch and a request note; Our gurus gains Find a branch.
- Figma frames updated to match.

**Remaining.**
- The fifth branch card sits alone in the two-up grid.
- Course descriptions, faculty, events, community posts, branch photos and addresses all wait for academy content.
- The debug-build launch shows a dark window for about 2 s; the release build does not.

## 7. Booking flow critique (2026-11-27)

**First pass.**
- The Figma flow promised a confirmed class, a named guru, a session length and preparation tips. The backend only records a request.
- There was no date or time at all; the app showed "opens soon".
- There was no booking-detail or WhatsApp screen.
- "Change Details" could not return to the course step without losing the contact details.

**Fixed.**
- Added a date and time **preference** that the server validates, labelled as a preference.
- Added Your Booking and the WhatsApp share sheet.
- "Change Course or Schedule" keeps the contact details.
- The confirmation wording says "request received, not yet confirmed".
- My Journey shows the latest request.
- Day chips grow with text size (the earlier version overflowed at 2× text).

**Second pass.**
- **Parent:** the next step is clear, and the reference is easy to find again from My Journey.
- **Branch seeker:** the address text is visible but labelled as unconfirmed, and Maps reaches the area only.

**Remaining.**
- WhatsApp opens a chat picker rather than the academy's chat until a number is confirmed.
- Rescheduling and cancelling wait for backend support.
- Request history across devices waits for guest accounts.

## Guest: original Figma restoration (2026-11-28)

| # | Finding | Severity | Resolution |
|---|---|---|---|
| G1 | The Guest UI had drifted to a blush redesign; the owner wants the original frames | High | Original Home and Courses restored, the ivory theme applied to Guest only (D73) |
| G2 | Booking used invented step names (Class/Details/Review) and day chips | Medium | Figma sections, date field and Course·Branch·Schedule stepper; Details kept as a documented addition |
| G3 | Figma success and review copy claims a confirmed booking, a guru, a 30-minute session and WhatsApp credentials | High | Honest copy: "Request Received", true checklist, Send Request; unverifiable notes dropped |
| G4 | Branch detail order differed from Figma and added "Other branches" | Low | Figma order; list removed |
| G5 | The Events tab in Figma opens Community Hub; past events became unreachable when none are upcoming | Medium | The section always shows with SEE ALL → full events list |
| G6 | Figma addresses and phones conflict between frames | High (content) | Shown as unconfirmed; phone hidden; Maps at area level; flagged to the owner |
| G7 | Booking pages still set the default status-bar style inside the Guest theme | Low | Open; visual only (status bar colour) |
