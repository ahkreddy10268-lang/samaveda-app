# SaMaVeDa Music Academy: design consistency audit (Phase 0)

Read-only audit for `docs/prompts/design_consistency_prompt.md`, run 2026-12-09 on `feature/guest-home-integration` at `0cd6e31`. **No app code was changed.**

Sources:
- the code;
- the canonical Figma file `9q3aLFM0XFYc8Di9fMVThU`, read through the Figma MCP (variables, text and effect styles, section and frame lists);
- a scratch lint script that applies the prompt's design-lint patterns.

Two parts of the prompt's Phase 0 are deferred to Phase 1 batch 1, because Phase 0 is read-only:
- `token_parity_test.dart` with a checked-in Figma JSON;
- the design-lint test itself.

---

## Summary

| Area | Finding |
|---|---|
| A. Tokens | `SvColors` (21 roles × 2 modes), spacing, radius and motion durations **match Figma exactly**. There are 3 mismatches: scrim opacity, Button Small tracking, and shadows missing in code. A **second, older token set** (`lib/core/theme/`, `AppPalette`/`AppTokens`/`AppSpace`/`AppRadius`/`AppMotion`) is still used by **57 files**, including Admin, Parent and Events screens outside the approved Guest theme (D73). |
| B. Hard-coded | **1,303 hits in 85 files** outside `lib/design_system/`. 55% are numeric `SizedBox` gaps. Student has the most (485), then Parent (274) and Teacher (183). |
| C. Duplication | There are two role kits (`bp_kit` for Student, `tp_kit` for Teacher) and a legacy `core/widgets` kit, which re-implement buttons, empty states, skeletons, fields, avatars and headers. There are **39 raw `SnackBar(` calls** instead of `showSvToast`. |
| D. Figma | All five roles now use the canonical tabs (D85–D87). There are 217 canonical frames. A frame-by-frame visual check was **not done** in this pass (see D). |
| E. States | Skeletons exist only on Student Home, Parent Home and Admin lists. Family, Events, Messages and Teacher screens use **spinners only**. **`OfflineBanner` exists but is never used.** |
| F. Dark mode | **The app ships light only** (owner decision 2026-12-07, `samaveda_app.dart:42`). Dark tokens exist and match Figma, but no screen can show them. |
| G. Copy | The CTA wording is consistent. Problems found: out-of-scope instruments (Mridangam, Veena) in preview data; 3 invented email domains; 1 invented phone number; a "Best Traditional Academy" award claim; `Rs 200` vs `₹`; mixed `am`/`AM`. |
| H. A11y | Accessibility guideline tests run in only 4 test files (entry, guest home, components, sound). Icon buttons have tooltips. 208 Material `Icons.` sit beside 533 Lucide icons. |
| I. Motion | Role screens use `SvMotion`. Splash, onboarding and the app stage cross-fade use the older `AppMotion` (150/250/400 ms, standard curve), which is not in Figma. They are gated for reduced motion. |
| J. Icons | There are **two icon families** (Material and Lucide). The most common icon sizes are 14, 16 and 18, not 20 or 24. There are **6 emoji used as icons** in Parent and Teacher screens. |

---

## A. Token parity

Figma collection "Saamaveda Design Tokens" (modes Light and Dark) and "Motion Tokens" (modes Default and Reduced Motion), compared with `lib/design_system/tokens/`.

### Colours: all 21 match in both modes

