import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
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
    testWidgets('Events and Community show finished empty states with a '
        'booking action', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      int booked = 0;
      for (final Widget s in <Widget>[
        EventsScreen(onBookDemo: () => booked++),
        CommunityScreen(onBookDemo: () => booked++),
      ]) {
        await tester.pumpWidget(app(Scaffold(body: s)));
        await tester.pumpAndSettle();
        expect(find.byType(AppBar), findsNothing);
        await tester.tap(find.text('Book a Free Demo Class'));
        await tester.pumpAndSettle();
      }
      expect(booked, 2);
    });

    testWidgets('My Journey: sign-in explains it is not available yet', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(Scaffold(body: MyJourneyScreen(onBookDemo: () {}))),
      );
      expect(find.text('Welcome, Music Explorer'), findsOneWidget);
      await tester.tap(find.text(MyJourneyScreen.signInLabel));
      await tester.pumpAndSettle();
      expect(find.text(MyJourneyScreen.signInSoonTitle), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(MyJourneyScreen.signInSoonTitle), findsNothing);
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
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(
          find.text(DraftContent.label.toUpperCase()),
          findsNothing,
          reason: tab,
        );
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
