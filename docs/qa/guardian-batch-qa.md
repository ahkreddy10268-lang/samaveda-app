# Batch P1 — Parent / Guardian experience QA

- **Branch:** `feature/guest-home-integration` (uncommitted work)
- **Date:** 2026-11-27
- **Environment:** Pixel 8 Android emulator; local Firebase Emulator Suite,
  project `demo-samaveda`; synthetic seed (`firebase-tests/seed.mjs`);
  debug build with `--dart-define=BACKEND=emulator`. No real project,
  billing, deployment or personal data.
- **Signed in as:** synthetic guardian `+919800000101` (two synthetic children).
- **Screenshots:** `docs/qa/guardian-batch-screens/`.

## Device journeys (Pixel 8)

| Journey | Result | Evidence |
|---|---|---|
| Phone sign-in with emulator OTP lands on My Family with both linked children and the test-record notice | Pass | `01_family.png` |
| Child profile: classes, schedule (pending), growth, practice (pending), consent | Pass after fix (see below) | `02_child_top.png`, `03_child_growth.png` |
| Consent status read live through rules (`guardianLinks` where guardianId = me): "Linked as Mother", "Not requested yet" | Pass | `03_child_growth.png` |
| Branch link from a child profile opens the public branch page; Back returns | Pass | `04_child_branch_link.png` |
| Hub pending state; "Open Discover" switches tab | Pass | `05_hub.png`, `06_discover.png` |
| Discover › Latest from the academy, › Courses (with back button); Back order: page → Discover → Family → exit | Pass | `07_discover_community.png`, `08_discover_course.png` |
| Account; Privacy and terms pending page | Pass | `09_account.png`, `10_privacy.png` |
| Sign out asks for confirmation; confirming returns to Guest Home | Pass | `11_signout_confirm.png`, `12_after_signout.png` |
| No fees shown anywhere in Discover | Pass (UI dump searched for fee/price/₹) | — |

## Issues found and fixed

| Issue | Found by | Fix |
|---|---|---|
| Musical Growth rows overflowed at 2× text on a 320 dp screen | Widget test | Rows wrap to two lines (`child_profile_screen.dart`) |
| Status labels sat next to dimension names instead of right-aligned | Pixel 8 screenshot | Row container given full width so the wrap spans the card |

## Automated results

| Suite | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 193/193 pass (6 new guardian tests; guardian sign-out test updated for the confirmation) |

## Not verified / known limitations

- Figma frames were not re-inspected (Figma MCP sign-in pending).
- Text scaling and 320 dp width verified by widget test only, not on device.
- iOS not run.
- `AdminPage` back button reports a full-width accessibility node (existing
  component; the visible target is the 48 dp square). Logged for the admin
  batch.
- The "no children linked" state was verified on device in the earlier QA
  closure (`docs/qa/backend-foundation-qa.md`, screenshot `10`), and by
  widget test here.
- Hub, schedule, attendance, practice and consent capture remain pending on
  academy decisions 2, 4 and 5 and on missing backend capability.
