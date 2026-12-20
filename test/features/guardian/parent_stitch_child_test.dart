import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_stitch_child.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_shell.dart';
import 'package:hemanthreddy/features/guardian/presentation/parent_tabs.dart'
    show ParentChildProfile;
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

const List<Widget> _screens = <Widget>[
  ParentChildProfile(),
  ParentScheduleScreen(),
  ParentClassDetails(),
  ParentClassHistory(),
  ParentScheduleUpdates(),
  ParentAttendance(),
  ParentLearningProgress(),
  ParentRiyaz(),
];

void main() {
  int? picked;

  Future<void> host(
    WidgetTester tester,
    Widget page, {
    ParentData data = ParentData.preview,
    int child = 0,
    Size size = const Size(412, 2400),
    double text = 1,
  }) async {
    setViewport(tester, logical: size);
    final ParentScope scope = ParentScope(
      data: data,
      childIndex: child,
      onSignOut: () {},
      selectTab: (_) {},
      selectChild: (int i) => picked = i,
      child: page,
    );
    ParentScope.active = scope;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: app(scope),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() => ParentScope.active = null);

  testWidgets('preview child: schedule, class details with branch address', (
    tester,
  ) async {
    await host(tester, const ParentScheduleScreen());
    expect(find.text('Parent Space'), findsOneWidget);
    expect(find.textContaining('Viewing Testchild Five'), findsOneWidget);
    expect(
      find.text('ILLUSTRATIVE PREVIEW — NOT LIVE ACADEMY DATA'),
      findsOneWidget,
    );
    expect(find.text('Weekly Agenda (Preview)'), findsOneWidget);
    await tester.tap(find.text('Class Details'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed Session'), findsOneWidget);
    expect(find.textContaining('Lumbini Avenue'), findsOneWidget);
    expect(find.text('Awaiting Access'), findsOneWidget);
  });

  testWidgets('schedule updates: three previews; history: sample rows', (
    tester,
  ) async {
    await host(tester, const ParentScheduleUpdates());
    expect(find.text('Time change'), findsOneWidget);
    expect(find.text('Awaiting replacement'), findsOneWidget);
    expect(find.text('Replacement confirmed'), findsOneWidget);
    expect(find.text('Need Schedule Assistance?'), findsOneWidget);
    await host(tester, const ParentClassHistory());
    expect(find.text('Absent (Sample)'), findsOneWidget);
  });

  testWidgets('second preview child and real accounts get empty states', (
    tester,
  ) async {
    await host(tester, const ParentScheduleScreen(), child: 1);
    expect(
      find.text("Your class schedule isn't confirmed yet."),
      findsOneWidget,
    );
    expect(find.text('Next Confirmed Class'), findsNothing);
    final ParentData real = ParentData.forAccount(
      guardianId: 'g1',
      students: const <Never>[],
      links: const <Never>[],
    );
    expect(real.children, isEmpty);
    for (final Widget w in <Widget>[
      const ParentClassHistory(),
      const ParentScheduleUpdates(),
      const ParentAttendance(),
      const ParentLearningProgress(),
    ]) {
      await host(tester, w, child: 1);
      expect(find.textContaining('(Sample)'), findsNothing, reason: '$w');
    }
    await host(tester, const ParentClassHistory(), child: 1);
    expect(find.text('No class history yet'), findsOneWidget);
    await host(tester, const ParentScheduleUpdates(), child: 1);
    expect(find.text('No schedule changes'), findsOneWidget);
  });

  testWidgets('progress periods change the lesson count', (tester) async {
    await host(tester, const ParentLearningProgress());
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('24 of 36 lessons (All Time)'), findsOneWidget);
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();
    expect(find.text('8 of 9 lessons (Monthly)'), findsOneWidget);
  });

  testWidgets('riyaz timer runs on the device only, then resets', (
    tester,
  ) async {
    await host(tester, const ParentRiyaz());
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Not saved or sent to the teacher.'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Pause'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('00:00'), findsNothing);
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('switch child picks the other child', (tester) async {
    picked = null;
    await host(tester, const ParentAttendance());
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testchild Six'));
    await tester.pumpAndSettle();
    expect(picked, 1);
  });

  testWidgets('every screen fits 2x text at 360dp', (tester) async {
    for (final int child in <int>[0, 1]) {
      for (final Widget w in _screens) {
        await host(
          tester,
          w,
          child: child,
          size: const Size(360, 6000),
          text: 2,
        );
        expect(tester.takeException(), isNull, reason: '$w child $child');
      }
    }
  });
}
