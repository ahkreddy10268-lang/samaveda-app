# Guest experience validation

2026-11-27 · branch `feature/guest-home-integration` (uncommitted).

## Where each check ran

| Check | Physical Xiaomi | Emulator (Android 16 AVD) | Automated |
|---|---|---|---|
| Install as an update (`-r`), data kept | **Yes**: versionCode 2, first install 13:49:13 unchanged, updated 21:41:36 | — | — |
| Cold launch → Guest Home (new design) | **Yes**: `phone_02_guest_home.png` | Yes | Yes |
| Debug cold launch at 2 s | **Dark window** (`phone_01_debug_launch_2s.png`); the release build showed blush from its first app frame | — | — |
| Scroll, taps, Back, keyboard, large text, offline, Maps on the phone | **No**: adb input injection is refused (`INJECT_EVENTS`) | — | — |
| Home → About → Back | — | — | `guest_journey_test` |
| My Journey → Find a branch → Back | — | — | `guest_journey_test` |
| Events (empty) → See our branches → Back | — | Yes | `guest_journey_test` |
| Home → Our gurus → Back | — | Yes | `guest_journey_test` |
| All five branch Maps actions (area query) | — | Yes (Gachibowli opened Google Maps) | Yes (all five) |
| Booking validation (empty name and mobile) | — | Yes | Yes |
| Booking from a branch (branch preselected) → review → **real local backend** | — | **Yes**: "Request Received", server reference **SMV-ABPH2M** (Firebase Emulator Suite, synthetic data) | Repository tests |
| Booking without a backend | — | Yes ("Request Not Sent", nothing saved) | Yes |
| Learning and Schedule locks | — | Yes (earlier) | Yes |
| Guest sees no fees, no student data | — | — | Yes; rules tests 74/74 |

The driver typed "Test Guest" but the emulator keyboard dropped the space, so the name was saved as "Test". That is a driver limit, not the app.

## Builds and tests

- `flutter analyze`: clean.
- `flutter test`: 228 passed. Guest Home goldens were regenerated on purpose: the demo steps moved into the closing card and the course images are shorter.
- Firebase rules and functions: 74 of 74. The emulators were bound to `127.0.0.1` during the booking test and then stopped.
- Android release build: passed (71.6 MB).
- Preview isolation: PASS (both release variants contain no preview code).
- Android debug build: `build/app/outputs/flutter-apk/app-debug.apk` (`PREVIEW_AUTH=true`).

## Update: complete booking flow (2026-11-27, evening)

**Emulator (Android 16 AVD) against the local Firebase Emulator Suite, synthetic data, reference SMV-NDCQWX.**
- **Booking:**
  - Home → Book a Free Demo Class.
  - Keyboard, Kondapur, Mon 30 Nov, Evening → Continue Booking.
  - My child; Lakshmi / Anika / 98765 00011 → Review Request.
  - Change Course or Schedule → Morning → Continue Booking. The details were still filled in.
  - Review → Send Request → **Request Received with a server reference**.
- **After sending:**
  - View Your Booking (Back returns).
  - Share on WhatsApp → preview → Cancel.
  - Done → My Journey shows "Your demo request SMV-NDCQWX".
  - Your Booking → Share on WhatsApp → Open WhatsApp. WhatsApp is not installed on the emulator, so `wa.me` opened in Chrome.
- **Evidence:** `emulator_booking_all_stages_SMV-NDCQWX.png`.

**Automated tests.**
- Flutter: 233 passed, with new tests for:
  - preference validation
  - Your Booking showing no reschedule or cancel buttons
  - WhatsApp explicit open, unavailable and Cancel
  - no name or mobile in the stored copy
  - labelled design addresses with phone and hours still hidden
- Backend: 74 of 74, including the new preferred date and time checks.
- Release build passes (71.8 MB). Preview isolation passes.

**Physical Xiaomi (22101316UP, Android 14, `xowchydixwofbe95`).**
- **Detected:** by both `adb` and `flutter devices`.
- **Installed:** as an update. versionCode 2; first install time 13:49:13 is unchanged; updated 22:07:55.
- **Launches:** to the Guest Home (`phone_03_guest_home_final.png`).
- **Not driven:** taps are still refused (`SecurityException`, INJECT_EVENTS), so **no interaction was verified on the phone**.

