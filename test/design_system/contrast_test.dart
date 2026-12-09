import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';

double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

void main() {
  for (final (String mode, SvColors c) in <(String, SvColors)>[
    ('light', SvColors.light),
    ('dark', SvColors.dark),
  ]) {
    // Every text/graphic pairing the components draw. WCAG 2.2 AA:
    // 4.5:1 body text, 3:1 large text (≥ 18.66 px bold) and UI graphics.
    final List<(String, Color, Color, double)> pairs =
        <(String, Color, Color, double)>[
          ('text on background', c.textPrimary, c.background, 4.5),
          ('text on surface', c.textPrimary, c.surface, 4.5),
          ('text on white-role', c.textPrimary, c.white, 4.5),
          ('secondary-aa on background', c.textSecondaryAa, c.background, 4.5),
          ('secondary-aa on surface', c.textSecondaryAa, c.surface, 4.5),
          ('secondary-aa on white-role', c.textSecondaryAa, c.white, 4.5),
          ('primary on background', c.primary, c.background, 4.5),
          ('primary on surface', c.primary, c.surface, 4.5),
          ('primary on white-role', c.primary, c.white, 4.5),
          ('on-brand on brand-fill', c.onBrand, c.brandFill, 4.5),
          (
            'eyebrow (accent-on-brand) on brand-fill',
            c.accentOnBrand,
            c.brandFill,
            4.5,
          ),
          (
            'gold pill label (brand-fill) on accent-on-brand',
            c.brandFill,
            c.accentOnBrand,
            4.5,
          ),
          ('gold-700 on background', c.gold700, c.background, 4.5),
          ('gold-700 on white-role (chip)', c.gold700, c.white, 4.5),
          ('success-aa on white-role (chip)', c.successAa, c.white, 4.5),
          ('error-aa on white-role (chip)', c.errorAa, c.white, 4.5),
          ('error-aa on background (field)', c.errorAa, c.background, 4.5),
          ('white-role on gold pill', c.white, c.gold700, 4.5),
          ('white-role on destructive pill', c.white, c.errorAa, 4.5),
          (
            'destructive outlined label on background',
            c.errorAa,
            c.background,
            4.5,
          ),
          ('destructive outlined label on surface', c.errorAa, c.surface, 4.5),
          (
            'destructive outline on background (graphic)',
            c.errorAa,
            c.background,
            3,
          ),
          ('primary on background pill (hero)', c.primary, c.background, 4.5),
          ('toast text', c.background, c.textPrimary, 4.5),
          (
            'present day',
            c.successAa,
            over(c.successAa.withValues(alpha: 0.08), c.background),
            4.5,
          ),
          (
            'informed day',
            c.gold700,
            over(c.gold700.withValues(alpha: 0.08), c.background),
            4.5,
          ),
          (
            'absent day',
            c.errorAa,
            over(c.errorAa.withValues(alpha: 0.08), c.background),
            4.5,
          ),
          (
            'my message meta',
            over(c.onBrand.withValues(alpha: 0.85), c.brandFill),
            c.brandFill,
            4.5,
          ),
          (
            'accent initial on brand-fill (large)',
            c.accentOnBrand,
            c.brandFill,
            3,
          ),
          (
            'inactive icon on background (graphic)',
            c.iconInactive,
            c.background,
            3,
          ),
          (
            'inactive switch outline on surface (graphic)',
            c.iconInactive,
            c.surface,
            3,
          ),
          ('focus border on white-role (graphic)', c.primary, c.white, 3),
        ];
    group(mode, () {
      for (final (String name, Color fg, Color bg, double min) in pairs) {
        test('$name ≥ $min:1', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(min));
        });
      }
    });
  }
}
