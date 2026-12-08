# Full application validation — 2026-11-28

Branch `main` (identical tree to `feature/guest-home-integration` at
7163663/4a31ade); all changes below are uncommitted. Nothing was staged,
committed or merged.

## Automated

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 280 passed, 0 failed (baseline 276: 4 Blueprint v2 Teacher tests replaced by 5 Teacher Experience tests, +2 Teacher large-text, +1 Teacher preview audit) |
| Clickable audit (all roles) | 1,305 controls tapped, 0 failures (`clickable-control-audit.md`) |
| Firebase rules + functions (`firebase-tests`, emulator) | 74 passed, 0 failed |
| Android debug build (`PREVIEW_AUTH=true`, `CONTENT_REVIEW=true`) | Built; SHA-1 `04a8888375a2…` |
| Android release build | Built (76.0 MB) |
| Release isolation (`check_release_isolation.py`, now incl. 11 Teacher sample strings) | 0 prohibited strings; positive control: the debug build does contain them |
| Preview isolation (`verify_preview_isolation.sh`) | Control PASS; release with and without `PREVIEW_AUTH` PASS |

## Xiaomi Redmi Note 12 Pro+ (physical)

| Item | Evidence |
|---|---|
| Device | `adb devices -l`: `xowchydixwofbe95`, model `22101316UP`; `flutter devices`: Android 14 (API 34) |
| Package and signing | `com.example.hemanthreddy`; installed and new APK both signed by SHA-256 `81e5c915…75a4` |
| Install | `adb install -r` → Success; `lastUpdateTime=2026-11-28 23:49:42`; re-installed the same APK (SHA-1 `04a8888375a2`) on 2026-11-30 → Success, `lastUpdateTime=2026-11-30 10:11:32`, `firstInstallTime` 2026-11-27 unchanged (data kept, no uninstall); launched in focus, 0 Flutter errors |
| Launch | App in focus (`mCurrentFocus` MainActivity), process running, 0 Flutter errors in logcat |
| Screenshot | `full-application-screens/xiaomi-03-teacher-build.png` (23:50): Onboarding page 1 with the Preview badge, after the Teacher build; `xiaomi-04-reinstall.png` (2026-11-30 10:11): Onboarding page 2, Preview badge shown |
| Interaction | **Not tested by automation**: MIUI rejects injected taps (`SecurityException: INJECT_EVENTS`). |

### Manual phone checklist (for the owner)

1. Open the app: Splash → Onboarding. Tap **Skip**.
2. Login shows Student, Parent, Teacher, Admin, **Guest** and **Activate your account**. Open Activate, then Back.
3. **Teacher** → any email and password → **Sign in to preview**. Dashboard should read "Pranam, Vocal teacher 1 (VT-01)". Tap **Start Session** → tap a student tile (Present/Absent toggles) → scroll → **End Classroom Session** → **End Session** → "Attendance Saved". Then Students → Testchild Five → Progress / Journal / Readiness; Messages → Testparent Four; Profile → **Log Out**.
4. More → Sign out → confirm → returns to onboarding.
5. **Admin or owner** → sign in to preview → scroll Home → **Academy setup** → **Teaching structure**.
6. Guest → Home, book a demo through all five steps.
7. Student → `fresh.student@samaveda.test` / `Fresh@123`, then reopen the app: it should open Student Home directly.

## Emulator (Pixel, Android 16) — same APK

Walked Splash → Onboarding → Skip → Login (Activate row present) → Activate
→ Teacher preview sign-in. Screenshots in
`full-application-screens/emulator/`. These are emulator results, not phone
results.

## Emulator — Teacher Experience (same APK)

Preview teacher: Dashboard, Students, Schedule, Live Class, Messages and
Profile captured as `full-application-screens/emulator/t1–t6`; they match
the Figma frames listed in `../product/teacher-experience-reconciliation.md`.

## Defects corrected this round

C1–C4 in `clickable-control-audit.md`, plus: Calendar title and day numerals
matched to Figma T02.

## Parent Experience build (2026-11-30, D80)

