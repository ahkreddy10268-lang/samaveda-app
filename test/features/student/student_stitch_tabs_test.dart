import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

const ActiveSession _student = ActiveSession(
  uid: 'preview-student',
  role: AppRole.student,
  studentId: 'preview-student',
);

Future<void> _open(WidgetTester tester, StudentData data, String tab) async {
  setViewport(tester, logical: const Size(412, 915));
  await tester.pumpWidget(
    app(StudentHome(session: _student, data: data, onSignOut: () {})),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(tab).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Learning (sample): task detail, Mark as Done, resources', (
    tester,
  ) async {
    await _open(tester, StudentData.preview, 'Learning');
    await tester.tap(find.text('Janta Varisai 1–2 (Sample)'));
    await tester.pumpAndSettle();
    expect(find.text('Task Detail'), findsOneWidget);
    await tester.tap(find.text('Mark as Done'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();
    expect(find.text('Sarali Swaras'), findsOneWidget);
    expect(find.text('PDF · from the academy website'), findsWidgets);
  });

  testWidgets('Learning (fresh): honest pending state, no sample tasks', (
    tester,
  ) async {
    await _open(tester, StudentData.fresh, 'Learning');
    expect(find.text('Pending Academy Decision 4 & 5'), findsOneWidget);
    expect(find.text('No Assignments Yet'), findsOneWidget);
    expect(find.textContaining('(Sample)'), findsNothing);
  });

  testWidgets('Growth: fresh shows pending pillars; sample shows notes', (
    tester,
  ) async {
    await _open(tester, StudentData.fresh, 'Growth');
    for (final String p in <String>['Shruti', 'Laya', 'Technique']) {
      expect(find.text(p), findsOneWidget);
    }
    expect(find.text('Pending'), findsWidgets);

    await _open(tester, StudentData.preview, 'Growth');
    expect(find.text('Where you are'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Practice this').first, 300);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice this').first);
    await tester.pumpAndSettle();
    expect(find.text('RIYAAZ SESSION TIMER'), findsOneWidget);
  });

  testWidgets('Me lists schedule, notifications, help and sign out', (
    tester,
  ) async {
    await _open(tester, StudentData.fresh, 'Me');
    expect(find.text('Profile & Access'), findsOneWidget);
    for (final String row in <String>[
      'Class Schedule & Attendance',
      'Notifications',
      'Help & Support',
    ]) {
      expect(find.text(row), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.text('Sign out'), 300);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
