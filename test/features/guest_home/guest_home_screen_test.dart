import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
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

  group('content (Stitch G14)', () {
    testWidgets('hero, tagline and the free-demo call to action', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
      expect(
        find.text('Rooted in tradition. Growing through practice.'),
        findsOneWidget,
      );
      expect(find.text('Take Your First Step with SaMaVeDa'), findsOneWidget);
      expect(find.text('Request a Free Demo →'), findsOneWidget);
    });

    testWidgets('Explore Your Musical Interests: exactly Vocal, Violin, '
        'Keyboard', (tester) async {
      await pump(tester);
      for (final String c in <String>['Vocal', 'Violin', 'Keyboard']) {
        expect(find.text(c), findsOneWidget, reason: c);
      }
      for (final String bad in <String>['Veena', 'Annamayya', 'Guitar']) {
        expect(find.textContaining(bad), findsNothing, reason: bad);
      }
    });

    testWidgets('every Stitch section is present', (tester) async {
      await pump(tester);
      for (final String t in <String>[
        'Not Sure Where to Begin?',
        'Make a Little Time for Riyaaz',
        'Learn from Gurus',
        'Moments in Music',
        'Find a SaMaVeDa Location',
        'Music, Learning & Events',
        'A Community Connected Through Music',
        'Planning Your First Visit?',
        'Frequently Asked Questions',
        'Contact the Academy',
        'View My Journey',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });
  });

  group('actions', () {
    testWidgets('demo CTA books, Explore Courses and Explore All Courses '
        'open courses, a course card opens its course', (tester) async {
      final Taps taps = await pump(tester);
      await tester.tap(find.text('Request a Free Demo →'));
      await tester.tap(find.text('Explore Courses'));
      await tester.tap(find.text('Explore All Courses →'));
      await tester.tap(find.text('Violin'));
      expect(taps.bookDemo, 1);
      expect(taps.viewAll, greaterThanOrEqualTo(2));
      expect(taps.courses, <String>['violin']);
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
        'Explore Your Musical Interests',
        'Planning Your First Visit?',
        'Take Your First Step with SaMaVeDa',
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
