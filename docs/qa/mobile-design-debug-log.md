# Mobile design debug log

Started 2026-11-27. Branch `feature/guest-home-integration` (uncommitted).
Figma: page "SaMaVeDa Product Blueprint v2" (`12701:1542`).

## Devices (stated exactly)

| Device | ADB serial | Notes |
|---|---|---|
| **Redmi Note 12 Pro+ 5G** (model 22101316UP, Android 14, 1080×2400, 440 dpi ≈ 393 dp wide) | `xowchydixwofbe95` | The only **physical** phone connected over USB. It is **not a Pixel 8**. |
| Android emulator AVD "Pixel_8" (Android 16) | `emulator-5554` | Emulator; used in the earlier review. |

No physical Pixel 8 has been detected in any session. "Physical device"
below always means the Redmi.

## Concurrent work

A second Claude session (`samaveda-music-academy-17`) edited the same
working tree during this task (preview isolation, `DetailPage` rename,
`open_demo_booking.dart`, privacy screen split). Files were split by owner via
cross-session messages; builds and tests were serialised.

## Issues

Status: Fixed (Flutter + Figma) · Fixed (Flutter; Figma already correct) · Design changed to match code · Open.
Device: **AVD** = Android emulator "Pixel_8" (emulator-5554), preview APK. No physical device was connected during verification (the Redmi disconnected before installation).

| # | Screen | Problem | Cause | Figma correction | Flutter correction | Device | Screenshot | Status |
|---|---|---|---|---|---|---|---|---|
| V-1 | Admin home | Stat numbers misread (1→I, 0→o) | Cormorant old-style figures | `bp/StatTile` value in Manrope; M01 | `_Count` value in Manrope Bold 28 (`admin_shell.dart`) | AVD | E09 | Fixed |
| V-2 | Admin home | Fixed 160 pt tiles: gap at right, one tile per row on small phones | Fixed width in a `Wrap` | M01 two flexing columns | `_CountRow` with two `Expanded` tiles | AVD (+360×640 dp, 1.3× text) | E09, E14 | Fixed |
| V-3 | Bottom nav | "Admissio…" at large text | `maxLines: 1` + ellipsis, unclamped scaling | M03 | Label clamped to 1.2× text, wraps to 2 lines (`app_bottom_nav.dart`) | AVD (360×640 dp, 1.3× text) | E15 | Fixed |
| V-4 | Events, Community, course/branch/event detail | Demo CTA maroon in some places, gold in others | `PillButton.filled` / default empty-state button | C01; D27 | `PillButton.cta`; `DetailScaffold.demoCta`; `BrandEmptyState.demoAction` | Not yet checked on screen |  | Fixed |
| V-5 | All forms | Floating-label fields differ from Figma label-above field | Design/code divergence | `bp/Field` restyled to floating label (D35) | none (code was already consistent) | — | | Design changed to match code |
| V-6 | Booking stepper | Recorded as gold-behind-white contrast failure | Figma used gold #B8860B; Flutter actually uses #8B6508 (5.3:1, passes) | C02 maroon current step | Current step maroon + bold label to match C02 (`booking_ui.dart`) | | | Fixed (Flutter was already AA) |
| V-7 | Course/branch/event hero | Back control translucent white, low contrast on photos | 20 % white fill | C01 | Sand fill + maroon icon (`DetailHero`) | Not yet checked on screen |  | Fixed |
| V-8 | Guest Home | Large empty area under courses | Only verified content shown | — | — | | | Open (needs verified content) |
| V-9 | Guest screens | Tracked all-caps labels | Owner-approved Figma guest style | D18 limits it to new screens | none | | | Open (owner decision) |
| V-10 | My Journey | "Sign in / Register" promises registration | Copy | C03 | `MyJourneyScreen.signInLabel = 'Sign in'` | AVD | E02 | Fixed |
| V-11 | Admissions | Phone in list; action wraps against name | Row layout | M05 | not changed (`admin_admissions.dart` owned by the other session) | | | Open |
| V-12 | Admin lists | Plain "No … yet." text; red error text | `RecordStream` | M05 | `_ListNote` designed card for empty and error | AVD | E10 | Fixed |
| V-13 | Invite staff | "Send invitation" though nothing is sent; mid-form Cancel | Copy and layout | A09/A10 | "Save invitation"; Cancel removed (back covers it) | AVD | E11, E12 | Fixed |
| V-14 | Account status screens | Card hugs text; button full width | Card not stretched; separate button | M07 | `BrandEmptyState` full width; status screens use its own action | AVD | E13 | Fixed |
| V-15 | Admin lists | Spinner while loading | `RecordStream` | M04 | `_ListSkeleton` | Widget test only |  | Fixed |
| V-16 | Forms | Keyboard overlap unverified | Emulator floating keyboard | M02 | — | | | To verify on Redmi |
| D-1 | Dev backend | Physical phone can't reach emulators (127.0.0.1 → 10.0.2.2) | FlutterFire `automaticHostMapping` | — | Proposed only (see below) | | | Open (proposal) |
| D-2 | Session | Unreachable backend ends session as "Session expired" | Error classification in `_confirm` | M06 | Not changed: real authentication is out of scope for this task | | | Open |
| V-17 | Admin More | Sign out happened on one tap (no confirmation) | Missing `confirm` | D8 (existing) | Confirmation dialog in `_MoreTab`; test `test/features/admin/admin_sign_out_test.dart` | AVD | — | Fixed |

