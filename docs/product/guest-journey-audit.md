# Guest journey audit

2026-11-27, branch `feature/guest-home-integration` (uncommitted). Device evidence: `docs/qa/complete-mobile-device-validation.md`.

## 1. Navigation map

```
Splash ─► Onboarding (first launch, or debug replay) ─► Guest Home
Guest Home
 ├─ Book a Free Demo Class (hero, demo path, closing band) ─► Booking: Class ─► Details ─► Review ─► Result (sent with reference / not sent)
 ├─ Featured Courses card ─► Course detail ─► Book (course prefilled) · other courses · branches
 ├─ View all courses ─► Courses tab (Course Directory) ─► Course detail
 ├─ Our five branches pill ─► Branch detail ─► Open {branch} in Maps · Book (branch prefilled) · other branches
 ├─ View all branches ─► Branches list ─► Branch detail
 ├─ Our gurus ─► Our gurus (unavailable state) ─► Book · Explore the courses
 ├─ Academy events ─► Events tab ─► Event detail (approved events only)
 └─ Community news ─► Community tab (public posts only)
Journey tab ─► Sign in · About SaMaVeDa (─► courses, branches, Our gurus) · Learning 🔒 · Class Schedule 🔒 · View introduction
```

Every pushed page has an in-screen Back. Android Back pops pages, then returns to the first tab, then exits (`widget_test.dart`, `guest_journey_test.dart`).

## 2. Screens

| Screen | Figma | Flutter | Content status |
|---|---|---|---|
| Splash, onboarding 1–3 | Existing frames | Built; debug replay flag | Approved |
| Guest Home | `12713:1543` (redesign) | Built | Verified facts only; "Why choose" and faculty hidden until verified |
| Course Directory, Course detail | `12652:*` | Built | Course names verified; descriptions are Pending (review builds only) |
| Branches, Branch detail | `12652:21451`, `12717:1573` | Built; Maps action added | See §3 |
| Our gurus (GU03) | `12703:1906`, `12717:1543` | **New**, unavailable state | No approved faculty |
| Events, Event detail | Existing | Built | No approved events, so the empty state |
| Community | Existing | Built | No approved posts, so the empty state; student-only and alumni-only content restricted |
| About | `12652:21727` | Built; Our gurus link added | Story, stats and awards Pending |
| Booking Class/Details/Review/Result | Existing | Built | Real backend in emulator builds; honest "not sent" without a backend |
| My Journey; Learning and Schedule locks | Existing | Built | — |

## 3. Branch addresses: sources and decision

- **Verified:** the five names and their order (Gachibowli, Kondapur, Nallagandla, Miyapur, Madinaguda).
- **Unverified:** all street addresses, the phone number and hours. `lib/features/branches/data/branch_catalog.dart` records why: Figma's Branch frames and its Contact Academy frame give different addresses for the same branches. These remain `Pending`, flagged for academy confirmation, and are not invented or chosen.
- **What a guest can do now:** "Open {branch} in Maps" searches the confirmed locality ("Gachibowli, Hyderabad"). Once the academy verifies an address, the app automatically shows it as a tappable line plus "Get directions", and a verified phone becomes tap-to-call. No code change is needed, only `verified: true`.

## 4. Interaction results

| Action | Result | Where checked |
|---|---|---|
| Each of the five branch Maps actions | Opens Google Maps with that locality | Tests (all five); emulator (Gachibowli) |
| Maps unavailable | "Couldn't open Maps on this device." | Test |
| Our gurus: Book, Explore the courses, Back | Correct destinations | Tests; emulator |
| Booking without a backend | "Request Not Sent", nothing saved | Emulator |
| Booking with the emulator backend | "Request Received", reference SMV-N6VFFM | Emulator |
| Learning, Schedule | Locked explanation, Book or Explore | Existing tests |

## 5. Outstanding academy decisions

