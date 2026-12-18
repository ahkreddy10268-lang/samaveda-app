import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/faculty/data/guru_stitch.dart';
import 'package:hemanthreddy/features/faculty/presentation/faculty_screen.dart';
import 'package:hemanthreddy/features/faculty/presentation/guru_profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Stitch G26 Meet Our Gurus and G27 Guru Profile (editorial).
void main() {
  int demos = 0;
  int courses = 0;
  final List<String> opened = <String>[];

  Future<void> pump(WidgetTester t, {double scale = 1, Size? size}) async {
    demos = 0;
    courses = 0;
    opened.clear();
    setViewport(t, logical: size ?? const Size(390, 3000));
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: FacultyScreen(
            onBack: () {},
            onBookDemo: () => demos++,
            onExploreCourses: () => courses++,
            onCourseSelected: opened.add,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder card(String name) =>
      find.bySemanticsLabel(RegExp('^${RegExp.escape(name)},'));

  test('six Stitch profiles; monogram initials skip the honorific', () {
    expect(GuruStitchContent.all, hasLength(6));
    expect(GuruStitchContent.initials(GuruStitchContent.all.first), 'AL');
    for (final GuruStitch g in GuruStitchContent.all) {
      expect(<String>['Vocal', 'Violin', 'Keyboard'], contains(g.focus));
      expect(<String>['vocal', 'violin', 'keyboard'], contains(g.courseId));
      expect(g.name, isNot(contains('Annamayya')));
    }
  });

  testWidgets('directory lists every guru; chips and search narrow it', (
    t,
  ) async {
    await pump(t);
    expect(find.text('Meet Our Gurus'), findsOneWidget);
    expect(find.byType(GuruCard), findsNWidgets(6));
    await t.tap(find.bySemanticsLabel('Show Violin gurus'));
    await t.pumpAndSettle();
    expect(find.byType(GuruCard), findsOneWidget);
    expect(find.text('Sri Karthik Varma'), findsOneWidget);

    await t.tap(find.bySemanticsLabel('Show All gurus'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'harika');
    await t.pumpAndSettle();
    expect(find.byType(GuruCard), findsOneWidget);

    await t.enterText(find.byType(TextField), 'tabla');
    await t.pumpAndSettle();
    expect(find.text('No matching Gurus found.'), findsOneWidget);
    await t.tap(find.text('Reset Search'));
    await t.pumpAndSettle();
    expect(find.byType(GuruCard), findsNWidgets(6));

    await t.tap(find.text('Explore Courses'));
    expect(courses, 1);
  });

  testWidgets('a card grows into the profile; chips switch guru in place; '
      'Back returns', (t) async {
    await pump(t);
    await t.tap(card('Smt. Ananya Lakshmi'));
    await t.pumpAndSettle();
    expect(find.byType(GuruProfileScreen), findsOneWidget);
    expect(find.text('ILLUSTRATIVE PROFILE'), findsOneWidget);
    expect(find.text(GuruStitchContent.all.first.approach), findsOneWidget);

    await t.tap(find.bySemanticsLabel('Show Sri Karthik'));
    await t.pumpAndSettle();
    expect(find.text('Sri Karthik Varma'), findsOneWidget);
    expect(find.text('Instrument Familiarity'), findsOneWidget);

    await t.tap(find.text('Instrumental'));
    expect(opened, <String>['violin']);

    await t.ensureVisible(find.text('Request a Free Demo'));
    await t.tap(find.text('Request a Free Demo'));
    expect(demos, 1);

    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.byType(GuruProfileScreen), findsNothing);
    expect(find.byType(GuruCard), findsNWidgets(6));
  });

  testWidgets('profile Explore Courses closes it and opens courses', (t) async {
    await pump(t);
    await t.tap(card('Sri Sai Charan'));
    await t.pumpAndSettle();
    final Finder explore = find.descendant(
      of: find.byType(GuruProfileScreen),
      matching: find.text('Explore Courses'),
    );
    await t.ensureVisible(explore);
    await t.tap(explore);
    await t.pumpAndSettle();
    expect(courses, 1);
    expect(find.byType(GuruProfileScreen), findsNothing);
  });

  testWidgets('directory and profile meet tap-target, label and contrast '
      'guidelines', (t) async {
    final SemanticsHandle h = t.ensureSemantics();
    await pump(t, size: const Size(390, 844));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    await t.tap(card('Smt. Ananya Lakshmi'));
    await t.pumpAndSettle();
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
      await t.drag(find.byType(Scrollable).first, const Offset(0, -8000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.byType(GuruCard).last);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -4000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
