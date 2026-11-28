# SaMaVeDa mobile design system

Figma: page **SaMaVeDa Product Blueprint v2** (`12701:1542`), components
`bp/*`, icons `icon/*`, tokens in collection "Saamaveda Design Tokens".
Flutter: `lib/core/theme/` and `lib/core/widgets/`. Decisions: `design-decisions.md`.

## Colour

| Token | Hex | Use |
|---|---|---|
| color/background | #FFFDF7 | Canvas |
| color/surface | #F5F0E8 | Cards, rows, segmented track, skeleton |
| color/white | #FFFFFF | Field fill, chips on cards |
| color/primary | #5C1A1B | Headings, primary pills, nav active, discs |
| color/accent | #B8860B | Icons in discs, accent line, test-banner stroke (never text) |
| color/gold-700 | #8B6508 | Gold text, links, "Book a Free Demo Class" fill |
| color/text-primary | #2D2D2D | Body text, toast fill, scrim (45 %) |
| color/text-secondary-aa | #6B6360 | Secondary text, helpers |
| color/icon-inactive | #8A8480 | Inactive icons only |
| color/divider | #EDE6DA | Hairlines, field borders, keyboard placeholder |
| color/success-aa · error-aa | #2E7D32 · #C62828 | Status text, error borders, destructive actions |
| color/info | #2C5B7C | Informational text |

## Typography

| Role | Font | Size/line | Notes |
|---|---|---|---|
| Screen title | Cormorant Garamond Bold | 28–30/34–36 | One per screen |
| Section title | Cormorant Garamond Bold | 22/28 | `bp/SectionHeader` |
| Card title | Cormorant Garamond Bold | 18–20/22–24 | Never below 16 |
| Body | Manrope Regular | 14/20 | Max ~70 characters per line |
| Small / helper | Manrope Regular | 12/18 | Never below 12 |
| Label | Manrope SemiBold | 12–13/16–18 | Sentence case |
| Button | Manrope Bold | 14 | |
| Numbers | Manrope Bold | per context | Lining figures (D16) |
| Nav label | Manrope Medium/Bold | 11/14 | Scales to max 1.2× |

## Spacing, radius, elevation

Spacing 4 · 8 · 12 · 16 · 20 · 24 · 32 · 48 · 64. Screen margin 16; gap between
cards 12; between sections 24. Radius: 12 fields, chips, toast, back button;
16 rows and cards; 24 hero, empty state, dialog, sheet; 999 pills. Elevation:
none; layers are separated by colour. Only overlays (dialog, sheet) sit on a
45 % charcoal scrim.

## Components

| Component | Spec |
|---|---|
| Pill button | 52 pt high, full width in forms; filled (primary), outlined (secondary/cancel), gold (guest CTA only). Disabled = 40 % opacity and a visible reason nearby. |
| Small pill | 40–44 pt, for inline actions in cards (min 48 dp target incl. padding). |
| Text action | Manrope Bold 14 gold-700; 48 dp target. |
| Field | Label above (SemiBold 13), 52 pt white box, 1.5 pt divider border; focus 2 pt primary; error 2 pt error-aa with message below; disabled = sand fill. |
| Segmented | 44 pt track, 2–3 options, labels never wrap. |
| Chip | Filter or status; 12 radius; white on sand cards; brand variant for selected filter. |
| Nav row / Person row | 72–80 pt, 16 radius, disc + Cormorant title + Manrope meta + chevron; whole row is the target. |
| Hero card | Maroon, gold 24×2 accent line, Cormorant 24 title, ivory body, optional ivory pill. One per screen. |
| Pending card | Outline only, icon, title, purpose, "Opens when …"; no button. |
| Empty / error / offline | Sand 24-radius card, 36 pt gold icon, Cormorant title, message, optional primary action; full width. |
| Skeleton | Sand shapes matching the content; no shimmer under reduced motion. |
| App bar | 56 pt; back 44 pt square + Cormorant 22 title + optional gold text action. Used for forms and after the page title scrolls away. |
| Bottom nav | 4–5 destinations; icon 22 + label; active maroon bold, inactive grey; top hairline; sits above system gesture area. |
| Dialog | 340 wide, 24 radius, title, message, Cancel text + named action pill (destructive = error-aa). |
| Bottom sheet | Drag handle, title, content ≤ 60 % height (scrolls inside), primary pill; dismiss by swipe, scrim or back. |
| Toast | Charcoal, white text, optional action; names the completed action. |
| Test banner | Gold outline + flask icon; shown while data is synthetic. |

## Responsive and platform rules

- **Widths:** design at 402 (Figma) and verify at 360×640 dp (small Android) and 412 (Pixel 8). Everything is one column; content capped at 600 and centred on tablets and in landscape. Grids (stat tiles) use flexing columns, never fixed widths.
- **Safe areas:** status bar and gesture inset respected (`SafeArea`); bottom nav pads into the gesture area; sticky actions sit above it.
- **Keyboard:** forms scroll; the focused field is scrolled into view; the primary action rides above the keyboard; tapping outside dismisses.
- **Text scale:** page text scales fully (tested to 2×); nav labels cap at 1.2×; layouts wrap instead of truncating; no fixed heights on text containers.
- **Landscape:** supported, single column centred; no landscape-only layouts.
- **Targets:** ≥ 48 dp; spacing between adjacent targets ≥ 8.
- **Motion:** respond to the user only; `AppMotion` durations; none under reduced motion.
- **States:** loading (skeleton), empty, error, offline (banner; never signs out), restricted, pending, validation, success (toast).
- **iOS:** same layouts; back swipe enabled; Cupertino date/time pickers where pickers appear.

## Home and shell components (2026-11-27)

`lib/core/widgets/home_widgets.dart`: `HomeGreeting`, `HomeHeroCard` (bp/HeroCard; one per Home, the title never starts with a number), `HeroActionButton` (ivory pill on maroon), `HomeSection`, `LayoutPreviewNote`, `HomeTag` (bp/Chip, light and on-dark), `MusicalGrowthCard`, `HomeScroll`. `RoleShell` (`role_shell.dart`) gives every signed-in role the same tab and Back behaviour. External links (Maps, phone) go through `lib/core/platform/external_links.dart`.

