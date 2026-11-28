# Complete mobile device validation

## Device

| Item | Value |
|---|---|
| Phone | Xiaomi Redmi Note 12 Pro+ 5G, model `22101316UP`, Android 14 (API 34) |
| adb serial | `xowchydixwofbe95` (USB) |
| Also attached | `emulator-5554` (Android 16 AVD), which is **not** the phone |
| Installed package | `com.example.hemanthreddy`, versionName 1.0.0, **versionCode 2** |
| Update method | `adb install -r` every time. `firstInstallTime` stayed 2026-11-27 13:49:13, so the app was never uninstalled and its data was kept. |
| Final phone build | `flutter build apk --debug --dart-define=PREVIEW_AUTH=true` (`build/app/outputs/flutter-apk/app-debug.apk`, debug signing key, same as before) |

**Limitation.** The phone refuses adb input injection ("INJECT_EVENTS"), although "USB debugging (Security settings)" was reported as switched on. The MIUI setting usually needs to be toggled, the cable replugged, and sometimes the phone restarted. So no tap, scroll or typing was driven on the phone. Phone evidence is limited to screens reachable by launching a build:
- Splash and onboarding, via `REPLAY_ONBOARDING_EVERY_LAUNCH`.
- Each role Home, via a debug `PREVIEW_ROLE` build.

All are above the fold.

## Verified on the physical phone

| Check | Result | Evidence |
|---|---|---|
| Install as an update (`-r`), data kept, launches | Pass | `dumpsys package`: versionCode 2, unchanged first-install time |
| Cold launch shows the Flutter splash with the logo | Pass after ~2.7 s; **dark window for ~1.5 s first** (debug, phone in dark mode) | `phone_01_splash.png` |
| Onboarding shows on cold launch with replay on | Pass (page 1, Skip and Next visible) | `phone_02_onboarding_1.png` |
| Guest Home above the fold | Pass | `phone_03_guest_home.png` (15:50 build; this part of the screen is unchanged since) |
| Parent, Student, Teacher, Admin Homes above the fold | Pass | `phone_04…07_*.png` |
| Preview badge on every screen | Pass | All phone captures |
| Status bar and safe area | Pass: content below the status bar, badge strip reserved | All phone captures |
| `adb reverse` 9099, 8080, 5001 set up | Done | `adb reverse --list` |

**Not verified on the phone:** taps, scrolling, Back, sign-in and sign-out, keyboard, large text, offline, Maps, booking, and backend connectivity from the phone (the shell `nc` probe was inconclusive).

## Verified on the emulator only (Android 16 AVD)

| Check | Result |
|---|---|
| Guest Home full scroll; branch pills; discovery rows | Pass |
| Preview sign-in for Parent, Student, Teacher and Admin; each Home scrolled; sign-out via Account/Me/More | Pass |
| Our gurus opens from Home; the in-screen Back and system Back return Home | Pass |
| Branch detail → "Open Gachibowli in Maps" → Google Maps at "Gachibowli, Hyderabad" | Pass |
| Booking with preview (no backend): honest "Request Not Sent… nothing was saved" | Pass |
| Booking against the local Firebase Emulator Suite: "Request Received", server reference **SMV-N6VFFM** | Pass |
| Keyboard: details form CTA stays above the keyboard | Pass (the emulator's floating keyboard covers the field edge; that is an emulator setting) |
| Parent sign-in validation ("Enter any text to preview") | Pass |

## Automated

| Suite | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 224 passed, plus 1 new preview test (225) |
| Firebase rules and functions (`firebase-tests`, `npm test`) | 74 of 74 passed, emulators on 127.0.0.1 |
| `tool/verify_preview_isolation.sh` | Pass: the debug control build contains preview code; the release builds (with and without `PREVIEW_AUTH`) contain none |
| Android debug build | Pass |
| Android release build | Pass (37.5 MB) |

Large text (2×, 320 dp) and overflow are covered by widget tests for the Guest, Parent, Student and Teacher Homes. Offline behaviour (D32) is covered by the existing session tests.

## To finish on the phone

Make input injection work. Toggle "USB debugging (Security settings)" off and on, replug USB and accept the prompt, and restart the phone if needed. Then run the same driven pass used on the emulator: taps, Back, sign-out, keyboard, `font_scale 1.3`, airplane mode, Maps and a backend booking with `--dart-define=BACKEND=emulator --dart-define=EMULATOR_HOST=127.0.0.1`.

## Update 2026-11-27 (Figma Home look, second device attempt)

- **Phone** (`22101316UP`, Android 14, `xowchydixwofbe95`) is detected by adb; `flutter devices` listed only the emulator. Input injection is **still blocked** (`INJECT_EVENTS` SecurityException) after the setting was toggled, so no driven phone pass was possible. It likely needs a phone restart or the Mi-account/SIM requirement for the MIUI setting.
- **Phone-verified:** `-r` update (versionCode 2, first-install time unchanged); Guest Home in the new Figma style above the fold (`docs/qa/figma-home-screens/phone_guest_home.png`).
- **Emulator-verified:** all five Homes restyled (`emulator_*_home.png`), Courses, Events, Community, About, branch detail with the map card, Our gurus.
- **Dark launch gap (C1):** release build installed on the phone and launch frames sampled. The one dark frame is the Xiaomi launcher dimming its own home screen during the open animation, not the app window; the app's first frame is blush `#FFF8F6`. The native window colour was aligned to the new canvas. Debug builds still pause longer (JIT).
- **Backend:** 74 of 74 pass. **Release APK:** builds (71.6 MB); preview isolation PASS for both release variants.

## Update 2026-11-27 (Admin / Courses / Events batch)

- adb sees the phone; input injection is still blocked, and the screen was asleep and locked when the update finished, so **no new phone screenshots** were taken. The build installed with `-r` (versionCode 2, first-install time unchanged).
- **Phone-verified this batch:** none beyond the install. **Emulator-verified:** Admin Admissions, People, Staff; Courses band; Course detail strip; Events → branches → Back. **Tests:** 225 pass; analyze clean; Firebase emulators stay stopped (no backend code changed).
