import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/events/events_data.dart'
    show waitlistHoldHours;
import 'package:hemanthreddy/design_system/gallery/sv_gallery.dart';

/// Renders the gallery in both themes for visual review. Real fonts are
/// loaded so the screenshots show Cormorant and Manrope.
Future<void> _loadFonts() async {
  // Icon glyphs (SvPill's leading icon) instead of empty boxes.
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  for (final (String family, List<String> files) in <(String, List<String>)>[
    (
      'CormorantGaramond',
      <String>['CormorantGaramond-SemiBold', 'CormorantGaramond-Bold'],
    ),
    (
      'Manrope',
      <String>[
        'Manrope-Regular',
        'Manrope-Medium',
        'Manrope-SemiBold',
        'Manrope-Bold',
      ],
    ),
  ]) {
    final FontLoader l = FontLoader(family);
    for (final String f in files) {
      l.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await l.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final ThemeMode mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
    testWidgets('gallery ${mode.name}', (WidgetTester t) async {
      t.view.physicalSize = const Size(402 * 2, 5200 * 2);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      t.platformDispatcher.platformBrightnessTestValue = mode == ThemeMode.dark
          ? Brightness.dark
          : Brightness.light;
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.pumpWidget(const GalleryApp());
      await t.pump(const Duration(seconds: 1));
      await expectLater(
        find.byType(GalleryHome),
        matchesGoldenFile('goldens/gallery_${mode.name}.png'),
      );
      await t.tap(find.text('Open sheet'));
      await t.pump(const Duration(seconds: 1));
      expect(
        find.text(
          'The family has $waitlistHoldHours hours to accept before the offer moves on.',
        ),
        findsOneWidget,
        reason: 'gallery sample reads the shared hold setting',
      );
    });
  }
}
