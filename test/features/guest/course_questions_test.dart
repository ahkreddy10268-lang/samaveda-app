import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/guest/screens/course_questions_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/first_run.dart';

Widget _app(Widget home, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: home,
);

void main() {
  testWidgets('GU04: tabs switch courses; unconfirmed answers say so', (
    tester,
  ) async {
    final List<String> booked = <String>[];
    await tester.pumpWidget(
      _app(
        CourseQuestionsScreen(
          onBack: () {},
          onBookDemo: booked.add,
          onContact: () {},
          courseId: 'violin',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Violin · Course Questions'), findsOneWidget);
    // First answer is open and unconfirmed.
    expect(find.text(CourseQuestionsScreen.pending), findsOneWidget);
    expect(find.text(CourseQuestionsScreen.unavailable), findsOneWidget);

    await tester.tap(
      find.text('Which Hyderabad branches list Violin classes?'),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Violin is listed at Nallagandla'),
      findsOneWidget,
    );
    expect(find.text(CourseQuestionsScreen.pending), findsNothing);

    await tester.tap(find.text('Keyboard'));
    await tester.pumpAndSettle();
    expect(find.text('Keyboard · Course Questions'), findsOneWidget);
    expect(find.textContaining('Veena'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Book a Free Demo'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Book a Free Demo'));
    expect(booked, <String>['keyboard']);
  });

  for (final double scale in <double>[1, 2]) {
    testWidgets('GU04 fits 320 dp at ${scale}x text', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          CourseQuestionsScreen(
            onBack: () {},
            onBookDemo: (_) {},
            onContact: () {},
          ),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Home › Course Questions opens GU04, not the FAQ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await launchApp(tester, returningUser: true);
    final Finder entry = find.text('Course Questions');
    await tester.scrollUntilVisible(
      entry,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(CourseQuestionsScreen), findsOneWidget);
  });
}
