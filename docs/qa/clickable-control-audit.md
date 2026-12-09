# Clickable control audit

Run 2026-11-28 on `main` (working tree, uncommitted); rerun after the Teacher Experience build (D79). Two layers:

1. **Automated tap-everything audit.** On every tab root (and every Student
   module root), each enabled `InkWell`, button, `IconButton`, `Switch` and
   popup menu is tapped once from a freshly reset page; any exception fails
   the test. Files: `test/features/student/clickable_audit_test.dart`,
   `test/features/role_clickable_audit_test.dart`.
2. **Outcome tests.** The important controls have tests asserting the
   destination, data or state change, validation, confirmation and back
   behaviour (booking, sign-in, admin forms, session gate, role tabs).

## Results

| Experience | Controls tapped | Failures |
|---|---|---|
| Guest (5 tabs) | 102 | 0 |
| Teacher — real account (5 tabs, Teacher Experience) | 58 | 0 |
| Teacher — preview sample (5 tabs) | 80 | 0 |
| Parent (5 Figma tabs, one linked child, D80) | 69 | 0 |
| Parent preview (Figma sample) | 118 | 0 |
| Admin (5 tabs, preview repository; D81) | 67 | 0 |
| Student — Fresh preview | 294 | 0 |
| Student — Established preview | 425 | 0 |
| Student — real account | 252 | 0 |
| **Total** | **1,465** | **0** |

Static scan: no empty handlers (`() {}`) in `lib/`; the only `onPressed:
null` is the deliberately disabled "Give consent" (P09, decision 2).
Preview-only actions in the Student blueprint answer with an explicit
"Preview: … nothing is sent or saved" message.

## Defects found and fixed in this audit

| # | Defect | Fix | Test |
|---|---|---|---|
| C1 | "Activate your account" unreachable after Welcome was removed (D77) | Row on Login below Guest (D78) | `entry_flow_test.dart` "Login → Activate…" |
| C2 | Admin "Academy setup" was a static card; designed A13/A14 not reachable | NavRow → Academy setup → Teaching setup | `role_homes_test.dart` A13 |
| C3 | Parent "Not requested yet" consent led nowhere; P09 not built | Opens consent layout, button disabled | `guardian_home_test.dart` |
| C4 | Teacher Calendar/Students/Families were generic pending cards, not the v2 frames; More had no Insights or Notifications | Built T02, T05, T10, T11, T12, G10 | `role_homes_test.dart` Teacher group |

| C5 | Teacher app did not use the Figma Teacher Experience frames | Built 18 frames + 11 states (D79) | `role_homes_test.dart` Teacher group (5 tests) |
| C6 | Live Class attendance grid inherited the status-bar inset (gap above grid) | `padding: EdgeInsets.zero` | emulator screenshot `t4-live` |
| C7 | Teacher tabs overflowed at 2× text (batch status pill, profile stat grid, conversation tags) | Wrap / intrinsic rows | "Teacher tabs fit at 360 dp and 2× text" |
| C8 | Sample strings in Teacher widget code would have shipped in release | Moved into `TeacherSample`; 11 names added to the release check | `check_release_isolation.py` 0 found |

Teacher controls that are intentionally unavailable say so in a dialog
("Not available yet … once the academy sets up classes"): Plan Upcoming
Lessons, Plan Lessons, Documents, new assignment (+). Edit Profile explains
that the academy manages staff details. In preview, Save Draft, New Journal
Entry and Send say "Preview: … not saved/sent".

## Not covered automatically

- External apps (Maps, dialer, WhatsApp): tests stub the opener and assert
  the URI; the real hand-off was checked on the emulator earlier, not on
  the Xiaomi this round.
- Physical-phone taps: MIUI blocks injected input (`INJECT_EVENTS`), so
  phone interaction is manual; see `full-application-validation.md`.
