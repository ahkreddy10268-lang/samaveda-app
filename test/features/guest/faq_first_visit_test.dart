import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/guest/data/faq_stitch.dart';
import 'package:hemanthreddy/features/guest/screens/faq_screen.dart';
import 'package:hemanthreddy/features/guest/screens/first_visit_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Stitch G33 FAQ and G34 Prepare for Your First Visit.
void main() {
  final List<String> tapped = <String>[];
  final List<Uri> opened = <Uri>[];

  setUp(() {
    tapped.clear();
    opened.clear();
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = original);
  });

  Widget faq() => FaqScreen(
    onBack: () => tapped.add('back'),
    onBookDemo: () => tapped.add('demo'),
    onContact: () => tapped.add('contact'),
    onBranches: () => tapped.add('branches'),
    onWatchPractise: () => tapped.add('watch'),
  );

  Widget visit() => FirstVisitScreen(
    onBack: () => tapped.add('back'),
    onCourses: () => tapped.add('courses'),
    onBranches: () => tapped.add('branches'),
    onBookDemo: () => tapped.add('demo'),
  );

  Future<void> pump(
    WidgetTester t,
    Widget w, {
    double scale = 1,
    Size size = const Size(390, 6000),
  }) async {
    setViewport(t, logical: size);
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: w),
      ),
    );
    await t.pumpAndSettle();
  }

  test('FAQ keeps to the approved courses and real channels', () {
    for (final FaqStitch f in FaqStitchContent.all) {
      expect(
        '${f.question}${f.answer}',
        isNot(contains(RegExp('Annamayya|Veena|Flute'))),
      );
      expect(FaqStitchContent.categories, contains(f.category));
    }
  });

  testWidgets('first answer open; one open at a time; answer actions work', (
    t,
  ) async {
    await pump(t, faq());
    final FaqStitch first = FaqStitchContent.all.first;
    expect(find.text(first.answer), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Can a parent accompany a child?'));
    await t.pumpAndSettle();
    expect(find.text(first.answer), findsNothing);
    expect(find.textContaining('first visit.'), findsOneWidget);

    await t.tap(find.bySemanticsLabel('How can I request a free demo?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start a Demo Request'));
    await t.tap(
      find.bySemanticsLabel('Is there practice material I can use at home?'),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Open Watch & Practise'));
    expect(tapped, <String>['demo', 'watch']);
  });

  testWidgets('chips and search narrow; the empty state resets', (t) async {
    await pump(t, faq());
    await t.ensureVisible(find.bySemanticsLabel('Show General questions'));
    await t.tap(find.bySemanticsLabel('Show General questions'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'\?$')), findsNWidgets(4));

    await t.enterText(find.byType(TextField), 'youtube');
    await t.pumpAndSettle();
    expect(
      find.bySemanticsLabel(
        "Where can I watch the academy's performances and lessons?",
      ),
      findsOneWidget,
    );
    await t.enterText(find.byType(TextField), 'tabla');
    await t.pumpAndSettle();
    expect(find.text('No matching questions found.'), findsOneWidget);
    await t.tap(find.text('Reset Search'));
    await t.pumpAndSettle();
    expect(find.text('No matching questions found.'), findsNothing);
  });

  testWidgets('Still Have Questions calls and links on', (t) async {
    await pump(t, faq());
    await t.tap(find.text('Call 9866513521'));
    await t.pump();
    expect(opened.single.scheme, 'tel');
    await t.tap(find.text('Contact the Academy & Branches'));
    await t.tap(find.text('Start Demo Request'));
    await t.tap(find.text('Explore Branches'));
    expect(tapped, <String>['contact', 'demo', 'branches']);
  });

  testWidgets('First Visit: links, call, and a checklist that counts', (
    t,
  ) async {
    await pump(t, visit());
    expect(find.text(FirstVisitScreen.title), findsOneWidget);
    expect(find.text('Miyapur (Mayuri Nagar)'), findsOneWidget);
    await t.tap(find.text('Explore Courses'));
    await t.tap(find.text('View Branch Timings'));
    await t.tap(find.text('Call Academy'));
    await t.pump();
    expect(opened.single.scheme, 'tel');

    expect(find.text('0/7'), findsOneWidget);
    await t.tap(find.text(FirstVisitScreen.checklist[0]));
    await t.tap(find.text(FirstVisitScreen.checklist[3]));
    await t.pumpAndSettle();
    expect(find.text('2/7'), findsOneWidget);
    await t.tap(find.text(FirstVisitScreen.checklist[0]));
    await t.pumpAndSettle();
    expect(find.text('1/7'), findsOneWidget);

    await t.tap(find.text('Request a Free Demo'));
    expect(tapped, <String>['courses', 'branches', 'demo']);
  });

  for (final double scale in <double>[1, 2]) {
    testWidgets(
      'both pages: guidelines and no overflow at ${scale}x on 320 dp',
      (t) async {
        final SemanticsHandle h = t.ensureSemantics();
        for (final Widget w in <Widget>[faq(), visit()]) {
          await pump(t, w, scale: scale, size: const Size(320, 640));
          expect(t.takeException(), isNull);
          if (scale == 1) {
            await expectLater(t, meetsGuideline(androidTapTargetGuideline));
            await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
            await expectLater(t, meetsGuideline(textContrastGuideline));
          }
          await t.drag(find.byType(Scrollable).first, const Offset(0, -12000));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        h.dispose();
      },
    );
  }
}
