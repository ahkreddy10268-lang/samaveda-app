# Student functionality audit

Date: 2026-11-28. Scope: the Student app built from the Figma "AcademyOS — Student Experience v1.0 • Product Blueprint" (`docs/product/figma-to-flutter-mapping.md`) in three experiences:

- **Fresh:** debug preview, newly admitted.
- **Established:** debug preview, several months of synthetic history.
- **Real:** a real account, with only its own data.

## Method

`test/features/student/clickable_audit_test.dart`:

- **What it taps:** every enabled interactive control (InkWell, button, IconButton, Switch, popup menu) on the five tab roots and the 16 module roots.
- **How:** each control is tapped once, from a freshly opened page, and must raise no exception (crash, overflow or missing route).
- **Deeper flows:** these have their own tests:
  - `blueprint_modules_test.dart`: no student route reaches a payment screen (static check), the fee notification has no payment buttons, and Me › Membership and fees is pending;
  - `practice_test.dart`: the practice timer survives a restart, counts by stored start time, and for sessions over 3 hours asks for the minutes or discards;
  - module roots in preview and real mode;
  - no sample value in real mode.
- **Large text:** the same file checks every root at 2× text on a 360 dp screen.

| Experience | Controls tapped | Result |
|---|---|---|
| Fresh | 259 | Pass |
| Established | 357 | Pass |
| Real account | 244 | Pass |

Counts as of 2026-12-08 (D87): five canonical tabs (Home · Learning · Practice · Growth · Me) and 13 module roots. They are lower than the 2026-11-28 run (294 / 425 / 252) because the Membership, Fee Status and Review Payment modules were removed from the student routes. Every tap now also asserts that no archived fee, membership or payment screen opens.
| Large text (2×, 360 dp), Fresh and Established | all roots | Pass |

## Defects found and fixed by the audit

| # | Where | Defect | Fix |
|---|---|---|---|
| 1 | Membership card (Expiring/Expired badge) | Header row overflowed 13 px | Title and badge shrink (`Flexible`, `FittedBox`) |
| 2 | Security › "Dashboard (2FA on)" | Score row overflowed 2.5 px | "View Recommendations" moved under the score |
| 3 | Feedback detail #FB-2847 | Badge row overflowed 9.8 px | Row became a `Wrap` |
| 4 | Certificates › Achievements chip | Badge row overflowed 31 px | Row became a `Wrap` |
| 5 | Every key/value row (large text) | Label could not shrink (56–80 px) | Label and value both flexible; value stays right-aligned |
| 6 | Attendance calendar (large text) | Day cells, month header and legend overflowed | Cells scale down; header and legend flexible |
| 7 | Trend bars (large text) | Labels overflowed 213 px | Each column expands; label scales down |
| 8 | Profile parent rows, Downloads storage card, Certificate QR badge (large text) | Overflow | Flexible text |
| 9 | All pushed pages (earlier batch) | Crashed reading Student data | Active scope registered by the shell |

## Behaviour of controls by kind

| Kind | Preview (Fresh / Established) | Real account |
|---|---|---|
| Navigation (tabs, menu rows, cards, back) | Opens the mapped Figma screen | Same; history screens show their Figma empty state |
| Filters, chips, search, sort | Filter the sample lists | Lists are empty; controls still respond |
| Sheets and dialogs | Open with Figma wording; Cancel and Back close them | Same |
| Forms (leave, ticket, feedback, password, profile) | Validate, then Review/Confirm, then a simulated result | Validate; the final action says "Not available yet" |
| Payments, downloads, uploads, 2FA, device actions, delete account | Simulated Figma sequence. Failure screens are reachable: Net Banking, a ticket subject containing "fail", a High-priority bug, the first upload; 2FA code 528194 | "Not available yet"; never a fake success |
| Log Out | Real sign-out to the Guest entry | Real sign-out |

## Not functional by design (blocked)

These are blocked until the academy decides and a backend exists:

- real payments, invoices and receipts;
- attendance records and leave approval;
- certificate issuing and verification;
- file downloads and audio playback;
- support tickets and feedback storage;
- 2FA, devices and password change for students;
- notifications delivery.

## Release isolation

`tool/check_release_isolation.py <apk> [--emulator-backend]` searches the compiled `libapp.so` for 30 preview-only strings, in UTF-8, Latin-1 and UTF-16. The strings are:

- names and IDs: Ananya Sharma, Guru Lakshmi, Kochi;
- reference numbers: transaction, invoice, ticket and feedback IDs;
- ₹ amounts and the 75 % policy;
- the invented support phone number and email;
- both preview credentials;
- "Preview Mode", "Preview state", `PREVIEW_AUTH`, `10.0.2.2`.

| Release build | Before this batch | After |
|---|---|---|
| No backend (default) | 1 ("Ananya" — the Guest community draft "Ananya's Violin Solo") | **0** (the check now looks for "Ananya Sharma"; the Guest draft is separate Guest content) |
| `BACKEND=emulator` (Student reachable) | 8 (Ananya Sharma, Guru Lakshmi, Lakshmi Gurukkal, TKT-1042, FB-2847, Kochi, Preview state, and 10.0.2.2, which is expected) | **0** (apart from the expected 10.0.2.2) |

How:

- `StudentData.synthetic` and `history` are `!kReleaseMode && …`. In release builds they are compile-time false, so the compiler drops every sample branch and the fixtures.
- Attendance sample data is read only through `synthetic`.
- The preview credentials live only in `PreviewIdentityService`, which is unreachable in release.
