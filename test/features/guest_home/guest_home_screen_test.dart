import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/branches/domain/branch.dart';
import 'package:hemanthreddy/features/guest_home/data/guest_home_content_source.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';

import '../../helpers/test_app.dart';

/// Guest Home = Figma "SaMaVeDa — Guest Home" (`12710:1639`, D77) with the
/// confirmed catalogues; unconfirmed claims only in review builds.
void main() {
  // Tall enough that every lazily built section is on screen.
  const Size page = Size(402, 9000);
  const Size phone = Size(402, 874);
  const Size smallAndroid = Size(360, 800);

  Future<Taps> pump(
    WidgetTester tester, {
    ContentPolicy policy = ContentPolicy.presentation,
    Size size = page,
    TextScaler? textScaler,
  }) async {
    final Taps taps = Taps();
    setViewport(tester, logical: size);
    await pumpAndDecode(
      tester,
      guestHomeApp(
        content: GuestHomeContentSource.approved,
        policy: policy,
        taps: taps,
        textScaler: textScaler,
      ),
    );
    return taps;
  }

  group('content', () {
    testWidgets('official name, hero title and the demo CTA (hero and '
        'closing card)', (tester) async {
      await pump(tester);
      expect(officialNameLabel, findsOneWidget);
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
      expect(find.text('Book a Free Demo Class'), findsNWidgets(2));
      expect(find.text('Begin Your Musical Journey'), findsOneWidget);
    });

    testWidgets('Core Disciplines: exactly Vocal, Violin, Keyboard', (
      tester,
    ) async {
      await pump(tester, policy: ContentPolicy.review);
      for (final String c in <String>['Vocal', 'Violin', 'Keyboard']) {
        expect(find.text('Explore $c'), findsOneWidget);
      }
      for (final String bad in <String>['Veena', 'Harmonium', 'Hindustani']) {
        expect(find.textContaining(bad), findsNothing, reason: bad);
      }
    });

    testWidgets('Our Five Branches: the five Hyderabad branches only', (
      tester,
    ) async {
      await pump(tester, policy: ContentPolicy.review);
      expect(find.text('HYDERABAD BRANCHES'), findsOneWidget);
      for (final Branch b in BranchCatalog.branches) {
        expect(find.text(b.title), findsOneWidget, reason: b.name);
      }
      for (final String bad in <String>[
        'Bengaluru',
        'Jayanagar',
        'Malleshwaram',
        'Indiranagar',
        'Whitefield',
        'HSR',
      ]) {
        expect(find.textContaining(bad), findsNothing, reason: bad);
      }
    });

    const List<String> claims = <String>[
      'GURU-SHISHYA PARAMPARA',
      'CERTIFIED CLASSICAL',
      'SaMaVeDa Music Academy ethos',
      'Authentic Guru-Shishya Lineage',
      'Monthly Classical Baithak Series',
      'Call Admissions Desk',
      'Zero Obligation',
    ];

    testWidgets('client builds show no unconfirmed claims; verified '
        'highlights stand in', (tester) async {
      await pump(tester);
      for (final String c in claims) {
        expect(find.text(c), findsNothing, reason: c);
      }
      expect(find.text('Three courses'), findsOneWidget);
      expect(find.text('3 COURSES'), findsOneWidget);
    });

    testWidgets('review builds show the frame copy', (tester) async {
      await pump(tester, policy: ContentPolicy.review);
      for (final String c in claims) {
        expect(
          find.textContaining(c, findRichText: true),
          findsOneWidget,
          reason: c,
        );
      }
    });
  });

  group('actions', () {
    testWidgets('hero CTA books, Curriculum opens courses, Explore opens '
        'its course', (tester) async {
      final Taps taps = await pump(tester);
      await tester.tap(find.text('Book a Free Demo Class').first);
      await tester.tap(find.text('Curriculum'));
      await tester.tap(find.text('Explore Violin'));
      await tester.pump();
      expect(taps.bookDemo, 1);
      expect(taps.viewAll, 1);
      expect(taps.courses, <String>['violin']);
    });

    testWidgets('Riyaz tool: pitch shows its kattai; beats are selectable', (
      tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await pump(tester);
      expect(find.text('C# (Kattai 1.5)'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'G'));
      await tester.pump();
      expect(find.text('G (Kattai 5)'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Beat 3'));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Beat 3')),
        matchesSemantics(
          label: 'Beat 3',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  group('accessibility', () {
    for (final (String name, Size size) in <(String, Size)>[
      ('402 pt', phone),
      ('360 dp', smallAndroid),
    ]) {
      testWidgets('meets tap-target, label and contrast guidelines at $name', (
        tester,
      ) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        await pump(tester, size: size);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    testWidgets('hero and section titles are headings', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await pump(tester);
      for (final String heading in <String>[
        GuestHomeScreen.heroTitle,
        'Core Disciplines',
        'Why Study at SaMaVeDa',
        'Our Five Branches',
      ]) {
        expect(
          tester.getSemantics(find.text(heading)),
          matchesSemantics(label: heading, isHeader: true),
          reason: heading,
        );
      }
      semantics.dispose();
    });

    testWidgets('tabs announce selection and position', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await pump(tester, size: phone);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Home, tab 1 of 5')),
        matchesSemantics(
          label: 'Home, tab 1 of 5',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    for (final (String name, double width) in <(String, double)>[
      ('402 pt', 402),
      ('360 dp', 360),
    ]) {
      for (final double scale in <double>[1.3, 2.0]) {
        for (final ContentPolicy p in <ContentPolicy>[
          ContentPolicy.presentation,
          ContentPolicy.review,
        ]) {
          testWidgets('no overflow at ${scale}x text, $name, '
              '${p.showPendingCopy ? 'review' : 'client'}', (tester) async {
            await pump(
              tester,
              policy: p,
              size: Size(width, 9000),
              textScaler: TextScaler.linear(scale),
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
