# Phase 1 batch 3 — per-role visual pass

Each role's tab roots are rendered with the real fonts by
`EXPORT_SCREENS=1 flutter test --update-goldens test/tools/` (into
`build/screens/`, not committed) and compared with the canonical Figma frame
on page "★ SaMaVeDa — App (canonical, build from here)".

Result per screen: **Matches** · **Minor** (copy, spacing or a detail) ·
**Major** (structure, missing or extra section) · **No frame** · **Figma wrong**.
"Fixed" means the difference was fixed in this batch and re-rendered.

The "Preview Mode — Synthetic Data" pill drawn on Figma frames shows only in
preview builds; it is not a difference.

## Guest (D73 Guest theme kept)

| Screen | Figma frame | Before | Now |
|---|---|---|---|
| Home | 12727:1542 | Matches (goldens) | Matches |
| Courses | 12723:1543 | Minor: no subtitle; "Our Branches"; no "Not sure which course?" card | Fixed |
| Events tab | 12723:1673 | Major: tab opened the Community Hub (older archived flow) | Fixed (D98): Events screen, empty card as Figma |
| Community | 12724:1555 | Major: "Community Hub" title/subtitle, Academy Moments banner, icon + small CTA, one link | Fixed (D98). Moments grid stays in content-review builds only (D75) |
| My Journey | 12727:1696 | Major: extra "Offers You", "Common Questions", WhatsApp line; old hero and sign-in copy | Fixed (D98) |

Kept on purpose:
- Guest buttons are Material buttons styled to the Guest frames (D73); they
  stay and are counted in the design-lint baseline.
- Course cards show the approved course photos where Figma draws
  "Approved course photo" placeholders.
- Figma's "When events/posts are approved" layout-only sections are not
  built (layout notes, not content).
- Figma Guest CTAs are gold-300/maroon; code is the gold-700 Button component
  (D94). Figma needs the update.

## Entry and sign-in

Entry screens already have light goldens checked against Figma
(`test/features/entry/goldens`: welcome, choose sign-in, phone, code,
staff, not linked, student access, activate parent).

| Screen | Figma frame | Result |
|---|---|---|
| Sign in — choose role | 12738:1572 | Matches. Figma wrong: role icons are emoji glyphs (♪ 🎓 ⚙️); code uses the bp/NavRow icon discs. Figma's back button is the system Back here (D77). |
| Phone, code, staff, not linked, student access, activate parent, welcome | G02–G05, 12738:* | Matches (goldens unchanged) |

Code changes: the identity screens' "Change number", "Resend code" and
"Set or reset your password" are `SvTextAction` (no Material buttons left in
Entry). `SvTextAction` now shows and announces its disabled state
("Resend in 30s" reads as secondary text, not a live link).

## Student (batch 3)

Compared against the canonical frames Home 12740:1542, Learning 12740:1647, Practice 12740:1721, Growth 12740:1780 and Me 12741:1542. Renders come from `test/tools/screen_export_test.dart`.

| Tab | Gap | Severity | Outcome |
|---|---|---|---|
| Home | Archived Dashboard; Figma shows the Namaste greeting, academy feed, riyaz card, Today, Musical Growth and Shortcuts | Major | **Kept by D87.** The owner needs to decide whether Home moves to the canonical frame. |
| Learning, Me | Bp rows, headers, toggles, empty and pending cards were hand-built | Minor | Fixed: `bp_kit` now delegates to SvNavRow, SvSectionHeader, SvToggleRow, SvEmptyState and SvPendingCard. Sign out is an outlined pill. |
| Practice | Timer card was white with a maroon pill; Figma uses the brand-fill hero with a gold action | Major | Fixed: brand fill, r24, accent eyebrow, gold SvPill. The Shruti drone and Swara keyboard (D91) are not in the frame; kept. |
| Growth | "How it works" set in sans; Figma uses the serif card title | Minor | Fixed. The icons sit in maroon circles, where Figma uses bare glyphs; kept for contrast. |

`SvNavRow` gains `iconData` and `trailing`, so Bp menu rows can use it.

## Parent (batch 3)

Compared against P01 Family 12704:1808, P05 Hub 12704:2050, P06 Discover 12704:2102 and P07 Account 12704:2211.