## Manual phone checklist (please run by hand)

1. Scroll Guest Home to the bottom. The closing card should show three steps and two buttons.
2. Courses → Vocal → Book a Free Demo Class. Vocal is preselected; pick a branch, day and time; Continue Booking.
3. Details: tap Review Request while empty. The errors appear. Fill the form and review.
4. Review: Change Course or Schedule. Your name is still filled in when you return to Details.
5. Send Request with the phone offline. "We Couldn't Send Your Request" appears, then Try Again.
6. Courses → Our Branches → each branch. Each shows its address with "Address to be confirmed", and Open {branch} in Maps opens Google Maps at the area.
7. Home → Our gurus → Find a branch → Back, Back.
8. Journey → Learning (locked) → Book a Free Demo Class; Class Schedule (locked).
9. Settings → Display → largest font. Home, booking and branch pages should not clip.
10. Android Back from every tab returns to Home; on Home it exits the app.

A real booking from the phone needs the emulators running and `adb reverse` on ports 9099, 8080 and 5001, with a `BACKEND=emulator` and `EMULATOR_HOST=127.0.0.1` build.

## Original Figma Guest build (2026-11-28)

### Automated results (this machine)

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 258 passed, 0 failed |
| Backend (`firebase-tests`, emulators) | 74 passed, 0 failed |
| Debug preview APK | Built with `PREVIEW_AUTH=true` only, SHA-1 starts `f208835fcb7a` |
| Release APK (default) | Built; `check_release_isolation.py`: 0 prohibited strings |
| Release APK (`BACKEND=emulator`) | Built; 0 prohibited strings |
| Home goldens | Regenerated with the Guest theme; checked against Figma `12652:20730` |

Tests changed for the restoration, never weakened. Each now asserts the Figma behaviour:

- Booking stepper is "Step n of 5", and the date is chosen through the picker.
- Branch detail shows Location & Details, Academy Hours, course chips and no Other branches. The listing is in Figma order.
- Home has one CTA, and Why Choose lists exactly the three verified facts.
- Journeys: Meet Our Faculty → Faculty; My Journey → About; Events → Community Hub → Academy Moments; SEE ALL → events → detail.

### Phone delivery (ADB-confirmed)

- Redmi Note 12 Pro+ 5G (`22101316UP`, Android 14).
- First install (20:59) was **broken**: it was built with `PREVIEW_AUTH=true` and `BACKEND=emulator` together. The app refuses that combination on purpose (`PreviewMode.checkCompatible`), so the screen stayed blank. The owner reported it, and logcat showed the error.
- Rebuilt with `--dart-define=PREVIEW_AUTH=true` only (SHA-1 starts `f208835fcb7a`). `adb install -r` returned `Success`; lastUpdateTime 2026-11-28 21:05:42. firstInstallTime 2026-11-27 13:49:13 is unchanged, so app data was preserved.
- Launch verified on the phone: no Flutter errors in logcat, and the screen shows the original Figma Home with the Preview Mode badge (`phone_figma_guest_build_launch.png`).
- In this preview build, "Send Request" reports that online booking isn't connected, and nothing is sent. Sending to the local backend needs a separate non-preview build with `BACKEND=emulator`.
- No phone interaction beyond launch is claimed as verified.

### Manual checklist for the owner (phone, USB connected)

1. Open SaMaVeDa. Home: ivory background, full-bleed hero, gold "Book a Free Demo Class", Featured Courses, Why Choose, Meet Our Faculty.
2. Courses tab: exactly Vocal, Violin, Keyboard. Open one; Back returns.
3. Courses › Branches: order Gachibowli, Kondapur, Miyapur, Madinaguda, Nallagandla. Open Gachibowli: address marked "awaiting confirmation", no phone, "Open in Google Maps" opens the area, Academy Hours pending, course chips open courses.
4. Events tab shows Community Hub. Academy Moments opens the gallery. SEE ALL opens the events list.
5. Journey: welcome card, What Saamaveda Offers You, Common Questions → FAQ, WhatsApp card, Sign in, View introduction.
6. Book a Free Demo Class: choose discipline, campus, date (picker), time; stepper ticks. Continue → Details → Review ("Review Your Booking", Important Notes). Send Request → in this preview build, "Request Not Sent" (online booking not connected). Never "Booking Confirmed".
7. Done on the result screen returns you to where booking started.
8. Android Back from any tab returns Home, then leaves the app.

