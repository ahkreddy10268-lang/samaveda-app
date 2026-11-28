# SaMaVeDa — design review checklist

Use before marking any screen designed or built. Then record the result in
`complete-screen-inventory.md`.

## Checklist

**Brand and system**
- [ ] Colours come from SaMaVeDa tokens (Figma variables / `AppPalette` via theme); no raw hex.
- [ ] Text that must be read uses AA tokens (`text-secondary-aa`, `gold-700`, `success-aa`, `error-aa`).
- [ ] Cormorant Garamond for headings ≥ 16 px only; Manrope for body, controls and all numbers (D16).
- [ ] Built from `bp/*` components / Flutter shared widgets; no one-off copies.
- [ ] One memorable element at most (hero card or title); no emoji, gradients, glass or neumorphism.

**Content truth**
- [ ] No invented faculty, curriculum, schedules, addresses, phones, fees, events, awards, testimonials, scores, ages, consent or legal text.
- [ ] Missing data is a pending card or [bracketed] placeholder with "Layout preview" (D14).
- [ ] Exactly three courses and five branches; guest CTA "Book a Free Demo Class"; fees never visible to guests.
- [ ] Vocabulary: Discover, Practice, Musical Growth, Family Engagement Hub; Live Teaching Workspace is not video.

**Navigation and interaction**
- [ ] Screen has a place in `information-architecture.md`; entry and exit are clear.
- [ ] Back and Android Back behave as the shell defines.
- [ ] Every control acts or is visibly unavailable with a reason; no fake success.
- [ ] Destructive or irreversible actions confirm with a named action button.
- [ ] Role permissions match rules and functions; nothing writes to Firestore from the client.

**States**
- [ ] Loading, empty, error, offline, restricted, pending and success states are designed where they can occur.
- [ ] Copy says what happened and what to do; errors don't apologise and aren't vague.

**Accessibility and layout**
- [ ] Touch targets ≥ 48 dp; headings marked as headings; cards announce a full label.
- [ ] Status never relies on colour alone.
- [ ] Works at 320 dp width and 2× text without clipping; content capped at 600 on tablets.

## Stage 1 review (2026-11-27)

Reviewed all 56 Blueprint v2 frames plus components.

| Finding | Severity | Resolution |
|---|---|---|
| Boolean component props passed with wrong names left stray "Try again", "Open" and "Opens when …" texts on 7 frames | High (fake actions) | Fixed; props set by exact name |
| Person-row initials always showed "A" | Medium | Fixed; initial set from name |
| Dialog scrims rendered opaque (paint opacity dropped on bound variable) | Medium | Fixed; frame opacity 45 % |
| Cormorant numerals misread (1 vs I, 0 vs o) on stat tiles, calendar, run sheet | Medium | Fixed; numbers use Manrope (D16) |
| Chips invisible on sand cards | Medium | Fixed; white chips with hairline (D17) |
| Component and icon panels overlapped the Global row | Low | Fixed; panels moved above rows |
| OTP error example showed 5 digits | Low | Fixed |
| Older Figma pages contain unapproved content (fees, Veena, Bangalore branches, named gurus, video class, streaks) | High (policy) | Superseded by v2; recorded as D13; noted in the Figma read-me |
| Admin designed only for desktop in Figma | Medium | Mobile admin designed (D24); desktop kept as reference |
| Duplicate screens: final User flow screens repeats Guest, student prototype, learning and Teacher pages | Info | Inventory references one canonical frame per screen |
| `AdminPage` back control reports a full-width accessibility node (Flutter) | Low | Logged for the admin implementation batch |

Open after review: student and teacher screens are layouts with
placeholders until decisions 4 and 5; consent (P09) has no legal text by
design; desktop admin is out of scope.

## Device review gate

- [ ] Captured on the Pixel 8 (state whether physical or AVD) at default size.
- [ ] Captured at 360×640 dp and 1.3× text; nothing truncated with "…" or clipped.
- [ ] Forms checked with the real keyboard: focused field visible, primary action above the keyboard.
- [ ] Backend stopped mid-session: data stays, offline banner shows, session is not ended.
- [ ] Findings recorded in `docs/qa/mobile-visual-review.md` with a Figma correction frame where needed.