| Figma | Code | Light | Dark | Match |
|---|---|---|---|---|
| color/primary | `primary` | #5C1A1B | #E8A59F | ✅ |
| color/accent | `accent` | #B8860B | #D9A93A | ✅ |
| color/background | `background` | #FFFDF7 | #16110F | ✅ |
| color/surface | `surface` | #F5F0E8 | #231B18 | ✅ |
| color/text-primary | `textPrimary` | #2D2D2D | #F2EBE3 | ✅ |
| color/text-secondary | `textSecondary` | #8A8480 | #A39891 | ✅ |
| color/white | `white` | #FFFFFF | #1E1715 | ✅ |
| color/success | `success` | #27AE60 | #4CC27A | ✅ |
| color/error | `error` | #EB5757 | #FF7B7B | ✅ |
| color/info | `info` | #2C5B7C | #8DBBDD | ✅ |
| color/text-secondary-aa | `textSecondaryAa` | #6B6360 | #C2B8B0 | ✅ |
| color/gold-700 | `gold700` | #8B6508 | #E3B85A | ✅ |
| color/success-aa | `successAa` | #2E7D32 | #74D394 | ✅ |
| color/error-aa | `errorAa` | #C62828 | #FF8F86 | ✅ |
| color/icon-inactive | `iconInactive` | #8A8480 | #8E847E | ✅ |
| color/divider | `divider` | #EDE6DA | #382D29 | ✅ |
| color/gold-300 | `gold300` | #F5C752 | #7A5E1C | ✅ |
| color/neutral-300 | `neutral300` | #B9B2AE | #5C524D | ✅ |
| color/brand-fill | `brandFill` | #5C1A1B | #6E2B29 | ✅ |
| color/on-brand | `onBrand` | #FFFFFF | #F7E9E6 | ✅ |
| color/scrim | `scrim` | #1C0D0D | #000000 | ✅ |
| — | `accentOnBrand` | #F5C752 | #D9A93A | **Code only.** Documented as an accessibility fix: accent on brand-fill is 3.99:1. **Figma needs this variable.** |

### Spacing and radius: all match
- Spacing 0, 4, 8, 12, 16, 20, 24, 32, 48 and 64 match `SvSpace`.
- Radius none 0, sm 4, md 8, lg 12, xl 16, 2xl 24 and full 999 match `SvRadius`.

### Text styles: 11 of 12 match

| Figma style | Code | Match |
|---|---|---|
| Display, Heading 1–3 (Cormorant Bold 32/40, 28/36, 24/32, 20/28) | `display`, `h1`–`h3` | ✅ |
| Body Large, Body, Body Bold, Caption, Overline, Button, Stat Number | same names | ✅ |
| Button Small (Manrope SemiBold 12/16, **tracking 0.2**) | `buttonSmall` tracking **0** | ❌ |
| — | `screenTitle` (30/36) and nine component-internal sizes (`rowTitle`, `sectionTitle`, `meta`, …) | Code only, read from component layers. These are not Figma text styles. |

### Motion

| Figma | Code | Match |
|---|---|---|
| duration ultra-fast…very-slow (50/100/200/300/450/600; Reduced = 0) | `SvMotion` | ✅ |
| scale press 0.97, enter 0.95, celebration 1.15 | ✅ | ✅ |
| delay/stagger 50, offset/small 8, offset/sheet 320 | ✅ | ✅ |
| **opacity/scrim 0.6** | `SvColors.scrimOpacity = 0.5` | ❌ |
| scale hover/exit/hero-enter, opacity subtle/muted/visible/overlay, blur ×5, delays micro/short/medium/long, offsets micro/medium/large/slide | — | In Figma, not in code. Add only when used. |
| — | `sheetIn` 320 ms, `sheetOut` 250 ms | Code only. They come from the motion spec text, not from variables. |
| — | Design-system internals: dialog scrim 200 ms (= `normal`), toast 250 ms, skeleton pulse 900 ms | Hard-coded inside `lib/design_system`. Toast and skeleton have no token. |

### Shadows
- Figma has `Saamaveda/Card Shadow` (0 2 8, 6%) and `Saamaveda/Elevated Shadow` (0 4 16, 10%).
- **The code has no shadow token, and `lib/design_system` contains no BoxShadow.**
- Outside it, there are 2 `BoxShadow(` calls and `AppFills.heroShadow`.

