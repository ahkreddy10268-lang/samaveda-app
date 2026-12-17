import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Code tokens must equal the checked-in Google Stitch tokens
/// (test/fixtures/stitch_tokens.json). Update the fixture when Stitch
/// changes; a failure then names every token that drifted.
void main() {
  final Map<String, dynamic> figma = jsonDecode(
    File('test/fixtures/stitch_tokens.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  Map<String, dynamic> group(String k) => figma[k] as Map<String, dynamic>;

  Color hex(String h) {
    final String s = h.substring(1);
    // Figma writes RRGGBB or RRGGBBAA.
    return s.length == 6
        ? Color(int.parse('FF$s', radix: 16))
        : Color(int.parse(s.substring(6) + s.substring(0, 6), radix: 16));
  }

  test('colours, Light and Dark (incl. color/accent-on-brand)', () {
    Map<String, Color> roles(SvColors c) => <String, Color>{
      'color/primary': c.primary,
      'color/accent': c.accent,
      'color/background': c.background,
      'color/surface': c.surface,
      'color/text-primary': c.textPrimary,
      'color/text-secondary': c.textSecondary,
      'color/white': c.white,
      'color/success': c.success,
      'color/error': c.error,
      'color/info': c.info,
      'color/text-secondary-aa': c.textSecondaryAa,
      'color/gold-700': c.gold700,
      'color/success-aa': c.successAa,
      'color/error-aa': c.errorAa,
      'color/icon-inactive': c.iconInactive,
      'color/divider': c.divider,
      'color/gold-300': c.gold300,
      'color/neutral-300': c.neutral300,
      'color/brand-fill': c.brandFill,
      'color/on-brand': c.onBrand,
      'color/scrim': c.scrim,
      // Gold on maroon: Light #F5C752, Dark #D9A93A (added to Figma
      // 2026-12-09 at the owner's request).
      'color/accent-on-brand': c.accentOnBrand,
    };
    final Map<String, dynamic> f = group('color');
    final List<String> drift = <String>[];
    for (final (String mode, SvColors c) in <(String, SvColors)>[
      ('Light', SvColors.light),
      ('Dark', SvColors.dark),
    ]) {
      final Map<String, Color> code = roles(c);
      expect(code.keys.toSet(), f.keys.toSet(), reason: 'role sets differ');
      code.forEach((String k, Color v) {
        final Color want = hex((f[k] as Map<String, dynamic>)[mode] as String);
        if (v.toARGB32() != want.toARGB32()) drift.add('$mode $k');
      });
    }
    expect(drift, isEmpty);
  });

  test('spacing, radius and scrim opacity', () {
    expect(<num>[
      SvSpace.s0,
      SvSpace.s4,
      SvSpace.s8,
      SvSpace.s12,
      SvSpace.s16,
      SvSpace.s20,
      SvSpace.s24,
      SvSpace.s32,
      SvSpace.s48,
      SvSpace.s64,
    ], group('spacing').values.toList());
    expect(<num>[
      SvRadius.none,
      SvRadius.sm,
      SvRadius.md,
      SvRadius.lg,
      SvRadius.xl,
      SvRadius.x2l,
      SvRadius.full,
    ], group('radius').values.toList());
    expect(SvColors.scrimOpacity, group('opacity')['opacity/scrim']);
  });

  test('Card and Elevated shadows', () {
    for (final (String name, List<BoxShadow> code)
        in <(String, List<BoxShadow>)>[
          ('Saamaveda/Card Shadow', SvShadow.card),
          ('Saamaveda/Elevated Shadow', SvShadow.elevated),
        ]) {
      final Map<String, dynamic> f =
          group('effect')[name] as Map<String, dynamic>;
      expect(code, hasLength(1), reason: name);
      final BoxShadow s = code.single;
      expect(
        <num>[s.offset.dx, s.offset.dy, s.blurRadius, s.spreadRadius],
        <num>[
          f['x'] as num,
          f['y'] as num,
          f['blur'] as num,
          f['spread'] as num,
        ],
        reason: name,
      );
      expect(
        s.color.toARGB32(),
        hex(f['color'] as String).toARGB32(),
        reason: name,
      );
    }
  });

  test('Saamaveda text styles', () {
    final Map<String, TextStyle> code = <String, TextStyle>{
      'Saamaveda/Display': SvType.display,
      'Saamaveda/Heading 1': SvType.h1,
      'Saamaveda/Heading 2': SvType.h2,
      'Saamaveda/Heading 3': SvType.h3,
      'Saamaveda/Body Large': SvType.bodyLarge,
      'Saamaveda/Body': SvType.body,
      'Saamaveda/Body Bold': SvType.bodyBold,
      'Saamaveda/Caption': SvType.caption,
      'Saamaveda/Overline': SvType.overline,
      'Saamaveda/Button': SvType.button,
      'Saamaveda/Button Small': SvType.buttonSmall,
      'Saamaveda/Stat Number': SvType.statNumber,
    };
    final Map<String, dynamic> f = group('text');
    expect(code.keys.toSet(), f.keys.toSet());
    final List<String> drift = <String>[];
    code.forEach((String k, TextStyle s) {
      final Map<String, dynamic> t = f[k] as Map<String, dynamic>;
      final String family = t['family'] == 'Cormorant Garamond'
          ? SvFonts.heading
          : SvFonts.body;
      final bool same =
          s.fontFamily == family &&
          s.fontWeight!.value == t['weight'] &&
          s.fontSize == (t['size'] as num) &&
          (s.height! * s.fontSize! - (t['line'] as num)).abs() < 0.01 &&
          s.letterSpacing == (t['tracking'] as num);
      if (!same) drift.add(k);
    });
    expect(drift, isEmpty);
  });
}
