# Mobile visual and device review — 2026-11-27

## Environment (stated exactly)

- **Physical Pixel 8: not connected.** `adb devices -l` and `flutter devices`
  list only `emulator-5554` (AVD "Pixel_8", `sdk_gphone64_arm64`); USB
  system report shows no Google/Android device. No physical-device testing
  happened.
- Review device: Android emulator AVD "Pixel_8" (1080×2400, 420 dpi), plus a
  small-phone simulation on the same AVD (`wm size 720x1280`, `wm density 320`
  = 360×640 dp) at `font_scale 1.3`. Settings were reset afterwards.
- Backend: local Firebase Emulator Suite, project `demo-samaveda`, synthetic
  seed. Debug build `--dart-define=BACKEND=emulator
  --dart-define=EMULATOR_HOST=127.0.0.1`, with `adb reverse` for 9099, 8080 and
  5001. No production Firebase, billing or real data.
- Screenshots: `docs/qa/mobile-review-screens/` (01, 03–19). `02_guest_home_scrolled.png`
  was removed: it was byte-identical to `01_guest_home.png` (the scroll did not
  happen) and no emulator or phone was available to retake it.

## Backend and device-access findings

| # | Finding | Evidence | Impact | Proposed fix (not applied in this design stage) |
|---|---|---|---|---|
| D-1 | **A physical phone cannot reach the local emulators with the current code.** FlutterFire's `useAuthEmulator`, `useFirestoreEmulator` and `useFunctionsEmulator` default to `automaticHostMapping: true`, which rewrites `127.0.0.1`/`localhost` to `10.0.2.2` on Android. The app built with `EMULATOR_HOST=127.0.0.1` still connected to `10.0.2.2:8080` (logcat, app pid). `10.0.2.2` exists only inside the Android emulator. | `~/.pub-cache/.../cloud_firestore-7.2.0/lib/src/firestore.dart:120-144`, same in `firebase_auth` and `cloud_functions`; logcat | Device testing on the Pixel 8 is blocked until changed | In `lib/core/backend/backend.dart`, pass `automaticHostMapping: false` to all three calls when `EMULATOR_HOST` is supplied (default behaviour unchanged). Then use `adb reverse` + `EMULATOR_HOST=127.0.0.1`. No network-config change needed: debug config already permits `127.0.0.1`. |
| D-2 | **A network failure can sign the user out as "Session expired".** With the emulators stopped, the child profile kept showing cached data (good), but on app resume the session re-check failed and the app showed "Session expired" and signed out. `_confirm` treats every `FirebaseAuthException` except `network-request-failed` and `user-disabled` as expiry; the code produced by a refused connection here was not `network-request-failed` (exact code not logged). | `identity_service.dart` `_confirm`; screenshots 12, 13 | A parent on a flaky connection may be signed out | Treat only explicit server rejections (`user-disabled`, `user-token-expired`, `user-not-found`, `invalid-user-token`) as session end; treat everything else as offline and keep the session (design M06). Verify the code on a real phone. |
| D-3 | Emulators listen on all interfaces (`*:9099`, `*:8080`, `*:5001`; `firebase.json` hosts `0.0.0.0`), so they are reachable from the local Wi-Fi network while running. | `lsof` | Synthetic data only, but unnecessary exposure | For phone testing use `adb reverse` and start emulators bound to `127.0.0.1` (a local, uncommitted override). Not changed here. |
| D-4 | App Check is not active: logcat "No AppCheckProvider installed; using placeholder token". | logcat | Matches the evidence audit | Unchanged (decision 1). |
| D-5 | Backend connectivity itself works end to end on the AVD: parent phone sign-in (Auth), `claimGuardianAccess` (Functions), linked children (Firestore rules); staff sign-in and admin reads. | Screens 14–16 | — | — |

## Visual and interaction findings

| # | Screen | Finding | Severity | Correction (Figma) |
|---|---|---|---|---|
| V-1 | Admin home | Stat numbers in Cormorant read as letters (1→I, 0→o) | High (misread data) | Numbers in Manrope (D16); M01 |
| V-2 | Admin home, small phone | Fixed-width stat tiles leave a gap on Pixel 8 and stack one half-width tile per row at 360 dp | Medium | Two flexing columns; M01 |
| V-3 | Bottom nav, 1.3× text at 360 dp | "Admissio…" truncated | Medium | Cap nav label scaling at 1.2×; wrap before truncating; M03 |
| V-4 | Guest CTA | "Book a Free Demo Class" is gold on Home/Journey but maroon in Events/Community empty states and the course-detail sticky bar | Medium | Gold pill everywhere for this CTA (D27) |
| V-5 | Booking, Invite staff | Fields use Material floating-label outlined style; the design system uses a label above a 52 pt field | Medium | `bp/Field` everywhere (D20) |
| V-6 | Booking step indicator | Current step shows white digit on gold #B8860B (3.25:1) | Medium (contrast) | Maroon disc with white digit, or gold-700 |
| V-7 | Course detail | Back control on the hero is a small translucent square, smaller than the 44 pt back used elsewhere | Low | `bp/BackButton` on a scrim-safe sand fill |
| V-8 | Guest Home | Page ends after two course cards with a large empty area | Low | Add verified sections only (branches entry, events teaser); no invented content |
| V-9 | Labels | Tracked all-caps eyebrows ("FOUNDED ON DEVOTION", "VIEW ALL", "FREE DEMO CLASS", "COURSE") | Low | Sentence case; one eyebrow per hero (D18) |
| V-10 | My Journey | "Sign in / Register" promises registration; accounts are created by the academy | Medium (misleading) | "Sign in" (D28) |
| V-11 | Admissions | Enquiry tile shows the phone number in the list and wraps the name against "Start admission" at large text | Medium (privacy, layout) | Contact on detail only; action on its own row; M05 |
| V-12 | Admissions | Empty list is plain text "No admissions yet." | Low | `bp/EmptyState`; M05 |
| V-13 | Invite staff | Button says "Send invitation" although production never sends; a full-width Cancel sits mid-form | Medium (fake success) | "Save invitation"; remove mid-form Cancel (back covers it) (D29) |
| V-14 | Account status screens | Empty-state card hugs its text while the button below is full width | Low | One full-width card with its own action; M07 |
| V-15 | Loading | Spinner instead of the designed skeleton on family/admin lists | Low | `bp/Skeleton`; M04 |
| V-16 | Keyboard | AVD uses a floating mini keyboard, so overlap with sticky buttons could not be judged | Unverified | Verify on the physical Pixel 8; pattern M02 |

Not found: overflow or clipped text at Pixel 8 size; incorrect brand colours;
broken back navigation; fees anywhere in guest screens.

## Physical Pixel 8 procedure (once connected)

1. On the phone: Settings › About phone › tap Build number 7× › Developer
   options › USB debugging on. Connect by USB, accept "Allow USB debugging".
2. `adb devices -l` must list the phone as `device` (not `unauthorized`).
3. Apply fix D-1 (dev-only, three arguments), then start emulators and run:
   `adb -s <serial> reverse tcp:9099 tcp:9099` (and 8080, 5001), and
   `flutter run -d <serial> --dart-define=BACKEND=emulator --dart-define=EMULATOR_HOST=127.0.0.1`.
4. Re-run this review's journeys; verify V-16 and D-2 on the phone.
