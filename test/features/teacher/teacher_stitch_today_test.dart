import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_stitch_today.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_shell.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart' show setViewport;
import '../identity/identity_admin_test.dart' show app;

void main() {
  final List<int> tabs = <int>[];

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double scale = 1,
    double width = 412,
  }) async {
    setViewport(tester, logical: Size(width, 2400));
    final Widget host = TeacherScope(
      data: TeacherData.preview,
      onSignOut: () {},
      selectTab: tabs.add,
      child: page,
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 2400),
          textScaler: TextScaler.linear(scale),
        ),
        child: app(host),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    tabs.clear();
    tpPlaceFilter.value = null;
  });

  testWidgets('Today: next class, needs-you tiles, branch filter', (
    tester,
  ) async {
    await show(tester, const TeacherTodayStitch());
    expect(find.text('Pranam, Sample Guru'), findsOneWidget);
    expect(find.textContaining('Violin Foundation A (Sample)'), findsWidgets);
    expect(
      find.text('Annual recital rehearsal moved to Sun 22 Dec (Sample)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Family messages unread'));
    await tester.pump();
    expect(tabs, <int>[TeacherShell.families]);

    await tester.tap(find.text('All places ▾'));
    await tester.pumpAndSettle();
    expect(find.text('All places · 3 classes'), findsOneWidget);
    await tester.tap(find.text('Kondapur · 1'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(tpPlaceFilter.value, TpPlace.kondapur);
    expect(find.text('Kondapur ▾'), findsOneWidget);
    expect(find.text('Next class'), findsNothing);
    expect(find.textContaining('Violin Elementary'), findsOneWidget);
  });

  testWidgets('Calendar: selected class, Day view, shared filter', (
    tester,
  ) async {
    await show(tester, const TeacherCalendarStitch());
    expect(find.text('Calendar & Schedule'), findsOneWidget);
    expect(
      find.text('Tue 6:30 PM · Violin Elementary (Sample)'),
      findsOneWidget,
    );
    expect(find.textContaining('9 classes · 5 Gachibowli'), findsOneWidget);
    expect(find.text('Directions'), findsOneWidget);
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.textContaining('10:00 AM · Violin Beginner'), findsOneWidget);
    tpPlaceFilter.value = TpPlace.online;
    await tester.pumpAndSettle();
    expect(find.textContaining('4:30 PM'), findsNothing);
  });

  testWidgets('Class detail: plan, students, mark done is local only', (
    tester,
  ) async {
    final TpClass k = tpWeek.firstWhere((TpClass c) => c.status == 'Next');
    await show(tester, TeacherClassDetail(session: k));
    expect(find.text('Lesson 7 · Janta Varisai 3–4 (Sample)'), findsOneWidget);
    expect(find.text('Students (6)'), findsOneWidget);
    expect(
      find.text('Practice this week · no practice logged'),
      findsOneWidget,
    );
    await tester.tap(find.text('Give Practice Task'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Assign'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Students are not notified'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.text('Mark class as done'));
    await tester.pump();
    expect(find.textContaining('Nothing was sent'), findsOneWidget);
    expect(find.text('Marked as done (preview)'), findsOneWidget);
  });

  testWidgets('Online class: meeting link disabled, checklist toggles', (
    tester,
  ) async {
    final TpClass k = tpWeek.firstWhere((TpClass c) => c.online);
    await show(tester, TeacherClassDetail(session: k));
    expect(find.text('Meeting link (Sample)'), findsOneWidget);
    final SvPill link = tester.widget(
      find.widgetWithText(SvPill, 'Open Meeting Link'),
    );
    expect(link.onPressed, isNull);
    await tester.tap(find.text('Quiet room'));
    await tester.pump();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile).last).value,
      isTrue,
    );
    expect(
      find.text('Online attendance is marked by you, not automatically.'),
      findsOneWidget,
    );
  });

  testWidgets('Attendance: absent reason, mark all, save', (tester) async {
    final TpClass k = tpWeek.firstWhere((TpClass c) => c.status == 'Next');
    await show(tester, TeacherAttendanceStitch(session: k));
    expect(find.text('5 present · 1 absent · 0 late'), findsOneWidget);
    expect(find.text('No reason given'), findsOneWidget);
    await tester.tap(find.text('Late').first);
    await tester.pump();
    expect(find.text('4 present · 1 absent · 1 late'), findsOneWidget);
    await tester.tap(find.text('Mark all present'));
    await tester.pump();
    expect(find.text('6 present · 0 absent · 0 late'), findsOneWidget);
    await tester.tap(find.text('Save Attendance'));
    await tester.pumpAndSettle();
    expect(find.text('Attendance saved · 6 of 6 present'), findsOneWidget);
    expect(find.textContaining('Families were not messaged'), findsOneWidget);
  });

  testWidgets('every batch A screen fits at 360 dp and 2× text', (
    tester,
  ) async {
    final TpClass next = tpWeek.firstWhere((TpClass c) => c.status == 'Next');
    final TpClass online = tpWeek.firstWhere((TpClass c) => c.online);
    for (final Widget page in <Widget>[
      const TeacherTodayStitch(),
      const TeacherCalendarStitch(),
      TeacherClassDetail(session: next),
      TeacherClassDetail(session: online),
      TeacherAttendanceStitch(session: next),
    ]) {
      await show(tester, page, scale: 2, width: 360);
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
    }
  });
}
