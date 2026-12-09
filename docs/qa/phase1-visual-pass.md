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
