import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/content/pending.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/core/widgets/brand_backdrop.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/branches/domain/branch.dart';
import 'package:hemanthreddy/features/branches/presentation/branch_detail_screen.dart';
import 'package:hemanthreddy/features/branches/presentation/branches_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

const List<Branch> branches = BranchCatalog.branches;
final Branch gachibowli = branches.first;

Finder get branchCards => find.byType(BranchCard);
Finder get listing => find.byType(BranchesScreen);
Finder get detail => find.byType(BranchDetailScreen);
Finder get entry => find.bySemanticsLabel('Our five branches');
Finder get draftLabel => find.text('DRAFT · NOT VERIFIED');

Future<void> back(WidgetTester tester) async {
  expect(await tester.binding.handlePopRoute(), isTrue);
  await tester.pumpAndSettle();
}

/// Real app (client presentation policy) → Courses → Our Branches. Tall
/// viewport so every lazily built card exists; phone sizes are covered by
/// the Layout group.
Future<void> openBranches(WidgetTester tester) async {
  setViewport(tester, logical: const Size(412, 3000));
  await launchApp(tester, returningUser: true);
  await tester.tap(find.text('Courses'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(entry);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> openBranch(WidgetTester tester, Branch b) async {
  final Finder card = find.descendant(
    of: listing,
    // The card's label starts with the title, then the address.
    matching: find.bySemanticsLabel(RegExp('^${RegExp.escape(b.title)}')),
  );
  await tester.ensureVisible(card);
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Widget detailFor(Branch b) => BranchDetailScreen(
  branch: b,
  onBack: () {},
  onBookDemo: () {},
  onCourseSelected: (_) {},
  onBranchSelected: (_) {},
);

Widget screen(
  Widget child, {
  ContentPolicy policy = ContentPolicy.presentation,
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

/// Every unverified string a branch carries.
/// Unverified details that must never reach a client build. Addresses are
/// different: their exact design text is shown, labelled as awaiting
/// academy confirmation (D52, owner instruction 2026-11-27).
List<String> unverified(Branch b) => <String>[
  for (final Pending<String>? p in <Pending<String>?>[
    b.phone,
    b.weekdayHours,
    b.sundayNote,
  ])
    if (p != null && !p.verified) p.value,
];

void main() {
  test('exactly the five confirmed branches, in the owner\'s order, with '
      'nothing verified or photographed yet', () {
    expect(branches.map((Branch b) => b.name), <String>[
      'Gachibowli',
      'Kondapur',
      'Nallagandla',
      'Miyapur',
      'Madinaguda',
    ]);
    for (final Branch b in branches) {
      expect(BranchCatalog.byId(b.id), same(b));
      expect(b.photo, isNull, reason: 'no AI stand-in photos');
      expect(b.shortAddress?.verified, isFalse, reason: 'Figma conflict');
      for (final String id in b.coursesOffered?.value ?? <String>[]) {
        expect(<String>['vocal', 'violin', 'keyboard'], contains(id));
      }
    }
  });

  group('Client presentation', () {
    testWidgets('listing: five brand-visual cards, no draft, no addresses', (
      tester,
    ) async {
      await openBranches(tester);
      expect(find.text('Our Branches'), findsOneWidget);
      expect(
        tester
            .widgetList<BranchCard>(branchCards)
            .map((BranchCard c) => c.branch.name),
        // Figma listing order (the catalogue keeps the owner's order).
        BranchCatalog.listingOrder.map((Branch b) => b.name),
      );
      expect(find.byType(BrandBackdrop), findsNWidgets(5));
      expect(draftLabel, findsNothing);
      for (final Branch b in branches) {
        for (final String s in unverified(b)) {
          expect(find.text(s), findsNothing, reason: s);
        }
        // Exact design address, never presented as confirmed.
        expect(find.text(b.shortAddress!.value), findsOneWidget);
      }
      expect(find.text('Address to be confirmed'), findsNWidgets(5));
      expect(find.textContaining('Courses Available'), findsNothing);
      expect(find.byType(AppBottomNav), findsOneWidget);
    });

    for (final Branch b in branches) {
      testWidgets('${b.name}: complete detail with no unverified details', (
        tester,
      ) async {
        await openBranches(tester);
        await openBranch(tester, b);
        expect(tester.widget<BranchDetailScreen>(detail).branch.id, b.id);
        expect(
          find.descendant(of: detail, matching: find.text(b.title)),
          findsOneWidget,
        );
        expect(draftLabel, findsNothing);
        for (final String s in unverified(b)) {
          expect(find.text(s), findsNothing, reason: s);
        }
        final String address = (b.fullAddress ?? b.shortAddress)!.value;
        expect(
          find.descendant(of: detail, matching: find.text(address)),
          findsOneWidget,
        );
        expect(
          find.text('Address awaiting academy confirmation'),
          findsOneWidget,
        );
        // Figma "Open in Google Maps" opens the confirmed area only.
        expect(find.text('Open in Google Maps'), findsOneWidget);
        expect(find.textContaining('Maps opens the ${b.name}'), findsOneWidget);
        expect(find.textContaining('Phone'), findsNothing);
        // The locality is confirmed, so Maps can open the area; directions
        // wait for a verified street address.
        expect(find.text('Location & Details'), findsOneWidget);
        expect(find.text('Academy Hours'), findsOneWidget);
        expect(
          find.text('Hours are being confirmed by the academy.'),
          findsOneWidget,
        );
        expect(find.text('Get directions'), findsNothing);
        // Academy-wide courses, not "courses at this branch".
        expect(find.text('Explore our courses'), findsOneWidget);
        expect(find.textContaining('Courses at'), findsNothing);
        expect(
          find.descendant(of: detail, matching: find.byType(ActionChip)),
          findsNWidgets(3),
        );
        // Figma has no "Other branches" list on this screen.
        expect(find.text('Other branches'), findsNothing);
        expect(find.text(BranchDetailScreen.bookDemoLabel), findsOneWidget);
      });
    }
  });

  group('Navigation', () {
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

    for (final Branch b in branches) {
      testWidgets('${b.name}: booking opens with the branch pre-selected; '
          'hero back returns to the listing', (tester) async {
        await openBranches(tester);
        await openBranch(tester, b);
        await tester.tap(find.text(BranchDetailScreen.bookDemoLabel));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<DemoRequestScreen>(find.byType(DemoRequestScreen))
              .branchId,
          b.id,
        );
        await back(tester);
        expect(detail, findsOneWidget);

        await tester.tap(
          find.descendant(of: detail, matching: find.byTooltip('Back')),
        );
        await tester.pumpAndSettle();
        expect(detail, findsNothing);
        expect(listing, findsOneWidget);
      });
    }

    testWidgets('course card → course → other branch → Back walks the whole '
        'stack to Home', (tester) async {
      await openBranches(tester);
      await openBranch(tester, gachibowli);
      await tester.tap(
        find.descendant(
          of: detail,
          matching: find.widgetWithText(ActionChip, 'Violin'),
        ),
      );
      await tester.pumpAndSettle();
      final Finder course = find.byType(CourseDetailScreen);
      expect(tester.widget<CourseDetailScreen>(course).course.id, 'violin');

      final Finder kondapur = find.descendant(
        of: course,
        matching: find.bySemanticsLabel('Kondapur Branch'),
      );
      await tester.ensureVisible(kondapur);
      await tester.tap(kondapur);
      await tester.pumpAndSettle();
      expect(tester.widget<BranchDetailScreen>(detail).branch.id, 'kondapur');

      await back(tester); // → Violin
      expect(tester.widget<CourseDetailScreen>(course).course.id, 'violin');
      await back(tester); // → Gachibowli
      expect(tester.widget<BranchDetailScreen>(detail).branch.id, 'gachibowli');
      await back(tester); // → listing
      expect(listing, findsOneWidget);
      await back(tester); // → Course Directory
      expect(find.text('Course Directory'), findsOneWidget);
      await back(tester); // → Home
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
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

    testWidgets('entry is hidden when a search has no results', (tester) async {
      setViewport(tester, logical: const Size(412, 3000));
      await launchApp(tester, returningUser: true);
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(entry, findsNothing);
    });
  });

  group('Verification flags', () {
    testWidgets('review builds frame unverified details as Draft', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 2400));
      await tester.pumpWidget(
        screen(detailFor(gachibowli), policy: ContentPolicy.review),
      );
      expect(find.text(gachibowli.fullAddress!.value), findsOneWidget);
      expect(gachibowli.phone, isNull); // made-up number removed (D96)
      expect(draftLabel, findsNothing); // D76: no badge
      // Only the Figma Maps pill names Google Maps; no Figma address claims.
      expect(find.textContaining('Google Maps'), findsOneWidget);
      expect(find.textContaining('Veena'), findsNothing);
    });

    testWidgets('verified details render as normal content in every build', (
      tester,
    ) async {
      const Branch verified = Branch(
        id: 'gachibowli',
        name: 'Gachibowli',
        fullAddress: Pending('Verified address line', verified: true),
        weekdayHours: Pending('Verified hours line', verified: true),
        phone: Pending('Unverified phone'),
        coursesOffered: Pending(<String>['vocal'], verified: true),
      );
      setViewport(tester, logical: const Size(402, 2400));
      await tester.pumpWidget(
        screen(detailFor(verified), policy: ContentPolicy.release),
      );
      expect(find.text('Location & Details'), findsOneWidget);
      expect(find.text('Verified address line'), findsOneWidget);
      expect(find.text('Verified hours line'), findsOneWidget);
      expect(find.text('Unverified phone'), findsNothing);
      expect(draftLabel, findsNothing);
      expect(find.text('Courses Offered Here'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Vocal'), findsOneWidget);
      expect(find.byType(ActionChip), findsOneWidget);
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
          for (final ContentPolicy policy in <ContentPolicy>[
            ContentPolicy.presentation,
            ContentPolicy.review,
          ]) {
            await tester.pumpWidget(
              screen(
                BranchesScreen(onBranchSelected: (_) {}, onBack: () {}),
                policy: policy,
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
                screen(detailFor(b), policy: policy, scale: scale),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: b.name);
              await tester.drag(
                find.byType(CustomScrollView),
                const Offset(0, -3000),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '${b.name} end');
            }
          }
        });
      }
    }
  });
}