### The second token system (`lib/core/theme/`)
- `AppPalette`, `AppTokens`, `AppSpace`, `AppRadius`, `AppMotion`, `AppTypography` and `AppTheme`. **57 files** import them.
- Guest use is approved (D73). Use outside Guest is not:
  - Admin: 8 files (`admin_common`, `admin_admissions`, `admin_shell`, …);
  - Parent: `guardian/presentation/*`;
  - Events: `events/presentation/*`;
  - Entry: `session_gate`, `form_page`, `role_shell` (`AppTheme.systemBars`).
- Values not in Figma:
  - `cream100` #FFF8F0, `stone100` #F5F3F0, `blush50/100/200`, `maroon600` #6A1B29, `maroon800` #4C0316;
  - `info700` **#1565C0** (Figma info is #2C5B7C), `warning700` #F57C00 (**Figma has no warning colour**).
- **Name trap:** `AppRadius.sm` = 8 while `SvRadius.sm` = 4, and `AppRadius.md` = 12 while `SvRadius.md` = 8.
- `AppMotion` (150/250/400 ms, curve 0.4,0,0.2,1) matches no Figma duration.
- `AppTokens.of()` falls back to `AppTokens.light` when the theme lacks it. The app theme is `SvTheme.light()`, which never adds `AppTokens`. So Admin and Parent screens get `ctaBackground` gold-300 with maroon text, while Guest gets gold-700 with white text: **two different "gold CTA" looks.**

---

## B. Hard-coded values (design-lint scan)

Patterns are from the prompt. Comments are excluded, and so is `lib/design_system/`. "Role" is decided by folder:
- Guest: guest, guest_home, about, branches, community, courses, discover, faculty, booking, onboarding;
- Parent: family, guardian;
- Entry: entry, identity;
- Shared: events, messages, sound.

**Total: 1,303 hits in 85 files.**

| Type | Hits |
|---|---|
| `SizedBox(height/width: <n>)` | 715 |
| `ElevatedButton/TextButton/OutlinedButton/FilledButton` | 137 |
| `EdgeInsets.*(<n>)` | 135 |
| `BorderRadius.circular(<n>)` | 93 |
| `Color(0x` | 53 |
| `fontSize:` | 49 |
| `FontWeight.` | 48 |
| `Colors.` (excluding `transparent`, 6 hits) | 31 |
| `TextStyle(` | 17 |
| `Duration(milliseconds: <n>)` | 16 |
| `BoxShadow(` | 2 |
| raw `Switch(` / `Checkbox(` | 1 |

| Role | Hits | Main types |
|---|---|---|
| Student | 485 | SizedBox 323, EdgeInsets 55, radius 44, buttons 32, Color 11 |
| Parent | 274 | SizedBox 186, EdgeInsets 35, radius 19, Color 16, buttons 10 |
| Teacher | 183 | SizedBox 149, EdgeInsets 20, radius 11 |
| Guest | 141 | buttons 55, fontSize 25, Colors 19, radius 13, FontWeight 11 |
| app/core | 104 | Color 24 (`core/theme`), FontWeight 18, buttons 15, fontSize 11, Duration 10 |
| Shared | 67 | SizedBox 46, EdgeInsets 11 |
| Admin | 38 | buttons 16, FontWeight 9, fontSize 6 |
| Entry | 11 | buttons 6, EdgeInsets 3 |

**Top 20 files**

| Hits | File |
|---|---|
| 139 | `lib/features/teacher/blueprint/tp_screens.dart` |
| 94 | `lib/features/student/blueprint/bp_attendance.dart` |
| 81 | `lib/features/student/blueprint/bp_kit.dart` |
| 50 | `lib/features/guardian/blueprint/pp_home.dart` |
| 46 | `lib/features/student/blueprint/bp_support.dart` |
| 44 | `lib/features/student/blueprint/bp_certificates.dart` |
| 42 | `lib/features/guardian/blueprint/pp_child.dart` |
| 40 | `lib/features/guest_home/presentation/guest_home_screen.dart` |
| 40 | `lib/features/guardian/blueprint/pp_learning.dart` |
| 37 | `lib/features/student/blueprint/bp_membership.dart` |
| 37 | `lib/features/guardian/blueprint/pp_schedule.dart` |
| 36 | `lib/features/events/events_screens.dart` |
| 35 | `lib/features/student/blueprint/bp_home.dart` |
| 33 | `lib/features/guardian/blueprint/pp_shell.dart` |
| 30 | `lib/core/theme/app_typography.dart` |
| 30 | `lib/features/student/blueprint/bp_settings.dart` |
| 30 | `lib/features/student/blueprint/bp_fees.dart` |
| 30 | `lib/features/student/blueprint/bp_downloads.dart` |
| 27 | `lib/features/teacher/blueprint/tp_classes.dart` |
| 23 | `lib/core/theme/app_palette.dart` |

