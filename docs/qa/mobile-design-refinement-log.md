# Mobile design refinement log

Branch `feature/guest-home-integration`, 2026-11-27, uncommitted. Each entry says what was seen, what changed, and how it was checked.

## Cycle 1 — five-role Home redesign

| Change | Evidence |
|---|---|
| Five distinct Homes, shared `home_widgets.dart` and `RoleShell`; Figma page `12713:1542` | `docs/product/home-screen-redesign.md`; 213 tests |
| Branch pills stretched full width, so sized by padding | Phone, then emulator screenshots |
| Hero titles starting with a numeral moved the count to the body (D40) | Emulator re-capture; Figma synced |
| Discovery rows renamed so they don't duplicate tab labels (D42) | Tests; Figma synced |
| Preview repository returned an unmodifiable list, crashing admin People; now a copy | `role_homes_test.dart` |

## Cycle 2 — Guest journey and launch flow

| Change | Evidence |
|---|---|
| **Branch location:** "Open {branch} in Maps" (confirmed locality; address, directions and phone only when verified) | `guest_journey_test.dart`, all five branches. Emulator: Google Maps opened `query=Gachibowli, Hyderabad`. |
| **Our gurus (GU03):** honest unavailable state; from Home, About and Discover; Back returns Home | Tests; emulator screenshot; Figma `12717:1543` |
| **Guest Home tab** now keeps its own page stack, so pushed pages keep the bottom bar | `widget_test.dart` back navigation |
| **`REPLAY_ONBOARDING_EVERY_LAUNCH`:** debug-only compile-time flag; completion still saved; session resolved afterwards | `onboarding_replay_test.dart`; phone showed onboarding on cold launch |
| **`PREVIEW_ROLE`:** debug and preview only, starts signed in as a role, so the phone could be reviewed without touch input | `preview_mode_test.dart`; phone Home captures; release scan shows no preview strings |
| **Launch window:** force-dark disabled, ivory window everywhere | Phone frames: the dark interval remains on the debug cold start (open) |
| **Emulator services** bound to `127.0.0.1`, not `0.0.0.0`, so they are not exposed to Wi-Fi | Backend tests 74/74; `lsof` shows loopback |
| **FlutterFire `automaticHostMapping: false`:** `EMULATOR_HOST=127.0.0.1` now works for a USB phone with `adb reverse` | Analyze. The emulator AVD booking succeeded (reference SMV-N6VFFM). The phone transport was not proven (see validation). |
| **Build number** 1.0.0+2, so the phone update is visible as versionCode 2 | `dumpsys package` |

## Cycle 3 — what is still open

C1 dark launch interval (release check pending), C7 Our gurus emptiness, C8 branch photos, C9 Student and Teacher primary action, C12 pipeline labels, C13 back-button semantics width. See the critique.

## Cycle 4 — Figma Home look (user-supplied Guest-page frames)

| Change | Evidence |
|---|---|
| New palette (blush canvas, blush card/tonal fills, maroon gradient hero, gold `#F5C752` CTA with maroon text); shared `HomeHeroCard` (eyebrow), `HomeTonalButton`, `HomeIconTile`, `HomeCard`, section eyebrows | Emulator, all five Homes; 225 tests |
| Guest Home: inset hero card, fact strip (3 courses / 5 branches / free demo), full-width course cards, two-up branch cards, closing card | Phone (top), emulator (full) |
| Branch detail: abstract map card, no address invented; Our gurus: verified "What they teach" card (C7, C8 partly) | Emulator |
| Figma copy not used where it conflicts with verified facts (Bengaluru campuses, named teachers, counts) | Review of frames `12710:*` |

## Cycle 5 — Admin, Courses, Events, Community, About (2026-11-27)

Figma page `12717:1542` (frames below), Flutter, tests (225 pass, analyze clean).

| Screen | Previous state | Figma frame | Flutter change | Checked |
|---|---|---|---|---|
| Admin Admissions | Cramped tile with a text "Start admission"; no overview | `12722:1543` | Pipeline `SummaryStrip`; enquiry card with tags and a full-width Start admission; fuller empty text | Emulator |
| Admin People | Plain rows; "No guardian" as a faint chip | `12722:1617` | Initial discs, course tags, strong "No guardian" chip | Emulator (Students tab) |
| Admin Staff | Plain rows; no role overview; permission rule invisible | `12722:1687` | Role `SummaryStrip`, initial discs, "Admins only" note | Emulator |
| Courses listing | Cards then a branches card; ended without a next step | `12723:1543` | "Not sure which course?" band with the demo CTA | Emulator |
| Course detail | Hero then branch list | `12723:1623` | At-a-glance strip (5 branches, free demo, 3 courses) | Emulator |
| Events (empty) | One CTA | `12723:1673` | Added "See our branches" (Back returns to Events) | Emulator |
| Event detail (when approved) | Existing frame had invented events | `12724:1720` (layout only) | No change; kept honest | Tests |
| Community | Existing; empty state already linked to Events | `12724:1555` | No change needed | Emulator |
| About | Existing; already links gurus, courses, branches | `12724:1604` | No change needed | Emulator |

Wording corrected in Figma after checking the code: no "Where to learn Vocal" and no "three courses across five branches" claim, because per-branch courses are unverified.
