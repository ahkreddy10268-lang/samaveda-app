import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/events/data/event_stitch.dart';
import 'package:hemanthreddy/features/events/presentation/event_concept_screen.dart';
import 'package:hemanthreddy/features/events/presentation/events_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Stitch G30 Music, Learning & Events and G31 event details.
void main() {
  final List<String> courses = <String>[];
  final List<Uri> dialled = <Uri>[];
  int branches = 0;

  setUp(() {
    courses.clear();
    dialled.clear();
    branches = 0;
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      dialled.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = original);
  });

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    setViewport(t, logical: size ?? const Size(390, 4000));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: EventsScreen(
            onCourseSelected: courses.add,
            onViewBranches: () => branches++,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> openEvent(WidgetTester t, String title) async {
    final Finder card = find.byWidgetPredicate(
      (Widget w) => w is EventConceptCard && w.event.title == title,
    );
    await t.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(card);
    await t.pumpAndSettle();
  }

  test('concepts only: no dates, only the three courses, no Annamayya', () {
    for (final EventStitch e in EventStitchContent.all) {
      expect(EventStitchContent.categories, contains(e.category));
      expect('${e.title}${e.about}', isNot(contains('Annamayya')));
      for (final String id in e.courseIds) {
        expect(<String>['vocal', 'violin', 'keyboard'], contains(id));
      }
    }
  });

  testWidgets('four event concepts, each "to be announced"; chips filter', (
    t,
  ) async {
    await pump(t);
    expect(find.text(EventsScreen.title), findsOneWidget);
    expect(find.byType(EventConceptCard), findsNWidgets(4));
    expect(find.text('Event information to be announced'), findsNWidgets(4));
    await t.ensureVisible(find.bySemanticsLabel('Show Learning Experiences'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Show Learning Experiences'));
    await t.pumpAndSettle();
    expect(find.byType(EventConceptCard), findsNWidgets(2));
    await t.ensureVisible(find.bySemanticsLabel('Show All'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Show All'));
    await t.pumpAndSettle();
    expect(find.byType(EventConceptCard), findsNWidgets(4));

    await t.tap(find.text('Call Academy'));
    await t.pump();
    expect(dialled.single.toString(), 'tel:9866513521');
    await t.tap(find.text('Explore Our Branches'));
    expect(branches, 1);
  });

  testWidgets('a card grows into its page: date TBA, related courses, '
      'enquiry call, back to events', (t) async {
    await pump(t);
    await openEvent(t, 'Student Music Showcase');
    expect(find.byType(EventConceptScreen), findsOneWidget);
    expect(find.text('Event date and venue to be announced.'), findsOneWidget);
    expect(find.text('Learning through performance'), findsOneWidget);

    await t.ensureVisible(find.text('Keyboard').last);
    await t.tap(find.text('Keyboard').last);
    expect(courses, <String>['keyboard']);

    await t.ensureVisible(find.text('Enquire About This Experience'));
    await t.tap(find.text('Enquire About This Experience'));
    await t.pump();
    expect(dialled.single.toString(), 'tel:9866513521');

    await t.tap(find.text('Explore Other Events'));
    await t.pumpAndSettle();
    expect(find.byType(EventConceptScreen), findsNothing);
  });

  testWidgets('Explore Branches from an event closes it and opens branches', (
    t,
  ) async {
    await pump(t);
    await openEvent(t, 'Introduction to Vocal Music');
    await t.ensureVisible(find.text('Explore Branches'));
    await t.tap(find.text('Explore Branches'));
    await t.pumpAndSettle();
    expect(branches, 1);
    expect(find.byType(EventConceptScreen), findsNothing);
  });

  testWidgets('events and event page meet tap-target, label and contrast '
      'guidelines', (t) async {
    final SemanticsHandle h = t.ensureSemantics();
    await pump(t, size: const Size(390, 844));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    await openEvent(t, 'Student Music Showcase');
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    h.dispose();
  });

  for (final Size size in <Size>[const Size(320, 640), const Size(402, 874)]) {
    testWidgets('no overflow at 2x text on ${size.width.toInt()} dp', (
      t,
    ) async {
      await pump(t, scale: 2, size: size);
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -9000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, 9000));
      await t.pumpAndSettle();
      await openEvent(t, 'A Journey Through Indian Classical Music');
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