Notes:
- Most `SizedBox` hits are gaps on the 4-point scale (8, 12, 16…). They are mechanical to replace with `SvSpace` and change no pixels.
- `lib/core/theme/*` is a token file itself. In Phase 1 it should either move under `lib/design_system/` or be allow-listed with a D-number (Guest theme, D73).

---

## C. Component duplication

| Local widget | Location | Should be | Difference |
|---|---|---|---|
| `BpButton` | `student/blueprint/bp_kit.dart` | `SvPill` | Wraps `SvPill` already: keep as a thin alias or inline it. |
| `BpEmpty` (11 uses), `AttendanceEmpty` | `bp_kit.dart`, `bp_attendance.dart` | `SvEmptyState` | Own layout, no Sv. |
| `BpSkeleton` (4) | `bp_kit.dart` | `SvSkeleton` | Own pulse, separate from the 900 ms Sv pulse. |
| `BpNavBar` | `bp_kit.dart` | `SvBottomNav` | Custom bar on Sv tokens. Check the Figma Tabs frame. |
| `BpAvatar` (7), `DraftAvatar`, `FacultyAvatar`, `InitialsDisc` (guardian) | several | `SvInitialsDisc` | Different sizes and fonts. |
| `BpBadge` (10), `StatusChip` (admin), `_TimeChip`, `_DayChip` | several | `SvChip` | Own colours. |
| `BpTextField`, `BpField`, `BpSelectField`, `BpSearchField`, `_SearchField`, `_DateField` | student, courses, booking | `SvField` | `SvField` has no select, search or date variant. **This is a component gap.** |
| `BpSectionTitle`, `SectionHeader` (`core/widgets`, 18 uses), `TpHeader` (17) | several | `SvSectionHeader` / `SvScreenTitle` | Three header styles. |
| `TpPill` (11) | `teacher/blueprint/tp_kit.dart` | `SvPill` / `SvChip` | Uses only `SvType`. |
| `TpEmpty` | `tp_kit.dart` | `SvEmptyState` | Already wraps it. |
| `BrandButton` (4), `HomeTonalButton`, `HeroActionButton`, `_SkipButton`, `BackSquareButton` | `core/widgets`, onboarding | `SvPill` / `SvTextAction` | Legacy. `PillButton` has **0 uses** (dead code). |
| `BrandEmptyState` (14) | `core/widgets/brand_page.dart` | `SvEmptyState` | Legacy. |
| `AppBottomNav` (4) | `core/widgets/app_bottom_nav.dart` | Guest tab bar | **Approved exception** (Guest tab bar), so leave it. |
| `_ListSkeleton` | `admin_common.dart` | `SvSkeleton` | |
| `_ViewToggle`, `_LocalToggle` | `bp_attendance.dart`, `bp_settings.dart` | `SvSegmented` / `SvSwitch` | |
| `_MinutesDialog`, `_LeaveDialog`, `_PasswordDialog`, `_NoteDialog` | student, parent, admin | `SvDialog` + `showSvDialog` | Check that they use the Sv scrim and motion. |
| `_AbsenceSheet`, `_LateSheet`, `_RsvpSheet`, `_ProposeSheet`, `_AddWaitSheet`, `_PaymentSheet`, `_ObservationSheet`, `ChooseSaSheet` | several | content inside `showSvSheet` | Likely fine (content only). To verify in Phase 1. |
| **39 × `SnackBar(`** | events 13, family 11, student 17, teacher 5, admin 5, guest 4, messages 4 | `showSvToast` | Different look, position and duration from the Sv toast. |
| 137 Material buttons | mostly Guest (55), Student (32), Admin (16), core (15) | `SvPill` / `SvTextAction` | Theme-styled, not Figma-styled. |