## Preview login (local, development only)

- On only when the build is debug **and** started with
  `--dart-define=PREVIEW_AUTH=true` (exact text); otherwise off, and compiled
  out of release builds. Cannot be combined with `BACKEND=emulator`
  (startup refuses: added by the other session).
- `PreviewIdentityService`: any non-empty identifier and code/password; no
  Firebase call; session lives only in the app process; role chosen locally on
  the sign-in screen ("Preview as": Parent, Admin, Branch staff, Teacher,
  Student).
- `PreviewAcademyRepository`: synthetic read-only records; every write
  returns "Preview mode: changes are not saved." — nothing pretends to succeed.
- Badge "Preview Mode — Synthetic Data" on every route, in a reserved strip
  under the status bar.
- Real `FirebaseIdentityService`, Firestore rules and Cloud Functions are unchanged.

## D-1 proposal (not applied)

In `lib/core/backend/backend.dart`, when `EMULATOR_HOST` is supplied, pass
`automaticHostMapping: false` to `useAuthEmulator`, `useFirestoreEmulator`
and `useFunctionsEmulator`. Default behaviour unchanged. Then connect with
`adb reverse tcp:9099 tcp:9099` (and 8080, 5001) and
`--dart-define=BACKEND=emulator --dart-define=EMULATOR_HOST=127.0.0.1`.
Nothing is exposed beyond the USB link.


## Verification (2026-11-27, 13:30–13:45)

- `flutter analyze`: clean. `flutter test`: 205/205 before the V-17 fix; identity and admin suites re-run green after it (+2 tests).
- Release isolation (run by the other session, `tool/verify_preview_isolation.sh`): preview strings present in the debug control build, absent from release APKs with and without `PREVIEW_AUTH=true`.
- Preview APK (debug, `PREVIEW_AUTH=true`) installed on the **AVD**: guest browsing; Journey › Sign in; "Preview as" chooser; parent sign-in with "abc" / "x" → My Family (synthetic children); child profile; sign-out dialog; admin sign-in with any text → Academy Overview; invite staff validation ("Choose at least one branch") then refusal ("Preview mode: changes are not saved."); teacher preview → full-width "being prepared" card; 360×640 dp at 1.3× text. Screenshots `docs/qa/mobile-debug-screens/E01–E15`.
- **Not verified on a physical device.** The Redmi was disconnected (not visible on USB) for the whole verification window. Keyboard overlap (V-16) remains unverified because the AVD uses a floating keyboard.

## Installing the preview build on a phone

APK: `/private/tmp/claude-501/-Users-hemanthreddy/0c92c75c-8d29-4a4f-b3ab-21fa59ee3766/scratchpad/samaveda-preview-debug.apk` (debug, preview mode on; temporary location).
1. Enable USB debugging and connect; accept the prompt; `adb devices` must show `device`.
2. `adb -s <serial> install -r <apk path>`; or rebuild with `flutter build apk --debug --dart-define=PREVIEW_AUTH=true`.
3. Open SaMaVeDa → Journey → Sign in → choose a role under "Preview as" → enter any text.
