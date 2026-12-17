import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/guest/screens/music_finder_screen.dart';

import '../../helpers/test_app.dart';

/// Music Finder — Stitch G15–G18.
void main() {
  int courses = 0;
  int demos = 0;

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    courses = 0;
    demos = 0;
    setViewport(t, logical: size ?? const Size(390, 844));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: MusicFinderScreen(
          onExploreCourses: () => courses++,
          onBookDemo: () => demos++,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.ensureVisible(find.text(text).last);
    await t.pumpAndSettle();
    await t.tap(find.text(text).last);
    await t.pumpAndSettle();
  }

  bool enabled(WidgetTester t, String label) =>
      t.widget<SvPill>(find.widgetWithText(SvPill, label)).onPressed != null;

  testWidgets('G15 → G18: choices enable Continue; the result reflects them', (
    t,
  ) async {
    await pump(t);
    expect(find.text('Let’s Find Your Musical Path'), findsOneWidget);
    await tap(t, 'Start My Finder');

    expect(find.text('What Are You Interested In?'), findsOneWidget);
    expect(enabled(t, 'Continue'), isFalse);
    await tap(t, 'Vocal Music');
    await tap(t, 'Instrumental Music');
    expect(enabled(t, 'Continue'), isTrue);
    await tap(t, 'Continue');

    expect(find.text('Who Is Learning?'), findsOneWidget);
    expect(enabled(t, 'Continue'), isFalse);
    await tap(t, 'My Child');
    await tap(t, 'Continue');

    expect(find.text('What Is Your Musical Experience?'), findsOneWidget);
    expect(find.text('No previous experience is needed.'), findsOneWidget);
    await tap(t, 'I’m a Beginner');
    await tap(t, 'See My Learning Direction');

    expect(find.text('A Starting Point for Your Journey'), findsOneWidget);
    expect(find.text('Vocal Music, Instrumental Music'), findsOneWidget);
    expect(find.text('My Child'), findsOneWidget);
    expect(find.text('I’m a Beginner'), findsOneWidget);
    for (final String c in <String>['Vocal', 'Violin', 'Keyboard']) {
      expect(find.text(c), findsOneWidget, reason: c);
    }
    await tap(t, 'Explore Courses');
    await tap(t, 'Request a Free Demo');
    expect((courses, demos), (1, 1));

    await tap(t, 'Start Over');
    expect(find.text('What Are You Interested In?'), findsOneWidget);
    expect(enabled(t, 'Continue'), isFalse);
  });

  testWidgets('Back steps through the finder', (t) async {
    await pump(t);
    await tap(t, 'Start My Finder');
    await tap(t, 'Vocal Music');
    await tap(t, 'Continue');
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('What Are You Interested In?'), findsOneWidget);
    // The choice is kept.
    expect(enabled(t, 'Continue'), isTrue);
  });

  testWidgets('meets tap-target, label and contrast guidelines', (t) async {
    final SemanticsHandle s = t.ensureSemantics();
    await pump(t);
    await tap(t, 'Start My Finder');
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    s.dispose();
  });

  testWidgets('no overflow at 2x text on a 320 dp phone', (t) async {
    await pump(t, scale: 2, size: const Size(320, 640));
    await tap(t, 'Start My Finder');
    await tap(t, 'Vocal Music');
    await tap(t, 'Continue');
    await tap(t, 'Myself');
    await tap(t, 'Continue');
    await tap(t, 'I’m a Beginner');
    await tap(t, 'See My Learning Direction');
    expect(t.takeException(), isNull);
  });
}
