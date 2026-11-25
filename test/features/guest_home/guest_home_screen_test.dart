import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/features/guest_home/data/guest_home_content_source.dart';
import 'package:hemanthreddy/features/guest_home/presentation/widgets/course_card.dart';
import 'package:hemanthreddy/features/guest_home/presentation/widgets/hero_banner.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

void main() {
  const Size phone = Size(402, 874);
  const Size smallAndroid = Size(360, 800);

  group('approved content', () {
    testWidgets('shows the official name and exact CTA wording', (
      tester,
    ) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      expect(find.text('SaMaVeDa Music Academy'), findsOneWidget);
      expect(find.text('Book a Free Demo Class'), findsOneWidget);
    });

    testWidgets('lists only Vocal, Violin and Keyboard, in that order', (
      tester,
    ) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      final List<String> titles = tester
          .widgetList<CourseCard>(find.byType(CourseCard))
          .map((CourseCard c) => c.course.title)
          .toList();
      expect(titles, <String>['Vocal', 'Violin', 'Keyboard']);
      for (final String figmaTitle in <String>[
        'Carnatic Vocal Fundamentals',
        'Saraswati Veena & Violin',
        'Traditional Carnatic Keyboard',
        'Veena',
      ]) {
        expect(find.textContaining(figmaTitle), findsNothing);
      }
    });

    testWidgets('publishes no faculty and no unverified claims', (
      tester,
    ) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      expect(
        find.byKey(const ValueKey<String>('section-faculty')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('section-highlights')),
        findsNothing,
      );
      for (final String claim in <String>[
        'Ravikiran',
        'Gayatri',
        'Vignesh',
        'Siddha Lineage',
        'Sacred Sabhas',
        'Vedic Raga',
      ]) {
        expect(find.textContaining(claim), findsNothing);
      }
    });

    testWidgets('hero has one action: the CTA (star removed)', (tester) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      final Finder heroButtons = find.descendant(
        of: find.byType(HeroBanner),
        matching: find.byWidgetPredicate(
          (Widget w) => w is ButtonStyleButton || w is IconButton,
        ),
      );
      expect(heroButtons, findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
    });
  });

  group('navigation callbacks', () {
    testWidgets('CTA, View all, course cards and tabs report taps', (
      tester,
    ) async {
      setViewport(tester, logical: phone);
      final Taps taps = Taps();
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved, taps: taps),
      );

      await tester.tap(find.text('Book a Free Demo Class'));
      await tester.tap(find.text('VIEW ALL'));
      await tester.tap(find.text('Vocal'));
      await tester.tap(find.text('Events'));
      await tester.pump();

      expect(taps.bookDemo, 1);
      expect(taps.viewAll, 1);
      expect(taps.courses, <String>['vocal']);
      expect(taps.tab, 2);
    });
  });

  group('image slots', () {
    testWidgets('release policy hides unapproved reference imagery', (
      tester,
    ) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(
          content: GuestHomeContentSource.approved,
          policy: ContentPolicy.release,
        ),
      );
      expect(find.byType(Image), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('image-placeholder')),
        findsNWidgets(4), // hero + three course cards
      );
    });

    testWidgets('review policy shows the Figma references', (tester) async {
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      expect(find.byType(Image), findsNWidgets(4));
    });
  });

  group('verified sections render when content exists', () {
    testWidgets('highlights and faculty appear with layout fixture', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(402, 1400));
      await pumpAndDecode(tester, guestHomeApp(content: fullLayoutFixture));
      expect(
        find.byKey(const ValueKey<String>('section-highlights')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('section-faculty')),
        findsOneWidget,
      );
      expect(find.text('Why Choose SaMaVeDa Music Academy'), findsOneWidget);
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
        setViewport(tester, logical: size);
        await pumpAndDecode(
          tester,
          guestHomeApp(content: GuestHomeContentSource.approved),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    testWidgets('every control is a labelled, focusable button', (
      tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      for (final String label in <String>[
        'Book a Free Demo Class',
        'View all courses',
        'Vocal course',
        'Violin course',
        'Keyboard course',
      ]) {
        final SemanticsData data = tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue, reason: label);
        expect(data.hasAction(SemanticsAction.tap), isTrue, reason: label);
        expect(data.hasAction(SemanticsAction.focus), isTrue, reason: label);
      }
      semantics.dispose();
    });

    testWidgets('section titles and hero title are headings', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      for (final String heading in <String>[
        'Where Tradition Meets Excellence',
        'Featured Courses',
      ]) {
        expect(
          tester.getSemantics(find.text(heading)),
          matchesSemantics(label: heading, isHeader: true),
        );
      }
      semantics.dispose();
    });

    testWidgets('tabs announce selection and position', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      setViewport(tester, logical: phone);
      await pumpAndDecode(
        tester,
        guestHomeApp(content: GuestHomeContentSource.approved),
      );
      expect(find.bySemanticsLabel('Home, tab 1 of 5'), findsOneWidget);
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
      expect(
        tester.getSemantics(find.bySemanticsLabel('Courses, tab 2 of 5')),
        matchesSemantics(
          label: 'Courses, tab 2 of 5',
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    for (final (String name, Size size) in <(String, Size)>[
      ('402 pt', phone),
      ('360 dp', smallAndroid),
    ]) {
      for (final double scale in <double>[1.3, 2.0]) {
        testWidgets('no overflow at ${scale}x text, $name', (tester) async {
          setViewport(tester, logical: size);
          await pumpAndDecode(
            tester,
            guestHomeApp(
              content: fullLayoutFixture,
              textScaler: TextScaler.linear(scale),
            ),
          );
          expect(tester.takeException(), isNull);
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
