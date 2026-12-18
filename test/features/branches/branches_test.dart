import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/branches/data/branch_stitch.dart';
import 'package:hemanthreddy/features/branches/domain/branch.dart';
import 'package:hemanthreddy/features/branches/presentation/branch_detail_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branches_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

/// Stitch G24 Our Branches and G25 Branch Details.
const List<BranchStitch> stitch = BranchStitchContent.all;

Finder get branchCards => find.byType(BranchCard);
Finder get listing => find.byType(BranchesScreen);
Finder get detail => find.byType(BranchDetailScreen);
Finder get entry => find.text('Explore Our Branches');

Future<void> back(WidgetTester tester) async {
  expect(await tester.binding.handlePopRoute(), isTrue);
  await tester.pumpAndSettle();
}

/// Real app → Courses → Our Branches. Tall viewport so every card exists.
Future<void> openBranches(WidgetTester tester) async {
  setViewport(tester, logical: const Size(412, 4000));
  await launchApp(tester, returningUser: true);
  await tester.tap(find.text('Courses'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> openBranch(WidgetTester tester, Branch b) async {
  final Finder card = find.descendant(
    of: listing,
    matching: find.bySemanticsLabel(RegExp('^${RegExp.escape(b.title)}')),
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Widget detailFor(Branch b) => BranchDetailScreen(
  branch: b,
  onBack: () {},
  onBookDemo: () {},
  onCourseSelected: (_) {},
  onBranchSelected: (_) {},
  onAllBranches: () {},
);

Widget screen(Widget child, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: Scaffold(body: child),
);

void main() {
  test('Stitch data covers exactly the five catalog branches', () {
    expect(stitch.map((BranchStitch s) => s.name), <String>[
      'Nallagandla',
      'Kondapur',
      'Madinaguda',
      'Miyapur (Mayuri Nagar)',
      'Gachibowli',
    ]);
    expect(
      stitch.map((BranchStitch s) => s.id).toSet(),
      BranchCatalog.branches.map((Branch b) => b.id).toSet(),
    );
    for (final BranchStitch s in stitch) {
      expect(s.schedule, isNotEmpty, reason: s.id);
      expect(Uri.parse(s.mapsUrl).host, 'www.google.com', reason: s.id);
    }
    expect(
      branchTimingLine(('5:00 PM', 'Class timing')),
      '5:00 PM — Class timing',
    );
    expect(branchTimingLine(('12:00 PM', 'Violin')), 'Violin — 12:00 PM');
  });

  group('Listing', () {
    testWidgets('five cards in Stitch order with address and timings', (
      tester,
    ) async {
      await openBranches(tester);
      expect(find.text('Our Branches'), findsOneWidget);
      expect(branchCards, findsNWidgets(5));
      for (final BranchStitch s in stitch) {
        expect(find.text(s.address), findsOneWidget, reason: s.id);
      }
      expect(find.text('Vocal & Keyboard — 11:00 AM'), findsOneWidget);
      expect(find.text('Need Help Choosing a Location?'), findsOneWidget);
      expect(find.byType(AppBottomNav), findsOneWidget);
    });

    testWidgets('search matches names and addresses; Reset Search restores', (
      tester,
    ) async {
      await openBranches(tester);
      await tester.enterText(find.byType(TextField), 'joy school');
      await tester.pumpAndSettle();
      expect(branchCards, findsOneWidget);
      expect(find.text('Madinaguda'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Secunderabad');
      await tester.pumpAndSettle();
      expect(branchCards, findsNothing);
      expect(find.text('No matching locations found.'), findsOneWidget);
      await tester.tap(find.text('Reset Search'));
      await tester.pumpAndSettle();
      expect(branchCards, findsNWidgets(5));
    });

    testWidgets('help card and phone chips call the academy', (tester) async {
      final List<Uri> opened = <Uri>[];
      final Future<bool> Function(Uri) original = ExternalLinks.opener;
      ExternalLinks.opener = (Uri u) async {
        opened.add(u);
        return true;
      };
      addTearDown(() => ExternalLinks.opener = original);
      await openBranches(tester);
      await tester.tap(find.bySemanticsLabel('Call 9866513521').first);
      await tester.pump();
      await tester.ensureVisible(find.text('Need Help Choosing a Location?'));
      await tester.tap(find.text('Need Help Choosing a Location?'));
      await tester.pump();
      expect(opened.map((Uri u) => u.toString()), <String>[
        'tel:9866513521',
        'tel:9866513521',
      ]);
    });
  });

  group('Detail', () {
    for (final BranchStitch s in stitch) {
      testWidgets('${s.name}: card opens the full-screen detail; booking has '
          'the branch pre-selected; Back returns to the listing', (
        tester,
      ) async {
        final Branch b = BranchCatalog.byId(s.id)!;
        await openBranches(tester);
        await openBranch(tester, b);
        expect(tester.widget<BranchDetailScreen>(detail).branch.id, s.id);
        expect(find.text('Weekly Class Schedule'), findsOneWidget);
        expect(find.text('Illustrative studio preview'), findsOneWidget);
        // Stitch G25 has no bottom navigation.
        expect(find.byType(AppBottomNav), findsNothing);

        await tester.scrollUntilVisible(
          find.text(BranchDetailScreen.bookDemoLabel),
          300,
          scrollable: find
              .descendant(of: detail, matching: find.byType(Scrollable))
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(BranchDetailScreen.bookDemoLabel));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<DemoRequestScreen>(find.byType(DemoRequestScreen))
              .branchId,
          s.id,
        );
        await back(tester);
        expect(detail, findsOneWidget);
        await back(tester);
        expect(detail, findsNothing);
        expect(listing, findsOneWidget);
      });
    }

    testWidgets('Explore Other Branches swaps the branch; All Branches goes '
        'back to the listing', (tester) async {
      await openBranches(tester);
      await openBranch(tester, BranchCatalog.byId('nallagandla')!);
      final Finder other = find.bySemanticsLabel(RegExp('^Kondapur'));
      await tester.scrollUntilVisible(
        other,
        300,
        scrollable: find
            .descendant(of: detail, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(other);
      await tester.pumpAndSettle();
      expect(tester.widget<BranchDetailScreen>(detail).branch.id, 'kondapur');

      await tester.scrollUntilVisible(
        find.text('All Branches'),
        300,
        scrollable: find
            .descendant(of: detail, matching: find.byType(Scrollable))
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Branches'));
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(listing, findsOneWidget);
    });

    testWidgets('listing Back returns to the Course Directory, then Home', (
      tester,
    ) async {
      await openBranches(tester);
      await back(tester);
      expect(listing, findsNothing);
      expect(find.text('Explore Our Courses'), findsOneWidget);
      await back(tester);
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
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
            tester.getSize(find.byTooltip('Back').first).shortestSide,
            greaterThanOrEqualTo(48),
          );
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -6000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'listing end');
          for (final BranchStitch s in stitch) {
            await tester.pumpWidget(
              screen(detailFor(BranchCatalog.byId(s.id)!), scale: scale),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: s.id);
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -4000),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '${s.id} end');
          }
        });
      }
    }
  });
}
