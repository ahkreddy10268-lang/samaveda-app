# Student experience design critique

Date: 2026-11-27. Reviewed as an independent design director from emulator screenshots of the Flutter build (`docs/qa/student-experience-screens/emulator_*.png`) and the Figma page "SaMaVeDa — Student Experience Complete" (`12737:1542`).

## Cycle 1: blueprint versus product

| # | Finding | Severity | Resolution |
|---|---|---|---|
| 1 | The blueprint's "Dashboard / Home" is a profile hub with invented stats: 92 %, a 7-day streak, 20 lessons, 1 certificate. Copying it would show fake progress on day one. | High | Home leads with Discover, then a practice hero that a new student can act on today. The stats are removed (D61, D62). |
| 2 | 60 % of the blueprint is payments, security and tickets, none of which the academy has approved. | High | Pending or empty states with "waiting for…" lines; no forms that pretend to work (D63). |
| 3 | The blueprint nav (Home · Progress · Schedule · Messages · Profile) clashes with the academy's vocabulary and has no Messages module. | Medium | Home · Learning · Practice · Growth · Me (D61). |
| 4 | There was no entry point for Students: the old sign-in only said "arranged through the academy". | High | Welcome, role chooser and Student access with useful next steps (D58, D59). |
| 5 | "Activate" for staff and parents was invisible. People with an invitation had no explanation. | Medium | Per-role activation guides that match the real backend (D60). |
| 6 | Musical Growth showed six "No observations yet" rows with no meaning. | Medium | The Growth tab explains how observations work and gives each area a one-line meaning. A detail page per area. |

## Cycle 2: the built screens

| # | Finding | Severity | Resolution |
|---|---|---|---|
| 7 | Home "Shortcuts" repeated "Learning", which is already a bottom tab. | Low | Replaced with Certificates, matching the blueprint's Quick Services minus Fees. |
| 8 | The Welcome screen leaves empty space under the visitor card on tall phones. | Low | Accepted: the two groups are the whole decision, and filling the space would add noise. |
| 9 | The Me tab shows "Privacy and terms" twice (Settings and the shared Privacy section). | Low | Accepted for now; the shared account section is common to all roles (D8). Revisit when Settings grows. |
| 10 | The greeting says "Namaste" without a name: real names come from student records that don't exist yet. | Low | Accepted; the session label shows on Me. |
| 11 | Pending cards dominate the Learning and Practice tabs. | Medium | Each tab leads with something real: approved courses on Learning, the working timer on Practice. |
| 12 | Large text (2× at 320 dp): the day strip and shortcut grid could clip. | Medium | The day strip wraps and the grid tiles grow in height. Tested with no overflow. |

## Persona checks

| Persona | Verdict |
|---|---|
| Newly admitted student | Can do something real (practise), browse courses and gurus, and see what is coming. Nothing fake. |
| Daily returning student | Discover first, then today's class; quick to scan. Limited until schedules exist. |
| Practising student | The timer and history work offline, on the phone only. |
| Checking Musical Growth | Six areas with clear meaning; no marks. |
| No class assignment | Every section says what it waits for. |
| Large text | Wraps without clipping in tests; still needs a manual check on the phone. |

## Consistency with Guest

Same tokens as Guest (D48):

- Blush canvas, maroon gradient hero, gold CTA.
- Cormorant headings, Manrope body.
- `NavRow`, `BrandEmptyState`, `PendingFeatureCard`, `HomeCard`.

The Welcome visitor group uses the Guest maroon button; the member group uses the hero gradient.

## Cycle 3: Fresh vs Established (2026-11-28, blueprint build)

Screenshots: `docs/qa/student-experience-screens/emulator_fresh_student_home*.png` and `emulator_established_student_home*.png` (emulator). Phone screenshots are pending the owner's sign-in.

### Fresh Student

| Question | Finding | Action |
|---|---|---|
| Welcomed? | The blueprint Home has no welcome element | Added one notice in the existing Membership `RenewalNotice` style under the profile card, with a "NEW STUDENT" badge (D70) |
| Enrollment clear? | Course, batch and branch shown; the teacher is not yet assigned | "Teacher: Awaiting assignment" instead of a sample guru |
| How to begin? | The notice points to Schedule and Messages; the quick services work | — |
| Empty states helpful? | Progress, Messages, Certificates, Achievements, Downloads, tickets and feedback use the blueprint's empty states with actions (View Schedule, Browse Courses, Create a Ticket) | — |
| Stats | "0" attendance would read as a failure | Attendance and Streak show "—" with "No classes yet" / "Not started" |
| **Open gap** | Membership and Fee Status show the blueprint sample (months of installments, enrollment history), because the blueprint has no new-student fee or membership frame | Design query to the owner: confirm a first-installment state or approve leaving fees out for new students |

### Established Student

| Question | Finding | Action |
|---|---|---|
| Important information immediately visible? | Stats, enrollment and quick services sit above the fold, exactly as in Figma | — |
| Too dense? | The Home is long (six menu rows), as designed | Kept; it is the Figma hierarchy |
| Personal? | Photo, name, ID and the guru are shown | — |
| Achievements/certificates only with data? | Yes; driven by `history` | — |
| Large text | Rows broke at 2× text | Fixed (audit defects 5–8) |

### Side by side

Both use the identical blueprint components, kit and five-tab navigation; only the data differs.

A regression found during the comparison: right-aligned values in key/value rows had drifted to the middle after the large-text fix. Corrected, so values are right-aligned again.