Gaps in the Sv components themselves:
- an `SvField` variant for select, search and date;
- `SvChip` status tones (admin `StatusChip`);
- a shared offline banner (see E);
- an `SvAvatar` image variant.

---

## D. Screens compared with Figma

Canonical page: "★ SaMaVeDa — App (canonical, build from here)" (`12701:1542`). Sections, with section 10 ignored (superseded) and section 18 treated as a proposal:

| Section | Node | Frames | Code |
|---|---|---|---|
| 01 Entry & sign-in | `12787:3762` | 15 | `lib/features/entry/*`, `lib/features/identity/presentation/*` |
| 02 Guest (+ Booking 1–6) | `12787:3763` | 19 | guest, guest_home, courses, branches, events, community, about, faculty, booking |
| 03 Parent P01–P09 | `12787:3764` | 9 | `guardian/blueprint/pp_*` |
| 11 Parent Phase 2 (PA/PE/PF/PH/PN) | `12794:23459` | 23 | `guardian/blueprint/*`, `family/*` |
| 04 Student | `12787:3765` | 11 | `student/blueprint/bp_*` |
| 12 Student Phase 2 (SA/SE) | `12801:4707` | 17 | same |
| 05 Teacher T01–T12 | `12787:3766` | 12 | `teacher/blueprint/tp_*` |
| 13 Teacher Phase 2 (TA/TE) | `12805:10761` | 16 | same |
| 06 Admin A01–A14, G09 | `12787:3767` | 15 | `admin/presentation/*` |
| 14 Admin Phase 2 (AA/AE) | `12809:6146` | 15 | same |
| 15 Phase 3 (AM/AX/PX/TX/SX, SE16/17, TE16/17) | `12815:6758` | 25 | events, teacher, admin |
| 07 Overlays | `12787:3771` | 5 | `sv_overlays.dart` |
| 08 Device & a11y states M01–M07 | `12787:3768` | 7 | shells, offline |
| 17 Dark mode | `12825:7662` | 10 | not shipped (F) |
| 18 Sound (proposal) | `12849:8226` | 7 | `sound/sound_screens.dart` (D91) |

**Tab bars:** all match the canonical page now.
- Guest: Home · Courses · Events · Community · Journey.
- Parent: Family · Hub · Discover · Account (D85).
- Teacher: Today · Calendar · Students · Families · More (D86).
- Student: Home · Learning · Practice · Growth · Me (D87).
- Admin: Home · Admissions · People · Fees · More.

**What was not done:** a frame-by-frame visual comparison of 217 frames (layout, type, colour, copy and icon per screen). That needs a screenshot from Figma and a render from the app per screen.
- Only Guest Home and Entry/Welcome are covered by goldens against Figma.
- `docs/DESIGN_COVERAGE_AUDIT.md` (2026-12-08) maps screens to frames, but its tab table is out of date (it predates D85–D87).

**Proposal:** do the visual pass role by role, as the first step of each Phase 1 migration batch, and record Matches / Minor / Major / No frame / Figma wrong per screen there. That avoids comparing screens twice, once before migration and once after.

Already known **"No Figma frame"** screens (built from archived pages): Student Fees, Membership, Support, Downloads and Certificates modules; Teacher `GuruWorkspace`, `Assignments`; Parent `TeacherDetail`. Each needs a frame or a removal decision.

**Already known "Figma is wrong" items:**
- `accentOnBrand` (contrast);
- frame names TE07, TE09 and TE14 use the real-sounding name "Asha";
- GU03 is titled "Our gurus".