- Branch street addresses, phone and hours: which Figma source is right.
- Branch photographs.
- Faculty profiles and photographs, with the teachers' consent.
- Course descriptions.
- Events and community posts to publish.
- About story, statistics and awards.
- Decisions 1–5 in `docs/academy-decisions.md`, which block real bookings outside the emulator.

## 6. Update 2026-11-27 (navigation additions)

- Courses tab now ends with "Not sure which course?" and the free demo CTA.
- Events (empty) offers "See our branches" (pushed under the Courses tab; Back returns to Events).
- Course detail shows the three verified facts above the branch list.
- Branch detail has a map tile above "Open {branch} in Maps".
- Figma: `12723:1543`, `12723:1623`, `12723:1673`, `12724:1555`, `12724:1604`, `12724:1720`.
- Checked on the emulator (Events → branches → Back; Course detail; Courses band). Not driven on the phone.

## 7. Guest screen inventory (single source, 2026-11-27)

Status: **Done** = designed, built and tested; **Honest state** = the content is not approved, so the screen shows a designed unavailable state.

| Screen | Route / entry | Figma | Flutter | Backend | Actions | States | Design | Build | Tests | Phone |
|---|---|---|---|---|---|---|---|---|---|---|
| Splash, onboarding 1–3 | Launch | `12652:20627…20702` | `onboarding/` | — | Next, Back, Skip | first run, replay | Done | Done | Yes | Splash and onboarding 1 (earlier) |
| Guest Home | Home tab | `12727:1542` (as built), `12710:1639` (look) | `guest_home_screen.dart` | — | Demo, courses, branches, About, gurus, events, community | — | Done | Done | Yes + goldens | Top of screen |
| Course Directory | Courses tab | `12723:1543` | `courses_screen.dart` | — | Search, filter, open, branches, demo | no results | Done | Done | Yes | No |
| Course detail ×3 | Courses › card | `12723:1623` | `course_detail_screen.dart` | — | Demo (course preselected), branches, other courses, Back | description pending | Done | Done | Yes | No |
| Our gurus | Home, About | `12717:1543` | `faculty_screen.dart` | — | Demo, courses, find a branch, Back | Honest state | Done | Done | Yes | No |
| Branch listing | Courses, Home, Journey, Events | `12652:21372` | `branches_screen.dart` | — | Open branch, Back | — | Done | Done | Yes | No |
| Branch detail ×5 | listing | `12717:1573` | `branch_detail_screen.dart` | — | Maps (area), demo (branch preselected), courses, Back | address pending | Done | Done | Yes | No |
| Events | Events tab | `12723:1673` | `events_screen.dart` | — | Demo, branches | Honest state | Done | Done | Yes | No |
| Event detail | Events › card | `12724:1720` | `event_detail_screen.dart` | — | Demo, branch, course, Back | approved only | Layout | Done | Yes | No |
| Community | Community tab | `12724:1555` | `community_screen.dart` | — | Demo, events; groups locked | Honest state | Done | Done | Yes | No |
| About | Journey, Home | `12724:1604` | `about_screen.dart` | — | Courses, gurus, events, community, branches, demo, Back | story pending | Done | Done | Yes | No |
| Booking: Class / Details / Review | any demo CTA | `12652:22023`, `22267` | `booking/presentation/` | `requestDemo` function | Validate, change, send | invalid, submitting | Done | Done | Yes | No |
| Booking result | after Send | `12652:22100` | `booking_result_screen.dart` | server reference | Done, Try Again | received / not sent | Done | Done | Yes; emulator e2e | No |
| My Journey | Journey tab | `12727:1696` | `my_journey_screen.dart` | — | Demo, sign in, About, find a branch, locks, intro | no request history (by design) | Done | Done | Yes | No |
| Learning / Schedule locks | Journey | `12652:22404`, `22459` | `locked_feature_screen.dart` | — | Demo, explore courses | restricted | Done | Done | Yes | No |
| Privacy and terms | Account (members) | `12652:21976` | `privacy_terms_screen.dart` | — | Back | legal pending | Done | Done | Yes | No |