| Tab | Gap | Severity | Outcome |
|---|---|---|---|
| Family | Child names and initials in sans; Figma uses the serif card title | Minor | Fixed (SvType.cardTitle). The preview course lines say "Carnatic Vocal — Foundation"; Figma says "Vocal". This is debug preview data only. |
| Hub (real family) | "Academy Messages" with "No Messages" and a "Message Teacher" button that only led to "unavailable" | Major | Fixed to P05: "Family Engagement Hub", subtitle, "The Hub opens soon" card, "Open Discover" switches tab. Notifications stay in Account. The debug sample hub is unchanged (release builds strip it). |
| Discover | Extra "Our teachers" row; About title truncated | Minor | Fixed: row removed (matches P06 and Guest D98); "About SaMaVeDa Music Academy". The Discover tab is shared by every role. |
| Account | Identity card with an icon and a sans title; branch subtitle | Minor | Fixed: serif title, no icon; "Find the branch your child attends". |
| Account | Extra "Help and support", "Events" and "Waiting list" rows (D90) | Minor | Kept: they are live features with no Figma frame yet. **Figma update needed.** |
| Account | Phone shown unformatted (+919800000101), where Figma groups it as +91 98000 00101 | Minor | Kept. This is a formatting helper for batch 5 (copy). |

## Teacher (batch 3)

Compared against T01 Today 12705:2423, T02 Calendar 12705:2528, T05 Students 12705:2699, T10 Families 12705:2973 and T12 More 12705:3106. The renders use a real teacher with an empty class repository, as a new teacher sees it in production. The exporter used to render the debug sample.

| Tab | Gap | Severity | Outcome |
|---|---|---|---|
| Today | Real teachers saw "Pranam, {name}", quick tiles, a "No batches" line and a quote card | Major | Fixed to T01: "Pranam", "Teacher · {branches}", SvHeroCard "No classes assigned yet", "Today's work" pending cards, "Academy notices" row to Discover. When classes exist, they list under "Today's classes". The debug sample keeps its archived layout. |
| Calendar | "Today's Schedule", single-letter chips, "No Classes Today" with dead CTAs | Major | Fixed to T02: "Calendar / This week", Mon–Sun chips, "No classes this week" card and footnote. A day with no classes in a busy week still says "No classes on …". |
| Students | No title; "Contact Academy Administration" CTA | Major | Fixed to T05: title, "Students assigned to you", "No students assigned yet". Search (SvField) shows only when there are students; Figma draws it on the empty state. **Figma update needed.** |
| Families | "No Messages Yet / Enjoy your free time!" with rows that went nowhere | Major | Fixed to T10: "Families / Family Engagement Hub", "No conversations yet", "Announcements to a class" pending card. The live inbox (D90) is unchanged. The pending text "Needs classes and a messaging backend." is Figma copy and is flagged for batch 5. |
| More | The profile card has an icon and chevron (it opens the profile) | Minor | Kept: it is a working link. |
| Today | SvPendingCard uses an info icon; Figma uses a feature icon | Minor | Kept; component-level. |

## Admin (batch 3)

The canonical frames are A01 12706:2861, A02 12706:2961 and A04 12706:3102. **D81 (owner decision)** builds Admin from the refinement frames instead: Home 12714:1643, Admissions and People 12722:1543/1617. The code matches the D81 frames, so their layout stays.

| Tab | Gap | Severity | Outcome |
|---|---|---|---|
| Home | A01 shows four counts plus Academy setup and Activity log; code shows the D81 Academy Overview (hero, Live overview, pipeline, recent enquiries, branches, quick actions) | Major | **Kept by D81.** The owner needs to decide between A01 and the D81 frame. |
| Admissions | A02 has filter chips and enquiry rows; code has a D81 summary strip, enquiry card with Start admission / Details, and status chips | Major | **Kept by D81**; owner decision as above. Buttons moved to SvPill (Start admission filled, Details outlined). |
| People | Selected segment was the M3 tonal gold; the FAB had a dark outline and elevation; names in sans | Minor | Fixed: SvTheme gains SegmentedButton (brand-filled selected) and FAB (brand pill, flat) themes; RecordTile names on the serif card title. A04 uses filter chips and a full-width pill, while D81 uses a segment and a FAB; kept per D81. |
| Fees | "Add a fee" and "Record payment" were the gold demo CTA (BrandButton) | Minor | Fixed: brand SvPill. Gold stays reserved for "Book a Free Demo Class" (D94). |
| Fees, Make-ups | Material Filled/Outlined buttons for Record payment / Undo / Confirm / Decline | Minor | Fixed: SvPill filled or outlined. Dialog actions stay Material dialog buttons. |
| More | Matches the AM01 sections (D84) | — | No change. |