---

## E. States

Signals per screen file: skeleton, spinner, empty, retry and offline.

| Role | Loading | Empty | Error + retry | Offline |
|---|---|---|---|---|
| Guest | None needed for static content. Courses, branches and events lists have no skeleton. | Events and Community ✅, Faculty ✅ | Booking result ✅ | ❌ none |
| Entry | — | — | Sign-in ✅ | ✅ `AccountStateScreen` (G08, M06) |
| Student | Home skeleton ✅. Others: **spinner only** (attendance, certificates, downloads, payment, settings). | ✅ most modules | Downloads, fees, support ✅. Attendance, certificates partial. | Downloads only. `bp_states.dart` has screens but they are not wired per tab. |
| Parent | Home skeleton ✅. `family/*` (absence, growth, practice, schedule, fees): **spinner only**. | ✅ pp_* | `family/*` ✅ | ❌ (only via `family_repository`) |
| Teacher | **Spinner only** (`tp_screens`, `tp_kit`) | ✅ | Partial (`tp_screens`: 2) | ❌ |
| Admin | `_ListSkeleton` ✅ | ✅ | `admin_common` ✅ | ✅ `admin_common` |
| Shared | Events, Messages: **spinner only** | Events ✅ | Partial | Messages ✅ |

**Missing everywhere:**
- a role-shell offline banner. `core/widgets/offline_banner.dart` exists and is **never used**; M06 "Offline — still signed in" is designed for it.
- success states are toast-only. This is fine per Figma PE05, but 39 of the toasts are raw `SnackBar`s.

---

## F. Dark mode

- `MaterialApp` has no `darkTheme`: "Light only (owner decision 2026-12-07): role screens are not dark-ready".
- Dark tokens exist and match Figma (A), and the Sv component goldens include dark.
- Figma section 17 has 10 dark frames.
- **I could not walk any role in dark mode, because the app can't show it.** The 57 legacy-theme files, and 53 `Color(0x…)` plus 31 `Colors.` hits, would be the illegibility risks if dark is turned on.
- **Owner decision needed:** the prompt's definition of done ("light and dark") conflicts with the light-only decision.

---

## G. Copy and brand