Branch addresses: owner decision 2026-11-27. The two Figma address sets disagree (Branch listing against Contact Us), so the app keeps area-level Maps. The street addresses and phone number wait for the academy (`figma_conflicting_branch_addresses.png`).

## 8. Figma Guest frames found (file `9q3aLFM0XFYc8Di9fMVThU`)

**Original Guest page (`12215:14251`).**
- **Splash and onboarding:** `12652:20627`, `20650`, `20676`, `20702`.
- **Home:** `12652:20730`.
- **Courses:**
  - `12652:20822` listing
  - `20904` detail (Vocal)
  - `21028` Violin
  - `21099` Keyboard
  - `21170` Veena (not an approved course: not built)
  - `20982` no results
- **Faculty:** `12652:21241` and profile `21304` (no approved faculty, so not built).
- **Branches:** `12652:21372` listing, `21451` detail, `21501` gallery (no approved photos, so not built).
- **Community and events:** `12652:21543` community, `21607` event detail, `21685` event registration success (registration is not supported, so not built).
- **About and info:** `12652:21727` About, `21776` testimonials (none approved), `21834` contact (conflicting data), `21903` course FAQ (unapproved), `21976` privacy and terms.
- **Booking:** `12652:22023` form, `22267` review, `22100` success, `22163` manage, `22223` WhatsApp.
- **Dashboard and states:** `12652:22343` My Journey, `22404` and `22459` locks, `22490` enrolment preview, `22589` loading, `22624` 404.
- **Role Home look:** `12710:1639`.
- **Helper frames, not screens:** `screen-header` and `screen-content`.

**Refinement page (`12717:1542`), created or updated.**
- **Guest:**
  - Our gurus `12717:1543`
  - Branch detail `12717:1573`
  - Courses `12723:1543`
  - Course detail `12723:1623`
  - Events `12723:1673`
  - Community `12724:1555`
  - About `12724:1604`
  - Event detail `12724:1720`
  - Home as built `12727:1542`
  - My Journey `12727:1696`
- **Demo booking as built** (prototype flow "Guest · Demo booking"):
  - `12732:1543` Book Your Demo
  - `12732:1623` Details
  - `12732:1659` Review
  - `12732:1703` Request Received
  - `12732:1735` Your Booking
  - `12732:1779` WhatsApp sheet
- **Admin (earlier batch):** `12722:1543`, `1617`, `1687`.

**Duplicates and superseded frames.**
- The original booking frames say "Booking Confirmed!", name a guru, a 30-minute session and preparation tips, and include a consent checkbox. The as-built frames replace those with honest wording.
- `12652:20730` Home is superseded by `12727:1542`.

## 9. Branch address sources (exact text)

| Branch | Branch listing `12652:21372` | Detail or other frames | Conflict | Shown in app |
|---|---|---|---|---|
| Gachibowli | "Plot 42, Silicon Valley, Near DLF Cybercity" | `21451` and `22163`: "Plot 42, Silicon Valley, Near DLF Cybercity, Gachibowli, Hyderabad - 500032"; Contact `21834`: "Plot 42, Telecom Nagar, Gachibowli" | Yes | Full detail text, labelled "awaiting academy confirmation" |
| Kondapur | "Level 3, Sanskriti Towers, Botanical Garden Road" | Contact: "Silicon Valley Road, Kondapur" | Yes | Listing text, labelled |
| Nallagandla | "Sree Heights, Gulmohar Avenue, Nallagandla" | — | No second source | Listing text, labelled |
| Miyapur | "H.No 12-4, Madhav Nagar, Miyapur Cross Road" | Contact: "Metro Station Complex, Miyapur" | Yes | Listing text, labelled |
| Madinaguda | "G-Block, Elite enclave, National Highway 65" | — | No second source | Listing text, labelled |

**Phone numbers.**
- Branch detail gives +91 98480 22338 and Contact Us gives +91 98480 22358. Neither is shown.

**Maps behaviour.**
- Maps opens "{branch}, Hyderabad" for every branch. The decision is D52, which the owner chose on 2026-11-27.
- "Get directions" appears automatically once an address is marked verified.

