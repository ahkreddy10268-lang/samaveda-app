import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/courses_screen.dart';
import 'package:hemanthreddy/features/community/presentation/community_screen.dart';
import 'package:hemanthreddy/features/events/presentation/events_screen.dart';
import 'package:hemanthreddy/features/guest/screens/my_journey_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

Widget app(Widget home, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: home,
);

void main() {
  group('Book Your Demo', () {
    testWidgets('course detail pre-selects its course', (tester) async {
      setViewport(tester, logical: const Size(412, 2600));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CourseListCard, 'Keyboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(CourseDetailScreen.bookDemoLabel));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DemoRequestScreen>(find.byType(DemoRequestScreen))
            .courseId,
        'keyboard',
      );
    });
  });

  group('Tab screens', () {
    testWidgets('My Journey: no request offers a demo and lookup (G41)', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      int booked = 0;
      await tester.pumpWidget(
        app(Scaffold(body: MyJourneyScreen(onBookDemo: () => booked++))),
      );
      await tester.pumpAndSettle();
      expect(find.text(MyJourneyScreen.noRequestTitle), findsOneWidget);
      expect(find.text(MyJourneyScreen.findLabel), findsOneWidget);
      await tester.tap(find.text('Request a Free Demo'));
      expect(booked, 1);
    });

    testWidgets('no draft frames anywhere in the client app', (tester) async {
      setViewport(tester, logical: const Size(412, 3000));
      await launchApp(tester, returningUser: true);
      for (final String tab in <String>[
        'Courses',
        'Events',
        'Community',
        'Journey',
        'Home',
      ]) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(find.text('DRAFT · NOT VERIFIED'), findsNothing, reason: tab);
      }
    });

    for (final double scale in <double>[1, 2]) {
      for (final Size size in <Size>[
        const Size(360, 800),
        const Size(402, 874),
      ]) {
        testWidgets('${size.width.toInt()} dp at text ×$scale: no overflow', (
          tester,
        ) async {
          setViewport(tester, logical: size);
          for (final Widget s in <Widget>[
            const DemoRequestScreen(courseId: 'violin', branchId: 'madinaguda'),
            Scaffold(body: EventsScreen(onBookDemo: () {})),
            Scaffold(body: CommunityScreen(onBookDemo: () {})),
            Scaffold(
              body: MyJourneyScreen(
                onBookDemo: () {},
                onViewIntroduction: () {},
              ),
            ),
          ]) {
            await tester.pumpWidget(app(s, scale: scale));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$s');
          }
        });
      }
    }
  });
}
