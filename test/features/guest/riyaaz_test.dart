import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/guest/screens/riyaaz_screen.dart';

import '../../helpers/test_app.dart';

/// Riyaaz preview — Stitch G19–G21.
void main() {
  int courses = 0;
  int home = 0;

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    courses = 0;
    home = 0;
    setViewport(t, logical: size ?? const Size(390, 844));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: RiyaazScreen(
          onExploreCourses: () => courses++,
          onGuestHome: () => home++,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('G19 → G20 → G21 and out to courses', (t) async {
    await pump(t);
    expect(find.text('Make Time for Riyaaz'), findsOneWidget);
    await tap(t, find.text('Start with Shruti'));
    expect(find.text('Explore Shruti'), findsOneWidget);
    await tap(t, find.text('Explore Tala Next'));
    expect(find.text('Explore Tala'), findsOneWidget);
    await tap(t, find.text('Explore Courses'));
    expect(courses, 1);
    await tap(t, find.text('Visit Guest Home'));
    expect(home, 1);
    await tap(t, find.text('Back to Riyaaz'));
    expect(find.text('Make Time for Riyaaz'), findsOneWidget);
  });

  testWidgets('Shruti is visual only and says so', (t) async {
    await pump(t);
    await tap(t, find.text('Start with Shruti'));
    await tap(t, find.bySemanticsLabel('Ri (D)'));
    expect(find.text('Simulated Preview Ready · Ri (D)'), findsOneWidget);
    // The breathing pulse repeats while playing: pump, don't settle.
    await t.tap(find.bySemanticsLabel('Play preview'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Playing (Simulated) · Ri (D)'), findsOneWidget);
    expect(find.textContaining('no real audio'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Pause preview'));
    await t.pumpAndSettle();
    expect(find.text('Paused · Ri (D)'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Unavailable State'));
    expect(find.text('Audio preview not yet available'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Restore Preview'));
    expect(find.text('Simulated Preview Ready · Ri (D)'), findsOneWidget);
  });

  testWidgets('Tala markers move the highlighted beat', (t) async {
    await pump(t);
    await tap(t, find.text('Explore Tala').first);
    expect(find.text('Beat 1 — Cycle Start'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Beat 3 — Mid-Cycle'));
    expect(find.text('Beat 3 — Mid-Cycle'), findsOneWidget);
    expect(find.text('Beat 1 — Cycle Start'), findsNothing);
  });

  testWidgets('Play Cycle walks the beats and wraps to Sam; a tap stops it', (
    t,
  ) async {
    await pump(t);
    await tap(t, find.text('Explore Tala').first);
    await t.ensureVisible(find.bySemanticsLabel('Play Cycle'));
    await t.pumpAndSettle();
    // Fixed pumps only: settling would let extra beats pass.
    await t.tap(find.bySemanticsLabel('Play Cycle'));
    await t.pump();
    await t.pump(SvMotion.talaBeat);
    expect(find.text('Beat 2 — Continuing Pulse'), findsOneWidget);
    for (int i = 0; i < 3; i++) {
      await t.pump(SvMotion.talaBeat);
    }
    expect(find.text('Beat 1 — Cycle Start'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Beat 3 — Mid-Cycle'));
    await t.pump();
    expect(find.bySemanticsLabel('Play Cycle'), findsOneWidget);
    await t.pump(SvMotion.talaBeat * 2);
    await t.pumpAndSettle();
    expect(find.text('Beat 3 — Mid-Cycle'), findsOneWidget);
  });

    testWidgets('back returns to the introduction before leaving', (t) async {
    await pump(t);
    await tap(t, find.text('Start with Shruti'));
    await tap(t, find.byTooltip('Back'));
    expect(find.text('Make Time for Riyaaz'), findsOneWidget);
  });

  for (final int step in <int>[0, 1, 2]) {
    testWidgets('step $step meets tap-target, label and contrast guidelines', (
      t,
    ) async {
      final SemanticsHandle h = t.ensureSemantics();
      await pump(t);
      if (step > 0) await tap(t, find.text('Start with Shruti'));
      if (step > 1) await tap(t, find.text('Explore Tala Next'));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      h.dispose();
    });

    testWidgets('step $step: no overflow at 2x text on a 320 dp phone', (
      t,
    ) async {
      await pump(t, scale: 2, size: const Size(320, 640));
      if (step > 0) await tap(t, find.text('Start with Shruti'));
      if (step > 1) await tap(t, find.text('Explore Tala Next'));
      expect(t.takeException(), isNull);
    });
  }
}
