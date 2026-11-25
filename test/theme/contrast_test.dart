import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/theme/app_tokens.dart';

double contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const ColorScheme s = AppTheme.lightScheme;
  const AppTokens t = AppTokens.light;

  // WCAG 2.2 AA: 4.5:1 for normal text, 3:1 for large text and UI graphics.
  final List<(String, Color, Color, double)> pairs =
      <(String, Color, Color, double)>[
        ('body on canvas', s.onSurface, s.surface, 4.5),
        ('body on card', s.onSurface, s.surfaceContainer, 4.5),
        ('heading on canvas', s.primary, s.surface, 4.5),
        ('heading on card', s.primary, s.surfaceContainer, 4.5),
        ('secondary text on canvas', s.onSurfaceVariant, s.surface, 4.5),
        ('CTA label on CTA', t.ctaForeground, t.ctaBackground, 4.5),
        ('link on canvas', t.link, s.surface, 4.5),
        ('nav label inactive', t.navLabelInactive, s.surface, 4.5),
        ('nav label active', s.primary, s.surface, 4.5),
        ('hero text on solid scrim colour', t.onHero, s.primary, 4.5),
        ('nav icon inactive (graphic)', t.navIconInactive, s.surface, 3),
        ('gold icon on maroon disc (graphic)', t.iconOnBrand, s.primary, 3),
      ];

  for (final (String name, Color fg, Color bg, double min) in pairs) {
    test('$name ≥ $min:1', () {
      expect(contrast(fg, bg), greaterThanOrEqualTo(min));
    });
  }
}
