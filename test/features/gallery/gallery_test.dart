import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/gallery/data/story_stitch.dart';
import 'package:hemanthreddy/features/gallery/presentation/gallery_screen.dart';
import 'package:hemanthreddy/features/gallery/presentation/story_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Stitch G28 Moments in Music and G29 story detail.
void main() {
  final List<String> courses = <String>[];
  int all = 0;
  int branches = 0;
  int demos = 0;

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    courses.clear();
    all = 0;
    branches = 0;
    demos = 0;
    setViewport(t, logical: size ?? const Size(390, 4000));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: GalleryScreen(
            onBack: () {},
            onCourseSelected: courses.add,
            onAllCourses: () => all++,
            onBranches: () => branches++,
            onBookDemo: () => demos++,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> openStory(WidgetTester t, String title) async {
    final Finder card = find.byWidgetPredicate(
      (Widget w) => w is StoryCard && w.story.title == title,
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

  test('only Vocal, Violin, Keyboard and Learning Moments; no Annamayya', () {
    for (final StoryStitch s in <StoryStitch>[
      StoryStitchContent.featured,
      ...StoryStitchContent.stories,
    ]) {
      expect(<String>[
        'Vocal',
        'Violin',
        'Keyboard',
        'Learning Moments',
      ], contains(s.category));
      expect('${s.title}${s.body}', isNot(contains('Annamayya')));
      for (final String id in s.courseIds) {
        expect(<String>['vocal', 'violin', 'keyboard'], contains(id));
      }
    }
  });

  testWidgets('featured story plus seven; chips filter by instrument', (
    t,
  ) async {
    await pump(t);
    expect(find.text('Moments in Music'), findsOneWidget);
    expect(find.text('FEATURED STORY'), findsOneWidget);
    expect(find.byType(StoryCard), findsNWidgets(8));
    await t.tap(find.bySemanticsLabel('Show Violin stories'));
    await t.pumpAndSettle();
    expect(find.byType(StoryCard), findsNWidgets(2)); // featured + violin
    expect(find.text('A Journey with the Violin'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Show All stories'));
    await t.pumpAndSettle();
    expect(find.byType(StoryCard), findsNWidgets(8));

    await t.tap(find.text('Explore Our Branches'));
    await t.ensureVisible(find.text('Request a Free Demo'));
    await t.tap(find.text('Request a Free Demo'));
    expect((branches, demos), (1, 1));
  });

  testWidgets('a story grows into its page; related courses open; Explore '
      'More Stories goes back', (t) async {
    await pump(t);
    await openStory(t, 'The Beauty of Indian Classical Music');
    expect(find.byType(StoryDetailScreen), findsOneWidget);
    expect(find.text(StoryStitchContent.featured.body), findsOneWidget);
    expect(find.text('View Keyboard course details'), findsOneWidget);
    await t.tap(find.text('View Violin course details'));
    expect(courses, <String>['violin']);

    await t.ensureVisible(find.text('Explore More Stories'));
    await t.tap(find.text('Explore More Stories'));
    await t.pumpAndSettle();
    expect(find.byType(StoryDetailScreen), findsNothing);
  });

  testWidgets('a story without a course offers the course directory', (
    t,
  ) async {
    await pump(t);
    await openStory(t, 'Practice and Progress');
    await t.tap(find.text('Browse all academy offerings'));
    await t.pumpAndSettle();
    expect(all, 1);
    expect(find.byType(StoryDetailScreen), findsNothing);
  });

  testWidgets('gallery and story meet tap-target, label and contrast '
      'guidelines', (t) async {
    final SemanticsHandle h = t.ensureSemantics();
    await pump(t, size: const Size(390, 844));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    await openStory(t, 'The Beauty of Indian Classical Music');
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
      await openStory(t, 'Instruments of Indian Classical Music');
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
