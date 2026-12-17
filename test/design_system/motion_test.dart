import 'package:animations/animations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';

/// Motion guide step 1: transitions, tab fade-through, haptics, error shake,
/// count-up, shimmer and entrances — and their Reduce Motion paths.
Widget app(Widget child, {bool reduced = false}) => MaterialApp(
  theme: SvTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Scaffold(body: child),
  ),
);

/// Records haptic calls sent to the platform.
List<String> recordHaptics(WidgetTester t) {
  final List<String> calls = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (MethodCall call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  return calls;
}

void main() {
  testWidgets('pushes use the shared-axis transition', (WidgetTester t) async {
    final GlobalKey<NavigatorState> nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        navigatorKey: nav,
        home: const Text('first'),
      ),
    );
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('second')),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(SharedAxisTransition), findsWidgets);
    await t.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
  });

  group('SvTabStack', () {
    Future<double> midOpacity(WidgetTester t, {required bool reduced}) async {
      Widget stack(int i) => app(
        SvTabStack(index: i, children: const <Widget>[Text('A'), Text('B')]),
        reduced: reduced,
      );
      await t.pumpWidget(stack(0));
      await t.pumpWidget(stack(1));
      await t.pump(const Duration(milliseconds: 120));
      final FadeTransition f = t.widget(
        find
            .ancestor(
              of: find.byType(IndexedStack),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      final double o = f.opacity.value;
      await t.pumpAndSettle();
      expect(t.widget<IndexedStack>(find.byType(IndexedStack)).index, 1);
      return o;
    }

    testWidgets('fades the new tab in', (WidgetTester t) async {
      expect(await midOpacity(t, reduced: false), lessThan(1));
    });

    testWidgets('is instant under Reduce Motion', (WidgetTester t) async {
      expect(await midOpacity(t, reduced: true), 1);
    });
  });

  group('haptics', () {
    testWidgets('filled pill gives a light tick, outlined none', (
      WidgetTester t,
    ) async {
      final List<String> calls = recordHaptics(t);
      int taps = 0;
      await t.pumpWidget(
        app(
          Column(
            children: <Widget>[
              SvPill(label: 'Submit', onPressed: () => taps++),
              SvPill(
                label: 'Later',
                style: SvPillStyle.outlined,
                onPressed: () => taps++,
              ),
            ],
          ),
        ),
      );
      await t.tap(find.text('Submit'));
      await t.tap(find.text('Later'));
      expect(taps, 2);
      expect(calls, <String>['HapticFeedbackType.lightImpact']);
    });

    testWidgets('bottom nav clicks only when the tab changes', (
      WidgetTester t,
    ) async {
      final List<String> calls = recordHaptics(t);
      final List<int> picked = <int>[];
      await t.pumpWidget(
        app(
          SvBottomNav(
            destinations: SvTabs.admin,
            currentIndex: 0,
            onSelect: picked.add,
          ),
        ),
      );
      await t.tap(find.text(SvTabs.admin[0].label));
      await t.tap(find.text(SvTabs.admin[1].label));
      expect(picked, <int>[0, 1]);
      expect(calls, <String>['HapticFeedbackType.selectionClick']);
    });
  });

  group('field error', () {
    Widget field(String? error, {bool reduced = false}) => app(
      SvField(label: 'Mobile', error: error),
      reduced: reduced,
    );

    double dx(WidgetTester t) => t
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(SvShake),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .getTranslation()
        .x;

    testWidgets('shakes once with a light haptic', (WidgetTester t) async {
      final List<String> calls = recordHaptics(t);
      await t.pumpWidget(field(null));
      await t.pumpWidget(field('Enter a 10-digit number'));
      await t.pump(const Duration(milliseconds: 40));
      expect(dx(t).abs(), greaterThan(0.5));
      await t.pumpAndSettle();
      expect(dx(t), 0);
      expect(calls, <String>['HapticFeedbackType.lightImpact']);
    });

    testWidgets('haptic but no movement under Reduce Motion', (
      WidgetTester t,
    ) async {
      final List<String> calls = recordHaptics(t);
      await t.pumpWidget(field(null, reduced: true));
      await t.pumpWidget(field('Enter a 10-digit number', reduced: true));
      await t.pump(const Duration(milliseconds: 40));
      expect(dx(t), 0);
      expect(calls, hasLength(1));
    });
  });

  group('SvCountUp', () {
    testWidgets('counts up to the final text', (WidgetTester t) async {
      await t.pumpWidget(app(const SvCountUp('₹ 1,23,456 due')));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('₹ 1,23,456 due'), findsNothing);
      await t.pumpAndSettle();
      expect(find.text('₹ 1,23,456 due'), findsOneWidget);
      expect(find.bySemanticsLabel('₹ 1,23,456 due'), findsOneWidget);
    });

    testWidgets('shows the value at once under Reduce Motion', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(app(const SvCountUp('92%'), reduced: true));
      expect(find.text('92%'), findsOneWidget);
    });

    testWidgets('leaves text without a number alone', (WidgetTester t) async {
      await t.pumpWidget(app(const SvCountUp('Not yet')));
      expect(find.text('Not yet'), findsOneWidget);
    });
  });

  testWidgets('entrance fades in, static under Reduce Motion', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(app(const SvEntrance(index: 2, child: Text('Hi'))));
    expect(find.byType(FadeTransition), findsWidgets);
    await t.pumpAndSettle();
    expect(find.text('Hi'), findsOneWidget);

    await t.pumpWidget(
      app(const SvEntrance(index: 2, child: Text('Hi')), reduced: true),
    );
    expect(
      find.ancestor(of: find.text('Hi'), matching: find.byType(Animate)),
      findsNothing,
    );
  });

  testWidgets('skeleton shimmers, static under Reduce Motion', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(app(const SvSkeleton()));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(ShaderMask), findsOneWidget);
    await t.pumpWidget(app(const SvSkeleton(), reduced: true));
    await t.pump();
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });
}
