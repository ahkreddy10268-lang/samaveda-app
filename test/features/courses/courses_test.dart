import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/features/courses/data/course_catalog.dart';
import 'package:hemanthreddy/features/courses/data/course_stitch.dart';
import 'package:hemanthreddy/features/courses/domain/course.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/courses_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

/// Stitch G22 Course Directory and G23 Course Details.
const List<Course> courses = CourseCatalog.courses;
const String directoryTitle = 'Explore Our Courses';

Finder get listingCards => find.byType(CourseListCard);
Finder get detail => find.byType(CourseDetailScreen);

/// The real app, past Splash (returning user), with the Courses tab open.
Future<void> openCoursesTab(WidgetTester tester) async {
  setViewport(tester, logical: const Size(412, 2600));
  await launchApp(tester, returningUser: true);
  await tester.tap(find.text('Courses'));
  await tester.pumpAndSettle();
}

Future<void> tapListingCard(WidgetTester tester, String name) async {
  final Finder card = find.widgetWithText(CourseListCard, name).first;
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Widget screen(Widget child, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: Scaffold(body: child),
);

void main() {
  group('Listing', () {
    testWidgets('shows exactly Vocal, Violin, Keyboard in order', (
      tester,
    ) async {
      await openCoursesTab(tester);
      expect(find.text(directoryTitle), findsOneWidget);
      expect(listingCards, findsNWidgets(3));
      expect(
        tester
            .widgetList<CourseListCard>(listingCards)
            .map((CourseListCard c) => c.course.name),
        <String>['Vocal', 'Violin', 'Keyboard'],
      );
      expect(find.byType(AppBottomNav), findsOneWidget);
      for (final Course c in courses) {
        expect(find.text(CourseStitchContent.of(c.id)!.blurb), findsOneWidget);
      }
    });

    testWidgets('category chips narrow the list; All restores it', (
      tester,
    ) async {
      await openCoursesTab(tester);
      await tester.tap(find.bySemanticsLabel('Show Instrumental courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsNWidgets(2));
      expect(find.widgetWithText(CourseListCard, 'Vocal'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Show Vocal courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Show All courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsNWidgets(3));
    });

    testWidgets('search narrows; no match shows the empty state and Reset '
        'Search restores the list', (tester) async {
      await openCoursesTab(tester);
      await tester.enterText(find.byType(TextField), 'key');
      await tester.pumpAndSettle();
      expect(listingCards, findsOneWidget);
      expect(find.widgetWithText(CourseListCard, 'Keyboard'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Tabla lessons');
      await tester.pumpAndSettle();
      expect(listingCards, findsNothing);
      expect(find.text('No matching courses found.'), findsOneWidget);
      expect(find.text('Veena'), findsNothing);

      await tester.tap(find.text('Reset Search'));
      await tester.pumpAndSettle();
      expect(listingCards, findsNWidgets(3));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });
  });

  group('Detail', () {
    for (final Course course in courses) {
      testWidgets('${course.name}: card grows into its full-screen detail; '
          'Back returns to the listing', (tester) async {
        await openCoursesTab(tester);
        await tapListingCard(tester, course.name);

        expect(tester.widget<CourseDetailScreen>(detail).course.id, course.id);
        final CourseStitch s = CourseStitchContent.of(course.id)!;
        expect(find.text(s.about), findsOneWidget);
        expect(find.text(s.explore.first), findsOneWidget);
        expect(find.text(s.branches.first.$2), findsOneWidget);
        expect(find.text(CourseDetailScreen.bookDemoLabel), findsOneWidget);
        // Stitch G23 has no bottom navigation.
        expect(find.byType(AppBottomNav), findsNothing);

        expect(await tester.binding.handlePopRoute(), isTrue);
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(find.text(directoryTitle), findsOneWidget);
      });

      testWidgets('${course.name}: back button returns to the listing', (
        tester,
      ) async {
        await openCoursesTab(tester);
        await tapListingCard(tester, course.name);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(listingCards, findsNWidgets(3));
      });
    }

    testWidgets('Request a Free Demo opens booking; Back returns to the '
        'course', (tester) async {
      await openCoursesTab(tester);
      await tapListingCard(tester, 'Vocal');
      await tester.ensureVisible(find.text(CourseDetailScreen.bookDemoLabel));
      await tester.tap(find.text(CourseDetailScreen.bookDemoLabel));
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsNothing);
      expect(tester.widget<CourseDetailScreen>(detail).course.id, 'vocal');
    });

    testWidgets('Explore Other Courses swaps the course; Explore All Courses '
        'returns to the directory', (tester) async {
      await openCoursesTab(tester);
      await tapListingCard(tester, 'Vocal');
      await tester.ensureVisible(find.bySemanticsLabel(RegExp('^Violin')));
      await tester.tap(find.bySemanticsLabel(RegExp('^Violin')));
      await tester.pumpAndSettle();
      expect(tester.widget<CourseDetailScreen>(detail).course.id, 'violin');

      await tester.ensureVisible(find.text('Explore All Courses'));
      await tester.tap(find.text('Explore All Courses'));
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.text(directoryTitle), findsOneWidget);
    });

    testWidgets('Guest Home course card opens detail; Back returns Home', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: true);
      final Finder violin = find.descendant(
        of: find.byType(GuestHomeScreen),
        matching: find.text('Violin'),
      );
      await tester.scrollUntilVisible(
        violin,
        300,
        scrollable: find
            .descendant(
              of: find.byType(GuestHomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(violin);
      await tester.pumpAndSettle();
      expect(tester.widget<CourseDetailScreen>(detail).course.id, 'violin');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.byType(GuestHomeScreen), findsOneWidget);
    });
  });

  group('Layout', () {
    const Map<String, Size> sizes = <String, Size>{
      '402': Size(402, 874),
      '360': Size(360, 800),
    };
    for (final MapEntry<String, Size> size in sizes.entries) {
      for (final double scale in <double>[1, 1.3, 2]) {
        testWidgets('${size.key} dp at text ×$scale: no overflow', (
          tester,
        ) async {
          setViewport(tester, logical: size.value);
          await tester.pumpWidget(
            screen(
              CoursesScreen(
                onCourseSelected: (_) {},
                onBookDemo: () {},
                onBranchesSelected: () {},
              ),
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'listing');

          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'no results');

          for (final Course c in courses) {
            await tester.pumpWidget(
              screen(
                CourseDetailScreen(
                  course: c,
                  onBack: () {},
                  onBookDemo: () {},
                  onCourseSelected: (_) {},
                  onQuestions: () {},
                  onAllCourses: () {},
                ),
                scale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: c.name);
            expect(
              tester.getSize(find.byTooltip('Back')).shortestSide,
              greaterThanOrEqualTo(48),
            );
          }
        });
      }
    }
  });
}