## 10. Demo booking stages

| Stage | Flutter | Behaviour |
|---|---|---|
| 1. Book Your Demo | `book_demo_screen.dart` | **Selections:** course (3), branch (5), preferred day (next 14 days) and part of day (morning, afternoon, evening). **Labelled** "A preference, not a booked slot". **Continue Booking** stays disabled until all four are chosen. |
| 2. Your Details | `booking_details_screen.dart` | **Fields:** myself or my child, name and mobile. **Validation:** fields are checked. **Kept:** the details survive "Change Course or Schedule". |
| 3. Review | `booking_review_screen.dart` | **Shows:** every choice. **Actions:** Change Details, Change Course or Schedule, and Send Request. **Sending:** shows a spinner and blocks a duplicate submit. **Consent:** no consent box (nothing has been approved). |
| 4. Request Received | `booking_result_screen.dart` | **Shown only on a server reference.** **Says** "a request, not a booked class". **Actions:** View Your Booking, Share on WhatsApp, Done. **On failure:** Try Again. |
| 5. Your Booking | `your_request_screen.dart` | **Status:** "Request received · not yet confirmed". **Shows:** the reference, the choices, the next steps, the labelled address and Maps. **Changes:** rescheduling and cancelling are not supported, so the page explains how instead of showing buttons. |
| 6. WhatsApp | `whatsapp_sheet.dart` | **Preview:** the message is shown first. **Open:** WhatsApp opens only on tap, through `wa.me` (the guest chooses the chat, because the academy number is not confirmed). **Unavailable:** shows "WhatsApp isn't available on this device." **Cancel:** closes the sheet. **Never** claims the message was sent. |
| My Journey | `my_journey_screen.dart` | Shows "Your demo request" from this device's saved copy (reference and choices only; no name or mobile). |

**Backend.**
- `submitDemoRequest` accepts an optional `preferredDate` (YYYY-MM-DD, within 60 days) and `preferredTime` (one of three values).
- The server validates both, and tests cover both.

## Original Figma Guest restoration (2026-11-28)

