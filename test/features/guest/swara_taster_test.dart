import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/guest/screens/swara_taster_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget w, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: Scaffold(body: w),
);

void main() {
  testWidgets('climb the swaras in order, then get a course suggestion', (
    t,
  ) async {
    t.view.physicalSize = const Size(412, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    int demo = 0;
    await t.pumpWidget(
      _app(
        SwaraTasterScreen(onBookDemo: () => demo++, onExploreCourses: () {}),
      ),
    );
    await t.pumpAndSettle();
    final Finder tiles = find.descendant(
      of: find.bySemanticsLabel(RegExp('Swara staircase')),
      matching: find.byType(GestureDetector),
    );
    expect(tiles, findsNWidgets(8));
    // Out of order: a hint, no progress.
    await t.tap(tiles.at(3));
    await t.pumpAndSettle();
    expect(find.textContaining('Next is Sa'), findsOneWidget);
    for (int i = 0; i < 8; i++) {
      await t.tap(tiles.at(i));
      await t.pumpAndSettle();
    }
    expect(find.text('You climbed the whole scale!'), findsOneWidget);
    expect(find.text('Book a Free Demo'), findsNothing);
    await t.tap(find.text('Bowing them'));
    await t.pumpAndSettle();
    expect(find.text('Try Violin'), findsOneWidget);
    await t.tap(find.text('Book a Free Demo'));
    expect(demo, 1);
  });

  testWidgets('fits 320 dp at 2x text', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(
        SwaraTasterScreen(onBookDemo: () {}, onExploreCourses: () {}),
        scale: 2,
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
