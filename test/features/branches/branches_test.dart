import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/core/widgets/draft_content.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/branches/domain/branch.dart';
import 'package:hemanthreddy/features/branches/presentation/branch_detail_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branches_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/guest/widgets/demo_cta.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

const List<Branch> branches = BranchCatalog.branches;

Finder get branchCards => find.byType(BranchCard);
Finder get listing => find.byType(BranchesScreen);
Finder get detail => find.byType(BranchDetailScreen);
Finder get entry => find.bySemanticsLabel('Our Branches');

Future<void> back(WidgetTester tester) async {
  expect(await tester.binding.handlePopRoute(), isTrue);
  await tester.pumpAndSettle();
}

/// Real app → Courses tab → Our Branches. Tall viewport so every lazily
/// built card exists; phone sizes are covered by the Layout group.
Future<void> openBranches(WidgetTester tester) async {
  setViewport(tester, logical: const Size(412, 2600));
  await launchApp(tester, returningUser: true);
  await tester.tap(find.text('Courses'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(entry);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> openBranch(WidgetTester tester, Branch b) async {
  await tester.tap(find.bySemanticsLabel(b.title));
  await tester.pumpAndSettle();
}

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
  test('exactly the five confirmed branches, in the owner\'s order', () {
    expect(branches.map((Branch b) => b.name), <String>[
      'Gachibowli',
      'Kondapur',
      'Nallagandla',
      'Miyapur',
      'Madinaguda',
    ]);
    for (final Branch b in branches) {
      expect(BranchCatalog.byId(b.id), same(b));
      for (final String id in b.draft?.coursesOffered ?? <String>[]) {
        expect(<String>['vocal', 'violin', 'keyboard'], contains(id));
      }
    }
  });

  group('Listing', () {
    testWidgets('Course Directory entry opens all five branch cards', (
      tester,
    ) async {
      await openBranches(tester);
      expect(find.text('Our Branches'), findsOneWidget);
      expect(branchCards, findsNWidgets(5));
      expect(
        tester
            .widgetList<BranchCard>(branchCards)
            .map((BranchCard c) => c.branch.name),
        branches.map((Branch b) => b.name),
      );
      expect(find.byType(AppBottomNav), findsOneWidget);
      // Figma's course counts contradict the three approved courses.
      expect(find.textContaining('Courses Available'), findsNothing);
    });

    testWidgets('back button and Android Back return to the Directory', (
      tester,
    ) async {
      await openBranches(tester);
      await tester.tap(find.byTooltip('Back to courses'));
      await tester.pumpAndSettle();
      expect(listing, findsNothing);
      expect(find.text('Course Directory'), findsOneWidget);

      await tester.tap(entry);
      await tester.pumpAndSettle();
      await back(tester);
      expect(listing, findsNothing);
      expect(find.text('Course Directory'), findsOneWidget);
    });

    testWidgets('entry is hidden when a search has no results', (tester) async {
      setViewport(tester, logical: const Size(412, 2600));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(entry, findsNothing);
    });

    testWidgets('release listing shows names only, no draft addresses', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 2600));
      await tester.pumpWidget(
        screen(
          BranchesScreen(onBranchSelected: (_) {}, onBack: () {}),
          policy: ContentPolicy.release,
        ),
      );
      for (final Branch b in branches) {
        expect(find.text(b.title), findsOneWidget);
        expect(find.text(b.draft!.shortAddress), findsNothing);
      }
      expect(find.text(DraftContent.label.toUpperCase()), findsNothing);
      expect(find.byType(Image), findsNothing);
    });
  });

  group('Detail', () {
    for (final Branch b in branches) {
      testWidgets('${b.name}: opens, books a demo, and Back returns', (
        tester,
      ) async {
        await openBranches(tester);
        await openBranch(tester, b);
        expect(tester.widget<BranchDetailScreen>(detail).branch.id, b.id);
        expect(
          find.descendant(of: detail, matching: find.text(b.title)),
          findsOneWidget,
        );
        expect(find.byType(AppBottomNav), findsOneWidget);

        await tester.tap(find.text(BranchDetailScreen.bookDemoLabel));
        await tester.pumpAndSettle();
        expect(find.byType(DemoRequestScreen), findsOneWidget);
        await back(tester);
        expect(find.byType(DemoRequestScreen), findsNothing);
        expect(detail, findsOneWidget);

        await back(tester);
        expect(detail, findsNothing);
        expect(branchCards, findsNWidgets(5));
      });

      testWidgets('${b.name}: hero back button returns to the listing', (
        tester,
      ) async {
        await openBranches(tester);
        await openBranch(tester, b);
        await tester.tap(find.byTooltip('Back to branches'));
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(listing, findsOneWidget);
      });

      testWidgets('${b.name}: release detail has no draft copy', (
        tester,
      ) async {
        setViewport(tester, logical: const Size(402, 874));
        await tester.pumpWidget(
          screen(
            BranchDetailScreen(
              branch: b,
              onBack: () {},
              onBookDemo: () {},
              onCourseSelected: (_) {},
            ),
            policy: ContentPolicy.release,
          ),
        );
        final BranchDraft d = b.draft!;
        for (final String? s in <String?>[
          d.shortAddress,
          d.fullAddress,
          d.weekdayHours,
          d.sundayNote,
        ]) {
          if (s != null) expect(find.text(s), findsNothing, reason: s);
        }
        expect(find.textContaining('Phone'), findsNothing);
        expect(find.text('Location & Details'), findsNothing);
        expect(find.text(b.title), findsOneWidget);
        expect(find.text(BranchDetailScreen.bookDemoLabel), findsOneWidget);
      });
    }

    testWidgets('Gachibowli review detail: draft details, approved course '
        'chips only, maps disabled, phone not a link', (tester) async {
      setViewport(tester, logical: const Size(402, 2000));
      await tester.pumpWidget(
        screen(
          BranchDetailScreen(
            branch: branches.first,
            onBack: () {},
            onBookDemo: () {},
            onCourseSelected: (_) {},
          ),
        ),
      );
      final BranchDraft d = branches.first.draft!;
      expect(find.text(d.fullAddress!), findsOneWidget);
      expect(find.text('Phone: ${d.phone}'), findsOneWidget);
      expect(find.text(DraftContent.label.toUpperCase()), findsOneWidget);
      expect(find.text('Saraswati Veena'), findsNothing);
      expect(find.byType(ActionChip), findsNWidgets(3));
      final FilledButton maps = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Open in Google Maps'),
      );
      expect(maps.onPressed, isNull);
    });

    testWidgets('course chip opens the course; Back walks the whole stack '
        'to Home', (tester) async {
      await openBranches(tester);
      await openBranch(tester, branches.first);
      await tester.tap(find.widgetWithText(ActionChip, 'Violin'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CourseDetailScreen>(find.byType(CourseDetailScreen))
            .course
            .id,
        'violin',
      );

      await back(tester); // → branch detail
      expect(tester.widget<BranchDetailScreen>(detail).branch.id, 'gachibowli');
      await back(tester); // → branch listing
      expect(listing, findsOneWidget);
      await back(tester); // → Course Directory
      expect(find.text('Course Directory'), findsOneWidget);
      await back(tester); // → Home
      expect(find.text('Where Tradition Meets Excellence'), findsOneWidget);
    });

    testWidgets('tapping the Courses tab from a branch resets to the '
        'Directory', (tester) async {
      await openBranches(tester);
      await openBranch(tester, branches[2]);
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(listing, findsNothing);
      expect(find.text('Course Directory'), findsOneWidget);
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
              BranchesScreen(onBranchSelected: (_) {}, onBack: () {}),
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'listing');
          expect(
            tester.getSize(find.byTooltip('Back to courses')).shortestSide,
            greaterThanOrEqualTo(48),
          );

          for (final Branch b in branches) {
            await tester.pumpWidget(
              screen(
                BranchDetailScreen(
                  branch: b,
                  onBack: () {},
                  onBookDemo: () {},
                  onCourseSelected: (_) {},
                ),
                scale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: b.name);
          }
        });
      }
    }
  });
}