## Batch 4: states

- **Skeletons.** List-loading spinners in Family (schedule, growth, fees, absence, practice), Events, Teacher Calendar and Messages (inbox, threads, staff lists) now use `SvSkeleton`. It pulses, is static under Reduce Motion and announces "Loading" once. Busy spinners inside buttons stay. Test: `teacher_classes_test.dart` "a loading week shows the skeleton".
- **Offline strip (M06).** Admin and Parent already had `OfflineFrame` (D89). Teacher now has it too: `FirestoreClassRepository` routes its two read streams (sessions, roster) through the same read-only `SavedDataTracker`, with no write, collection or rule changes. Student still reads no live academy records, so it has no strip (D89).
- Not covered by a widget test: the Teacher `OfflineFrame` switch in `session_gate.dart`, because it needs a Firestore-backed repository. The tracker itself is covered by the D89 tests.

## Batch 5: copy (audit section G)

| Item | Before | After |
|---|---|---|
| Times | `5:30 pm`, `7:00 am` in teacher classes, messages, quiet hours and the gallery | `5:30 PM`, `7:00 AM`, matching the dominant "9:30 AM" style. Gallery goldens regenerated for this text change only. |
| Currency | `Rs 200` (debug parent sample) | `₹200` |
| Phone on Parent Account | `+919800000101` | `+91 98000 00101` (reuses `formatMobile`) |
| Teacher Families pending card | "Needs classes and a messaging backend." | "Opens when classes and the Hub are set up." |
| Mridangam / Veena / unverified claims / invented emails and landline | — | Already removed in batch 1; a fresh scan of `lib` finds them only in code comments that explain the correction. |

**Owner decisions still open (unchanged):** "Vocal & String Disciplines" and "GURU-SHISHYA PARAMPARA" copy (batch 1 flags). Class names `GuruWorkspace` and `AboutSaamaveda` are code identifiers, not visible text.

## Batch 6: accessibility and motion

- **Guideline tests.** `test/a11y/role_guidelines_test.dart` opens every tab root of Guest, Student, Parent, Teacher and Admin at text scale 1.0, 1.3 and 2.0 (15 tests). Each checks the Android tap-target (48), labelled tap-target and text-contrast guidelines, and that no layout exception (overflow) is thrown. It renders the same screens as the exporter (`roleScreens()` in `test/tools/screen_export_test.dart`).
- **Tap target 44 → 48.** The one failure was Student Practice "Change Sa" (SvTextAction, 44 high). `SvTarget.min` is now 48: Figma draws 44 (iOS), and accessibility wins over Figma. Goldens regenerated for this reason only: gallery light/dark and entry welcome/staff light/dark (text actions 4 px taller). **Figma update needed** (target minimum 48).
- **Motion.** `AppMotion` is removed. The app fade route, splash intro and onboarding paging/dots use `SvMotion` (slow 400 → 450 ms, normal 250 → 200 ms, curve → `SvMotion.emphasized`). Reduced-motion handling is unchanged.

## Batch 7: final gate

- `flutter analyze`: no issues. `flutter test`: 619 passed, 5 skipped (opt-in exporter), 0 failed.
- Release isolation (`flutter build apk --release --target-platform android-arm64` + `tool/check_release_isolation.py`): 0 prohibited strings.
- Phone: **not checked.** No device was attached (`adb devices` empty). Run `tool/install_phone.sh` and check logcat when the phone is connected.

### Design-lint allow-list: not empty, justified

550 hits in 78 files (Phase 0 baseline: 1,303).

| Group | Hits | Why it stays |
|---|---|---|
| Guest, booking, onboarding, `core/theme` | 154 | D73/D94: Guest keeps the old theme, its Material buttons and its token definitions. Approved exception. |
| Student and Parent blueprint kits (`student/blueprint`, `guardian/blueprint`) | 189 | Mostly off-grid gaps (6, 10, 14, 18) and the Bp colour constants the Figma Blueprint draws. Snapping them changes the drawn layouts, so each needs a visual check per screen. Material buttons are mainly Material dialog actions. |
| Other role and shared screens | 207 | Same off-grid gaps, dialog `TextButton`/`FilledButton` actions, and a few font sizes inside admin/event cards. |

The next shrink is per screen: decide each off-grid gap against Figma, then move dialog actions onto an Sv dialog component (none exists yet).
