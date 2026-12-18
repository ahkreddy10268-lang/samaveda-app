import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/community/presentation/community_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Stitch G32 Community, with the owner's channels blended in.
void main() {
  final List<String> tapped = <String>[];

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    tapped.clear();
    setViewport(t, logical: size ?? const Size(390, 5000));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: CommunityScreen(
            onBookDemo: () => tapped.add('demo'),
            onViewEvents: () => tapped.add('events'),
            onOpenMoments: () => tapped.add('gallery'),
            onGurus: () => tapped.add('gurus'),
            onCourses: () => tapped.add('courses'),
            onWatchPractise: () => tapped.add('watch'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Stitch themes, every link, socials and both actions', (
    t,
  ) async {
    await pump(t);
    expect(find.text(CommunityScreen.title), findsOneWidget);
    for (final String theme in <String>[
      'Where Music Brings Us Together',
      'Learning Together',
      'Celebrating Musical Traditions',
      'Families and Musical Discovery',
      'Music Across Generations',
      'Follow SaMaVeDa',
    ]) {
      expect(find.text(theme), findsOneWidget, reason: theme);
    }
    for (final String link in <String>[
      'Gallery & Stories',
      'Events & Experiences',
      'Meet Our Gurus',
      'Watch & Practise',
    ]) {
      await t.tap(find.text(link));
    }
    await t.tap(find.text('Explore Courses').first);
    await t.tap(find.text('Request a Free Demo'));
    expect(tapped, <String>[
      'gallery',
      'events',
      'gurus',
      'watch',
      'courses',
      'demo',
    ]);
  });

  testWidgets('meets tap-target, label and contrast guidelines', (t) async {
    final SemanticsHandle h = t.ensureSemantics();
    await pump(t, size: const Size(390, 844));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    h.dispose();
  });

  for (final Size size in <Size>[const Size(320, 640), const Size(402, 874)]) {
    testWidgets('no overflow at 2x text on ${size.width.toInt()} dp', (
      t,
    ) async {
      await pump(t, scale: 2, size: size);
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -12000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
