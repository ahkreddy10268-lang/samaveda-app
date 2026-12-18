import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/blueprint/student_stitch_fees.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

const ActiveSession _student = ActiveSession(
  uid: 'preview-student',
  role: AppRole.student,
  studentId: 'preview-student',
);

Future<void> _open(
  WidgetTester tester,
  StudentData data,
  String tab, {
  double height = 915,
}) async {
  setViewport(tester, logical: Size(412, height));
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
    expect(find.textContaining('· Pending'), findsWidgets);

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
    await _open(tester, StudentData.fresh, 'Me', height: 2200);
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

  Future<void> tapRow(WidgetTester tester, String row) async {
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
  }

  testWidgets('Me › schedule, messages, certificates (sample student)', (
    tester,
  ) async {
    await _open(tester, StudentData.preview, 'Me', height: 1800);
    await tapRow(tester, 'Class Schedule & Attendance');
    expect(find.text('Attendance'), findsOneWidget);
    expect(find.text('Recent classes'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapRow(tester, 'Messages');
    expect(find.text('Class moved: Sat 14 Dec now 5:00 PM'), findsOneWidget);
    await tester.tap(find.text('My Questions'));
    await tester.pumpAndSettle();
    expect(find.textContaining('shift my Saturday class'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapRow(tester, 'Certificates & Achievements');
    expect(find.text('Violin Foundation · Stage 1 Completed'), findsOneWidget);
  });

  testWidgets('fresh student: schedule, notices, certificates are honest', (
    tester,
  ) async {
    await _open(tester, StudentData.fresh, 'Me', height: 1800);
    await tapRow(tester, 'Class Schedule & Attendance');
    expect(find.text('No Class Published Yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapRow(tester, 'Help & Support');
    expect(find.text('Student Help'), findsOneWidget);
    expect(find.text('Email the Academy'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapRow(tester, 'Certificates & Achievements');
    expect(find.text('No certificates yet'), findsOneWidget);
    expect(find.textContaining('(Sample)'), findsNothing);
  });

  testWidgets('Home course switcher lists both sample courses', (tester) async {
    await _open(tester, StudentData.preview, 'Home');
    await tester.tap(find.text('Violin ▾ · 2 courses'));
    await tester.pumpAndSettle();
    expect(find.text('Your courses'), findsOneWidget);
    expect(find.text('Keyboard · Beginner (Sample)'), findsOneWidget);
  });

  for (final StudentData data in <StudentData>[
    StudentData.fresh,
    StudentData.preview,
  ]) {
    testWidgets('batch 2 screens fit 360 dp at 2x (${data.name})', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(360, 5000));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: app(
            StudentHome(session: _student, data: data, onSignOut: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Me').last);
      await tester.pumpAndSettle();
      for (final String row in <String>[
        'Messages',
        'Certificates & Achievements',
        'Class Schedule & Attendance',
        'Notifications',
        'Help & Support',
        if (data.history) ...<String>[
          'Fees & Payments',
          'Payment History & Receipts',
        ],
      ]) {
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: row);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('fees (sample): due → detail → share proof needs reference', (
    tester,
  ) async {
    await _open(tester, StudentData.preview, 'Me', height: 2200);
    await tapRow(tester, 'Fees & Payments');
    expect(find.text('Amount due'), findsOneWidget);
    await tester.tap(find.text('Pay This Fee'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027 Fee'), findsOneWidget);
    await tester.tap(find.text('Share Payment Details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(StudentShareProof.submitLabel));
    await tester.pumpAndSettle();
    expect(find.text(StudentShareProof.referenceError), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Transaction / UTR reference'),
      'UTR123',
    );
    await tester.tap(find.text(StudentShareProof.submitLabel));
    await tester.pumpAndSettle();
    expect(find.text('Details Submitted'), findsOneWidget);
    expect(find.textContaining('nothing was sent'), findsOneWidget);
  });

  testWidgets('receipts filter and receipt preview', (tester) async {
    await _open(tester, StudentData.preview, 'Me', height: 2200);
    await tapRow(tester, 'Payment History & Receipts');
    await tester.tap(find.text('Not accepted').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('October 2026'), findsOneWidget);
    expect(find.textContaining('November 2026'), findsNothing);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Receipt').first);
    await tester.pumpAndSettle();
    expect(find.text('Receipt SMV-RCPT-0112 (Sample)'), findsOneWidget);
  });

  testWidgets('real/fresh student: fees stay closed', (tester) async {
    await _open(tester, StudentData.fresh, 'Me', height: 2200);
    await tapRow(tester, 'Fees & Payments');
    expect(find.text('Amount due'), findsNothing);
    expect(find.text('Membership and fees'), findsOneWidget);
  });
}