Record actual results separately. Emulator results are not phone results.

## Figma fidelity pass and content-review phone build (2026-11-28, 21:53)

- `flutter analyze`: no issues. `flutter test`: **264 passed** (new `test/features/guest/figma_drafts_test.dart` proves the Figma samples appear only in review builds and never in client or store builds).
- Release APK: `check_release_isolation.py` 0 prohibited strings. The new Figma names, bios, quotes and privacy text are absent from `libapp.so` (checked: Vidwan Vignesh, Kum. Srividya, Semmangudi, Priya Sharma, admissions@saamaveda.edu all 0). The About phone and email come from the older `about_content.dart` pending data.
- Phone build: `--dart-define=PREVIEW_AUTH=true --dart-define=CONTENT_REVIEW=true`, SHA-1 starts `b18debb4438a`. `adb install -r` → `Success`, lastUpdateTime 2026-11-28 21:53:06, firstInstallTime unchanged (data kept). The app process started with no Flutter errors. The phone was on its lock screen, so no phone screenshot was taken.
- Emulator (same APK, not a phone result): Community, Faculty, Gayatri Devi profile, About, Testimonials, Contact and the Community Hub checked visually; all photos load.

Owner checks on the phone: Journey › Expert Gurus › a guru; Community tab; Events tab › Academy Moments; Journey › About SaMaVeDa › What Our Students Say / Contact Us / Legal; Journey › a common question (FAQ); Courses › search "zzzz".

## Badges removed (2026-11-28, 22:09) — D76

- `DraftContent` renders review-build content plainly (no frame, no label). 264 tests pass (badge assertions updated to "no badge"; content assertions unchanged). Release isolation: 0.
- Phone: `adb install -r` → `Success`, lastUpdateTime 22:09:21, data kept. The app launched in the foreground with no Flutter errors; screenshot `docs/qa/guest-experience-screens/phone_no_badges_launch.png` (Home).
- Emulator (same APK): Faculty and Community Hub show no badges.
- **Caution:** the owner's phone now shows unconfirmed Figma content (gurus, quotes, phone, addresses) with no marking. Do not demo that build to clients as fact; client builds are unaffected.

## Entry flow and new Guest Home (2026-11-28, 22:41) — D77

- `flutter analyze`: no issues. `flutter test`: **267 passed**. New Home tests cover: confirmed courses/branches only (no Bengaluru, Veena, Harmonium), client builds hide claims, review builds show them, Riyaz tool interaction, headings, tap targets/contrast, no overflow at 1.3×/2.0× text on 360 dp and 402 pt (both builds). Four layout overflows found by these tests were fixed. Entry tests cover Skip → Login → Guest, Back to onboarding, onboarding demo shortcut, signed-in users skipping onboarding/Login.
- Release APK: isolation 0 prohibited strings; new Home claims absent from `libapp.so`.
- Phone: review build (`PREVIEW_AUTH=true`, `CONTENT_REVIEW=true`, SHA-1 `35a31879a0e2`) `adb install -r` → `Success`, lastUpdateTime 22:41:01, data kept; app process started with no Flutter errors (phone was locked; no app screenshot).
- Emulator (same APK): Splash → Onboarding → Skip → Sign in (roles + Guest) → new Guest Home verified visually.

Owner checks: open the app → onboarding → Skip → Sign in → Guest; scroll the Home (Core Disciplines, Why Study, Riyaz tool, Our Five Branches, Baithak, Begin Your Musical Journey); Portal opens Sign in; sign in with a preview student and reopen the app — it should go straight to Student Home.