Source: Figma page "Guest" `12215:14251`, sections 01–10 (owner's choice). The five `12710:*` frames are the role homes and are out of Guest scope. Theme: ivory and sand on Guest screens only (D73). Content rule: unapproved content keeps its place in the layout with a pending line (D74).

| § | Frame (node) | Flutter | Status |
|---|---|---|---|
| 01 | Splash `20627`, Onboarding 1–3 `20650/20676/20702` | `lib/features/onboarding/` | Matches (earlier batch); Skip → Home, Book → booking |
| 02 | Home `20730` | `guest_home_screen.dart` (restored) | Matches: full-bleed hero, Featured Courses, Why Choose (3 verified facts), Meet Our Faculty (pending card → Faculty) |
| 03 | Courses `20822`, detail `20904`, violin `21028`, keyboard `21099` | `courses_screen.dart`, `course_detail_screen.dart` (restored) | Matches; exactly Vocal, Violin, Keyboard |
| 03 | Veena `21170` | — | **Blocked**: not an approved course |
| 03 | Search no results `20982` | Courses search empty state | Matches |
| 04 | Faculty `21241`, profile `21304` | `faculty_screen.dart` | Honest unavailable state; no names, photos or titles (none approved) |
| 05 | Branch listing `21372` | `branches_screen.dart` | Matches; Figma order Gachibowli, Kondapur, Miyapur, Madinaguda, Nallagandla |
| 05 | Branch detail `21451` | `branch_detail_screen.dart` | Restyled: Location & Details → map tile "Open in Google Maps" → Academy Hours → Courses Offered Here chips → Book CTA. "Other branches" removed (not in Figma) |
| 05 | Gallery `21501` | `AcademyMomentsScreen` | Chips work; photos pending |
| 06 | Community `21543` | `community_screen.dart` | "Community Hub"; Academy Moments tile; SEE ALL → full events list |
| 06 | Event detail `21607` | `event_detail_screen.dart` | Matches layout; registration not offered |
| 06 | Registration success `21685` | — | **Blocked**: no event registration exists |
| 07 | About `21727`, Testimonials `21776`, Contact `21834`, FAQ `21903`, Privacy/Terms `21976` | `about_screen.dart`, `guest_info_screens.dart` | Layouts in place; quotes, phone, email, hours, answers and legal text pending |
| 08 | Demo booking `22023` | `book_demo_screen.dart` | Restyled: Discipline / Campus / Date & Time sections, date field + picker (next 14 days), Course·Branch·Schedule stepper ticks as chosen, footer line |
| 08 | Review `22267` | `booking_review_screen.dart` | "Review Your Booking", "Booking Details", Important Notes (true notes only). "Send Request" instead of "Confirm Booking". No terms checkbox until legal text exists |
| 08 | Success `22100` | `booking_result_screen.dart` | "Request Received" (not "Booking Confirmed!"), SMV- reference, What happens next? checklist (true steps), Chat on WhatsApp, Explore More Courses |
| 08 | Manage `22163`, WhatsApp sheet `22223` | `your_request_screen.dart`, `whatsapp_sheet.dart` | Received, not confirmed; no guru, credentials, reschedule or cancel |
| 09 | My Journey `22343` | `my_journey_screen.dart` | Original order; Sign in, latest request and Explore added after it |
| 09 | Locked learning `22404`, schedule `22459` | `locked_feature_screen.dart` | Matches intent |
| 09 | Enrollment preview `22490` | — | **Blocked**: shows a fee (guests never see fees) |
| 10 | Loading `22589`, 404 `22624` | skeletons, `NotFoundScreen` | Present |

### Address conflicts (flagged, not resolved)

The Gachibowli address differs across frames: listing "Plot 42, Silicon Valley, Near DLF Cybercity", detail adds "Gachibowli, Hyderabad - 500032", contact "Plot 42, Telecom Nagar, Gachibowli". Phones differ too (+91 98480 22338 vs 22358). The app shows the Figma listing text marked "Address awaiting academy confirmation", hides the phone, and opens Google Maps at area level only.

### Booking: additions to Figma

A Details step (contact name and mobile) sits between Schedule and Review, because the request needs them. The stepper reads Course · Branch · Schedule · Details · Review.

## Second fidelity pass (2026-11-28, evening)

Every Guest frame was rendered next to its Figma screenshot. Changes:

| Frame | Before | Now |
|---|---|---|
| Faculty `21241` / profile `21304` | "Faculty profiles are coming" card | Review build: quote card, four guru rows with portraits, Gayatri Devi profile (About, Specializations, Courses Taught), all Draft |
| Testimonials `21776` | Empty state | Review build: featured quote, three quotes, stats strip (Draft) |
| Gallery `21501` | Empty state | Review build: photo grid per category (Draft) |
| Community `21543` | Maroon "Academy Moments" tile | Review build: 3×2 photo grid; recital photos; testimonial avatar |
| Event detail `21607` | Backdrop header | Event photo; "Guest Performers" with portraits |
| About `21727` | Backdrop header | Building photo (review build) |
| Contact `21834` | Pending rows | Review build: entrance photo, phone/email cards, gurukul rows, office hours (Draft; addresses conflict, see above) |
| FAQ `21903` | Serif questions, sand card | Sans questions, first open with the Figma answer (Draft), maroon "Still have questions?" card |
| Privacy `21976` | Empty state | Review build: Figma privacy text (Draft) |
| My Journey `22343` | Large icon rows, WhatsApp card | Compact rows with gold dots, question rows, inline "Have specific queries? Chat on WhatsApp" |
| Search empty `20982` | No suggestions | "Popular searches" with Vocal, Violin, Keyboard (Figma's Veena excluded) |
| 404 `22624` | Card, not wired | Logo bar with close, icon tile, full-width Go to Home; wired as the unknown-route page |

Client and store builds are unchanged: they keep the honest pending states.
