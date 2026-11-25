import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/courses/data/course_catalog.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/courses_screen.dart';
import 'package:hemanthreddy/features/guest/screens/community_screen.dart';
import 'package:hemanthreddy/features/guest/screens/events_screen.dart';
import 'package:hemanthreddy/features/guest/screens/my_journey_screen.dart';
import 'package:hemanthreddy/features/guest/widgets/demo_cta.dart';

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

Finder get continueBooking => find.text('Continue Booking');

void main() {
  group('Book Your Demo', () {
    testWidgets('Continue is disabled until course and branch are chosen', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 1400));
      await tester.pumpWidget(app(const DemoRequestScreen()));
      FilledButton cta() => tester.widget<FilledButton>(
        find.ancestor(of: continueBooking, matching: find.byType(FilledButton)),
      );
      expect(cta().onPressed, isNull);

      await tester.tap(find.bySemanticsLabel('Violin, free demo class'));
      await tester.pumpAndSettle();
      expect(cta().onPressed, isNull);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Miyapur'));
      await tester.pumpAndSettle();
      expect(cta().onPressed, isNotNull);
    });

    testWidgets('offers exactly the approved courses and five branches, and '
        'shows no invented dates', (tester) async {
      setViewport(tester, logical: const Size(402, 1400));
      await tester.pumpWidget(app(const DemoRequestScreen()));
      for (final c in CourseCatalog.courses) {
        expect(
          find.bySemanticsLabel('${c.name}, free demo class'),
          findsOneWidget,
        );
      }
      expect(find.byType(ChoiceChip), findsNWidgets(5));
      for (final b in BranchCatalog.branches) {
        expect(find.widgetWithText(ChoiceChip, b.name), findsOneWidget);
      }
      expect(find.text('Scheduling opens soon'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d{1,2}\s?(AM|PM)')), findsNothing);
    });

    testWidgets('Continue Booking says honestly that nothing was sent', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 1400));
      await tester.pumpWidget(
        app(const DemoRequestScreen(courseId: 'vocal', branchId: 'kondapur')),
      );
      await tester.tap(continueBooking);
      await tester.pumpAndSettle();
      expect(find.text(DemoRequestScreen.notSentTitle), findsOneWidget);
      expect(find.textContaining('no request has been sent'), findsOneWidget);
      expect(find.text('Vocal'), findsWidgets);
      expect(find.text('Kondapur'), findsWidgets);
      expect(
        find.textContaining(RegExp('confirmed|success', caseSensitive: false)),
        findsNothing,
      );
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text(DemoRequestScreen.notSentTitle), findsNothing);
    });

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
