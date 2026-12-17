import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
import 'package:hemanthreddy/features/courses/data/course_catalog.dart';
import 'package:hemanthreddy/features/courses/domain/course.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/courses_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

const List<Course> courses = CourseCatalog.courses;

Finder get listingCards => find.byType(CourseListCard);
Finder get detail => find.byType(CourseDetailScreen);

/// The real app, past Splash (returning user), with the Courses tab open.
/// Tall viewport so the lazily built list has all three cards; real phone
/// sizes are covered by the Layout group.
Future<void> openCoursesTab(WidgetTester tester) async {
  setViewport(tester, logical: const Size(412, 2600));
  await launchApp(tester, returningUser: true);
  await tester.tap(find.text('Courses'));
  await tester.pumpAndSettle();
}

Future<void> tapListingCard(WidgetTester tester, String name) async {
  final Finder card = find.widgetWithText(CourseListCard, name);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

/// One screen in the app theme under [policy], at [scale] text size.
Widget screen(
  Widget child, {
  ContentPolicy policy = ContentPolicy.review,
  double scale = 1,
}) => ContentPolicyScope(
  policy: policy,
  child: MaterialApp(
    theme: AppTheme.light(),
    builder: (BuildContext context, Widget? c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: c!,
    ),
    home: Scaffold(body: child),
  ),
);

void main() {
  group('Listing', () {
    testWidgets('shows exactly Vocal, Violin, Keyboard in order', (
      tester,
    ) async {
      await openCoursesTab(tester);
      expect(find.text('Course Directory'), findsOneWidget);
      expect(listingCards, findsNWidgets(3));
      final List<String> names = tester
          .widgetList<CourseListCard>(listingCards)
          .map((CourseListCard c) => c.course.name)
          .toList();
      expect(names, <String>['Vocal', 'Violin', 'Keyboard']);
      expect(courses.map((Course c) => c.id), <String>[
        'vocal',
        'violin',
        'keyboard',
      ]);
      // The five-item Guest bar stays.
      expect(find.byType(AppBottomNav), findsOneWidget);
    });

    testWidgets('filter chips narrow the list; All restores it', (
      tester,
    ) async {
      await openCoursesTab(tester);
      await tester.tap(find.bySemanticsLabel('Show Violin courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsOneWidget);
      expect(find.widgetWithText(CourseListCard, 'Violin'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Show All courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsNWidgets(3));
    });

    testWidgets('search matches course names; no match shows the empty '
        'state and Browse All Courses resets', (tester) async {
      await openCoursesTab(tester);
      await tester.enterText(find.byType(TextField), 'key');
      await tester.pumpAndSettle();
      expect(listingCards, findsOneWidget);
      expect(find.widgetWithText(CourseListCard, 'Keyboard'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Tabla lessons');
      await tester.pumpAndSettle();
      expect(listingCards, findsNothing);
      expect(find.text('No Courses Found'), findsOneWidget);
      expect(
        find.textContaining('"Tabla lessons"', findRichText: true),
        findsOneWidget,
      );
      // Figma's suggestions include an unapproved course.
      expect(find.text('Veena'), findsNothing);

      await tester.tap(find.text('Browse All Courses'));
      await tester.pumpAndSettle();
      expect(listingCards, findsNWidgets(3));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('release builds show no draft copy and no unapproved images', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 874));
      await tester.pumpWidget(
        screen(
          CoursesScreen(onCourseSelected: (_) {}),
          policy: ContentPolicy.release,
        ),
      );
      expect(find.byType(DraftContent), findsNothing);
      expect(find.text('DRAFT · NOT VERIFIED'), findsNothing);
      for (final Course c in courses) {
        expect(find.text(c.draft!.title), findsNothing);
        expect(find.text(c.draft!.duration), findsNothing);
        expect(find.text(c.draft!.level), findsNothing);
      }
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('review builds show Figma copy without a badge', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 874));
      await tester.pumpWidget(screen(CoursesScreen(onCourseSelected: (_) {})));
      expect(find.text(courses.first.draft!.title), findsOneWidget);
      expect(find.text('DRAFT · NOT VERIFIED'), findsNothing); // D76: no badge
    });
  });

  group('Detail', () {
    for (final Course course in courses) {
      testWidgets('${course.name}: card opens its detail; Back returns to '
          'the listing', (tester) async {
        await openCoursesTab(tester);
        await tapListingCard(tester, course.name);

        expect(detail, findsOneWidget);
        expect(tester.widget<CourseDetailScreen>(detail).course.id, course.id);
        expect(
          find.descendant(of: detail, matching: find.text(course.name)),
          findsOneWidget,
        );
        expect(find.text(CourseDetailScreen.bookDemoLabel), findsOneWidget);
        expect(find.byType(AppBottomNav), findsOneWidget);

        expect(await tester.binding.handlePopRoute(), isTrue);
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(find.text('Course Directory'), findsOneWidget);
      });

      testWidgets('${course.name}: hero back button returns to the listing', (
        tester,
      ) async {
        await openCoursesTab(tester);
        await tapListingCard(tester, course.name);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(listingCards, findsNWidgets(3));
      });

      testWidgets('${course.name}: Book a Free Demo Class opens booking; '
          'Back returns to the course', (tester) async {
        await openCoursesTab(tester);
        await tapListingCard(tester, course.name);
        await tester.tap(find.text(CourseDetailScreen.bookDemoLabel));
        await tester.pumpAndSettle();
        expect(find.byType(DemoRequestScreen), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(DemoRequestScreen), findsNothing);
        expect(tester.widget<CourseDetailScreen>(detail).course.id, course.id);
      });

      testWidgets('${course.name}: release detail has no draft copy', (
        tester,
      ) async {
        setViewport(tester, logical: const Size(402, 874));
        await tester.pumpWidget(
          screen(
            CourseDetailScreen(
              course: course,
              onBack: () {},
              onBookDemo: () {},
            ),
            policy: ContentPolicy.release,
          ),
        );
        final CourseDraft d = course.draft!;
        for (final String s in <String>[
          d.overview,
          ...d.outcomes,
          for (final CourseModule m in d.modules) m.summary,
          for (final CourseFact f in d.facts) f.value,
        ]) {
          expect(find.text(s), findsNothing, reason: s);
        }
        expect(find.text('Overview'), findsNothing);
        expect(find.text(course.name), findsOneWidget);
        expect(find.text(CourseDetailScreen.bookDemoLabel), findsOneWidget);
      });
    }

    testWidgets('Guest Home course card opens detail; Back returns Home', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await launchApp(tester, returningUser: true);
      // G14 "Explore Your Musical Interests" Violin card.
      await tester.scrollUntilVisible(
        find.descendant(
          of: find.byType(GuestHomeScreen),
          matching: find.text('Violin'),
        ),
        300,
        scrollable: find
            .descendant(
              of: find.byType(GuestHomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(GuestHomeScreen),
          matching: find.text('Violin'),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<CourseDetailScreen>(detail).course.id, 'violin');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      // Home keeps its scroll position; its hero is above.
      await tester.scrollUntilVisible(
        find.text(GuestHomeScreen.heroTitle),
        -300,
        scrollable: find
            .descendant(
              of: find.byType(GuestHomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
    });

    testWidgets('Courses tab while a course is open returns to the listing', (
      tester,
    ) async {
      await openCoursesTab(tester);
      await tapListingCard(tester, 'Vocal');
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(listingCards, findsNWidgets(3));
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
            screen(CoursesScreen(onCourseSelected: (_) {}), scale: scale),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'listing');

          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'no results');

          for (final Course c in courses) {
            await tester.pumpWidget(
              screen(
                CourseDetailScreen(course: c, onBack: () {}, onBookDemo: () {}),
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