- Tests: Flutter 291/291 (baseline 280), backend 74/74, analyze clean. Release APK 76.0 MB: 0 prohibited strings (Parent sample strings added to the list); `verify_preview_isolation.sh` all PASS.
- Xiaomi 22101316UP (Android 14, `xowchydixwofbe95`): debug APK `cdb1c9d011c6` installed with `adb install -r` → Success, `lastUpdateTime=2026-11-30 10:59:06`, `firstInstallTime` 2026-11-27 13:49:13 unchanged (data kept, no uninstall). Launched, `MainActivity` focused, 0 Flutter errors. Screenshot `xiaomi-05-parent-build.png` (10:55 install of the same code before the nav-label fix): Sign in with "Parent or guardian" and the Preview badge.
- Flutter renders of preview screens at 402×874 (widget-test fonts; icons render as boxes there): `parent-dashboard.png`, `parent-child-profile.png`, `parent-messages.png`, `parent-progress.png`, `parent-attendance.png`. Compared with Figma; fixed: right-aligned detail values, nav label clipping. Known difference: "Good Morning, Priya" wraps at 32 pt where Figma's "Good Evening, Priya" fits.
- **Not yet verified on the phone (taps):** every Parent interaction. Manual checklist:
  1. Sign in → Parent or guardian → any number and code → Dashboard "Good …, Testparent Four", Testchild Five, Today's Class.
  2. Tap Testchild Five's card → Your Family → Testchild Six → Switch to Testchild Six → Schedule shows "No Attendance Records"; switch back.
  3. Enter Live Classroom → Join Now → "Not available yet".
  4. Progress tab scroll; Schedule → Request Leave → choose date + reason → Leave Request Submitted.
  5. Communication → Message → type and send → bubble appears; Profile → Settings icon → Sign Out → confirm → public app.

## Remaining

Academy decisions 1–5 and content approvals
(`../product/application-functionality-status.md`); T03–T09 need teaching
structure and data models; GU04 needs approved answers.

## Admin portal build (2026-12-01, D81)

- Tests: Flutter 305/305 (baseline 291; new `test/features/admin/admin_portal_test.dart`, 14 cases), backend 74/74 (emulator: role, branch, unauthenticated, disabled, 2-hour-old sign-in → `reauth-required`), analyze clean. Clickable audit Admin 67 controls, 0 failures; all roles 1,465, 0 failures.
- Release APK 76.0 MB: 0 of 59 prohibited strings (Admin preview strings added); `verify_preview_isolation.sh` all PASS; the preview debug APK does contain the Admin preview strings, so the scan is not blind to them.
- Visual: Flutter renders at 402 px compared with Figma (`admin-*.png` here). Remaining differences: icons are boxes in widget-test renders; "No guardian yet" tag and staff role line are not gold; A13 cards are tonal rather than outlined (shared component).
- Xiaomi 22101316UP (Android 14, `xowchydixwofbe95`): debug APK `d6168232843d` (`PREVIEW_AUTH` + `CONTENT_REVIEW`) installed with `adb install -r` → Success, `lastUpdateTime=2026-12-01 20:14:29`, `firstInstallTime` 2026-11-27 13:49:13 unchanged (no uninstall, data kept). Launched: `MainActivity` focused, process running, 0 Flutter errors or fatal exceptions in logcat. Screenshot `xiaomi-06-admin-build.png`: Onboarding with the Preview badge.
- **Not yet verified on the phone (taps):** every Admin interaction (MIUI blocks injected taps). Manual checklist:
  1. Skip onboarding → Sign in → **Admin or owner** → sign in to preview → Home "Academy Overview", Staff tile shows 2.
  2. Admissions → Testchild Four card shows a masked number → **Details** → full number and "not a confirmed class" → back.
  3. People → Testchild Three → "No guardian linked" → **Link guardian** → sheet → **Link guardian** → "Preview mode: changes are not saved."
  4. Staff → Preview Teacher → **Disable** → confirm → preview refusal message; nothing changes.
  5. More → **Activity log** (empty in preview) → back → **Notifications** → back → **Sign out** → confirm.
