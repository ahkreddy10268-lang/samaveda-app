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
