import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_stitch_students.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart' show setViewport;
import '../identity/identity_admin_test.dart' show app;

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double scale = 1,
    double width = 412,
  }) async {
    setViewport(tester, logical: Size(width, 3000));
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 3000),
          textScaler: TextScaler.linear(scale),
        ),
        child: app(
          TeacherScope(
            data: TeacherData.preview,
            onSignOut: () {},
            selectTab: (_) {},
            child: page,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Students: allocation note and sample roster', (tester) async {
    await show(tester, const TeacherStudentsStitch());
    expect(find.text('Awaiting Class Allocation'), findsOneWidget);
    expect(find.text('Riya Sharma (Sample)'), findsOneWidget);
    expect(find.text('Tanvi S (Sample)'), findsOneWidget);
  });

  testWidgets('Workspace: overview, tabs, add observation', (tester) async {
    await show(tester, const TeacherStudentWorkspace(name: 'Riya Sharma'));
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('Janta Varisai 1–2 (Sample)'), findsOneWidget);
    await tester.ensureVisible(find.text('Attendance').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attendance').first);
    await tester.pumpAndSettle();
    expect(find.text('Attendance 92% (Sample)'), findsOneWidget);
    await tester.tap(find.text('Growth'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Observation'));
    await tester.pumpAndSettle();
    expect(find.byType(TeacherAddObservation), findsOneWidget);
  });

  testWidgets('Observation: levels, milestone, saved says nothing shared', (
    tester,
  ) async {
    await show(tester, const TeacherAddObservation(name: 'Riya Sharma'));
    expect(find.text('Shruti (pitch)'), findsOneWidget);
    expect(find.text('Milestone name'), findsNothing);
    await tester.tap(find.text('Mark a milestone'));
    await tester.pumpAndSettle();
    expect(find.text('Milestone name'), findsOneWidget);
    await tester.tap(find.text('Save Observation'));
    await tester.pumpAndSettle();
    expect(find.text('Observation saved'), findsOneWidget);
    expect(find.textContaining('Nothing was shared'), findsOneWidget);
    expect(find.text('Back to Student'), findsOneWidget);
  });

  testWidgets('Practice review: send moves on; filter; all caught up', (
    tester,
  ) async {
    await show(tester, const TeacherPracticeReviewStitch());
    expect(find.text('4 waiting (Sample)'), findsOneWidget);
    await tester.tap(find.text('Good tone'));
    await tester.pump();
    await tester.tap(find.text('Send Feedback'));
    await tester.pump();
    expect(find.textContaining('feedback was not sent'), findsOneWidget);
    expect(find.text('3 waiting (Sample)'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.ensureVisible(find.text('Online'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ask to re-record'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask to re-record'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(
      find.text('All caught up. No practice clips waiting.'),
      findsOneWidget,
    );
  });

  testWidgets('every batch B screen fits at 360 dp and 2× text', (
    tester,
  ) async {
    for (final Widget page in <Widget>[
      const TeacherStudentsStitch(),
      const TeacherStudentWorkspace(name: 'Riya Sharma'),
      const TeacherAddObservation(name: 'Riya Sharma'),
      const TeacherPracticeReviewStitch(),
    ]) {
      await show(tester, page, scale: 2, width: 360);
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
    }
  });
}