| Check | Result |
|---|---|
| "guru" in UI text | None in visible strings. It remains in code comments, the class name `GuruWorkspace` (teacher) and the word "gurukul" (About copy, student support). |
| Faculty or real-sounding names | None in `lib`. **Figma frame names TE07/TE09/TE14 say "Asha".** |
| CTA | "Book a Free Demo Class" is exact in all 13 places. The booking screen title is "Book Your Demo" (matches the Figma Booking 1 frame; it's a title, not a CTA). On Welcome, the CTA is a plain text action, not a gold pill (to check against the Figma Welcome frame). |
| Courses outside Vocal, Violin, Keyboard | **Mridangam**: `student_data.dart` (3), `bp_attendance.dart:1041`, `bp_downloads.dart:324`, `figma_drafts.dart:150-152` ("Mridangam teacher 1 (MT-01)", which I introduced in `c113936`). **Veena**: `figma_drafts.dart:213,216` (testimonial). |
| Unverified claims | `about_content.dart:32` "Best Traditional Academy - Sangeet Natak Akademi"; `onboarding_content.dart:60` "world-class concert performers"; `figma_drafts.dart:33` "CERTIFIED CLASSICAL"; `faculty_screen.dart:85` "the best way to experience". `bp_membership.dart:649` "BEST VALUE" is a plan label and is fine if the plans are real. **Check which of these are behind `CONTENT_REVIEW`.** |
| Brand spelling | Visible text says "SaMaVeDa" (93). "Saamaveda" appears in the class name `AboutSaamaveda`, the logo filename and **three email addresses with different domains**: `support@saamaveda.academy` (`bp_support.dart:313`), `info@saamaveda.com` (`figma_drafts.dart:243`, debug only), `admissions@saamaveda.edu` (`figma_drafts.dart:297`). None are verified. |
| Phone format | 9 hits use `+91 98000 00101` style ✅. Exceptions: `+91 40 1234 5678` (`bp_support.dart:307`, invented landline), `+910000000000` (`preview_academy_repository.dart:82`). |
| Currency | `₹` with Indian grouping ✅ (`₹9,99,999` seen). One exception: `Rs 200` (`parent_data.dart:648`). |
| Times | `9:30 AM` dominates. Lowercase `am/pm` in `messages.dart`, `role_messages.dart`, `tp_classes.dart`, `sv_gallery.dart`. There's no shared formatter (no `DateFormat` use). |
| Casing | Not scanned automatically; to check per screen in D. |

---

## H. Accessibility

| Check | Result |
|---|---|
| Guideline tests (`meetsGuideline`) | Only in `components_test`, `entry_flow_test`, `guest_home_screen_test` and `sound_test`. **Student, Parent, Teacher and Admin screens are not covered.** |
| Unlabelled icon buttons | 33 `IconButton`s; 34 `tooltip:` lines within 6 lines of them, so likely all labelled (grep heuristic, not proven). 52 `InkWell` and 4 `GestureDetector`: labels not verified, which needs the guideline tests per screen. |
| Tap targets < 44 | Not measurable statically. The tests above will find them. |
| Text scale 1.3 / 2.0 | 597 fixed `height:` boxes outside the design system are clipping risks. Only `M03` (nav labels 1.3×) is designed. Not tested. |
| Contrast | Sv roles have contrast tests (`test/theme/contrast_test.dart`). The legacy `AppTokens.light` CTA (gold-300 bg, maroon text) is not covered. |
| Focus after sheets close | Not checked. |
| Reduced motion | All animated widgets are gated (`SvMotion` or `disableAnimations`) ✅. |

---

## I. Motion

- Role screens use `SvMotion` ✅.
- Splash, onboarding and the stage cross-fade in `samaveda_app.dart` use `AppMotion` (150/250/400 ms, curve 0.4,0,0.2,1). These **don't match the Figma tokens or the `emphasized` curve**. They are reduced-motion gated.
- Hard-coded durations in screens:
  - `bp_payment.dart:169` 1600 ms (timer);
  - `bp_downloads.dart:510` 400 ms (progress tick, simulated download);
  - `sound_screens.dart:285` 1200 ms (drone bars; they teach "playing");
  - `splash_screen.dart:212` 900 ms (pulse).
- No decorative motion was found.

---

## J. Icons and imagery

- **Two families:** Lucide (533) and Material `Icons.` (208, mostly Guest, booking, identity, admin and `core/widgets`). `SvIcon` is used 27 times.
- **Sizes:** 14 (56), 18 (40), 16 (36), 30 (20), 20 (19), 12 (11), and others. The 20/24 rule is broken widely.
- **Emoji used as icons:**
  - 🔥: `pp_home.dart:174`, `pp_learning.dart:428`, `teacher_data.dart:405`
  - 🎯: `pp_learning.dart:251`
  - 💡: `pp_schedule.dart:328`
- **Glyphs:** ★ (`about_screen.dart:156`, `teacher_data.dart:580`), ✦ (`figma_drafts.dart:29`). ✓ and ✕ appear inside `sv_status.dart`. ⛨ and ◎ are no longer in the code.
- **♯** (`sound_port.dart`) is missing from Cormorant and Manrope, so it renders through the system fallback font.
- The logo comes from one asset (`assets/brand/saamaveda_logo.png`). Clear space not checked.

---

## Severity

| # | Finding | Sev |
|---|---|---|
| 1 | Out-of-scope instruments (Mridangam, Veena) in student data and drafts | S1 |
| 2 | Unverified award claim, "world-class", "CERTIFIED", invented emails, phone and landline | S1 |
| 3 | No accessibility guideline tests on Student, Parent, Teacher and Admin screens; text-scale clipping untested | S1 |
| 4 | Two "gold CTA" looks (Guest gold-700/white vs `AppTokens.light` gold-300/maroon) | S1 (brand) |
| 5 | Second token system used outside Guest (Admin, Parent, Events) | S2 |
| 6 | Scrim 0.5 vs Figma 0.6; Button Small tracking; no shadow tokens | S2 |
| 7 | Spinner-only loading on Family, Teacher, Events, Messages; offline banner unused | S2 |
| 8 | 39 raw SnackBars; 137 Material buttons; three header styles | S2 |
| 9 | Two icon families; emoji as icons | S2 |
| 10 | 715 numeric gaps, 135 paddings, 93 radii | S3 |
| 11 | `AppMotion` on splash, onboarding and stage fade | S3 |
| 12 | `am`/`AM`, `Rs`, `GuruWorkspace` class name | S3 |

---

## Fix plan by layer

Effort is in working sessions (one session is one batch with tests, goldens, phone install and report).

| Batch | Content | Effort |
|---|---|---|
| 1 Tokens | Scrim to 0.6, Button Small tracking 0.2, add `SvShadow.card/elevated`, toast and skeleton durations as tokens. Add `token_parity_test.dart` with `test/fixtures/figma_tokens.json`. Add the design-lint test with today's 1,303-hit allow-list. Decide the fate of `lib/core/theme` (Guest-only by D73; Admin, Parent and Events move off it). | 1 |
| 2 Components | `SvField` select, search and date; `SvChip` status tones; `SvOfflineBanner` (M06); avatar image variant; toast used for all success. Gallery, goldens light/dark, a11y tests. | 1–2 |
| 3 Migration | One role per commit: Guest (buttons, icons; D73 colours kept) → Entry → Student (`bp_kit` folded into Sv) → Parent → Teacher (`tp_kit`) → Admin. Includes the D visual pass per role. Shrinks the allow-list. | 6 (1 per role) |
| 4 States | Skeletons for Family, Teacher, Events and Messages; offline banner in the role shells. | 1 |
| 5 Copy | Everything in G, as one commit with a change list. | 0.5 |
| 6 A11y and motion | Guideline tests on every role screen at 1.0/1.3/2.0; fix the findings; `AppMotion` → `SvMotion`. | 1–2 |
| 7 Final gate | Allow-list empty or justified; suites; analyze; phone. | 0.5 |

**No new packages are needed.** The design-lint and parity tests are plain Dart tests. Of the prompt's optional projects:
- I'd only suggest `accessibility_tools` (debug only) for the phone pass in batch 6. That's for later, and only with your approval.
- `custom_lint`, `very_good_analysis`, `widgetbook` and `alchemist` aren't needed: the tests, `sv_gallery` and the current goldens cover the same ground.

---

## Questions for the owner

1. **Dark mode:** the prompt wants every screen in light and dark, but the app is light-only by your 2026-12-07 decision. Keep it light-only (dark is out of scope for this programme), or turn dark on at the end?
2. **`lib/core/theme` (Guest theme, D73):** keep it for Guest only and move Admin, Parent and Events onto Sv tokens?
3. **Instruments:** replace Mridangam and Veena in preview data with Vocal, Violin or Keyboard? This includes "Mridangam teacher 1 (MT-01)", which becomes e.g. "Keyboard teacher 1 (KT-01)".
4. **Claims and contacts:** remove or put behind `CONTENT_REVIEW` the award line, "world-class", "CERTIFIED CLASSICAL" and the three email addresses and two phone numbers, until verified?
5. **Screens with no Figma frame** (Student Fees, Membership, Support, Downloads, Certificates; Teacher Assignments and GuruWorkspace; Parent TeacherDetail): design them, or remove them?
6. **Figma updates needed:**
   - add an `accentOnBrand` variable;
   - rename TE07, TE09 and TE14 ("Asha") and GU03 ("Our gurus");
   - say whether `Button Small` tracking 0.2 and scrim 0.6 are intended (the code will follow Figma).
