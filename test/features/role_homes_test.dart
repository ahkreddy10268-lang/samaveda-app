import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../helpers/test_app.dart';
import 'identity/identity_admin_test.dart' show app;

// Synthetic sessions only; nothing here touches Firebase.
const ActiveSession student = ActiveSession(
  uid: 'preview-student',
  role: AppRole.student,
  studentId: 'preview-student',
);
const ActiveSession teacher = ActiveSession(
  uid: 'preview-teacher',
  role: AppRole.teacher,
  branches: <String>['gachibowli'],
);
const ActiveSession admin = ActiveSession(uid: 'p', role: AppRole.admin);

void main() {
  group('Student Home (Figma Student blueprint)', () {
    testWidgets('real account: blueprint layout, no sample values', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(StudentHome(session: student, onSignOut: () {})),
      );
      await tester.pumpAndSettle();
      for (final String t in <String>['Current Enrollment', 'Quick Services']) {
        expect(find.text(t), findsOneWidget);
      }
      for (final String tab in <String>[
        'Home',
        'Progress',
        'Schedule',
        'Messages',
        'Profile',
      ]) {
        expect(find.text(tab), findsWidgets);
      }
      for (final Pattern p in <Pattern>['₹', 'Ananya', 'Guru Lakshmi', '92%']) {
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is Text && (w.data ?? '').contains(p),
          ),
          findsNothing,
          reason: 'sample value $p in a real build',
        );
      }
      await tester.tap(find.text('Progress').last);
      await tester.pumpAndSettle();
      expect(find.text('No Attendance Records Yet'), findsOneWidget);
    });

    testWidgets('preview data shows the blueprint sample; Log Out confirms', (
      tester,
    ) async {
      int signOuts = 0;
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(
          StudentHome(
            session: student,
            data: StudentData.preview,
            onSignOut: () => signOuts++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ananya Sharma'), findsOneWidget);
      expect(find.text('ID: SAM-2024-0142'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Log Out'), 300);
      await tester.ensureVisible(find.text('Log Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(signOuts, 0);
    });
  });

  group('Teacher Home', () {
    testWidgets('assignments not configured: no invented classes', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(TeacherHome(session: teacher, onSignOut: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.text('Teaching assignments not configured yet'), findsOne);
      expect(find.text('Teacher · Gachibowli'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Layout preview of the daily schedule')),
        findsOneWidget,
      );
      // Scroll past the Hub row so the bottom bar does not cover it.
      await tester.scrollUntilVisible(find.text('Academy notices'), 300);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Family Engagement Hub'));
      await tester.pumpAndSettle();
      expect(find.text('Messages with families'), findsOneWidget);
    });
  });

  group('Admin Home', () {
    testWidgets('hero, pipeline and branches come from live records', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(
          AdminShell(
            session: admin,
            repository: const PreviewAcademyRepository(),
            service: PreviewIdentityService(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The preview repository holds one new synthetic enquiry.
      expect(find.text('New enquiries waiting'), findsOneWidget);
      expect(find.textContaining('1 demo request is waiting'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Admission pipeline'), 300);
      for (final String stage in <String>[
        'Enquiry',
        'Demo scheduled',
        'Applied',
        'Admitted',
        'Closed',
      ]) {
        expect(find.text(stage), findsOneWidget);
      }
      await tester.scrollUntilVisible(find.text('Madinaguda'), 300);
      expect(find.text('0 students'), findsWidgets);
      await tester.tap(find.text('Review enquiries'), warnIfMissed: false);
    });
  });

  group('No overflow at 320 dp and 2× text', () {
    for (final (String name, Widget home) in <(String, Widget)>[
      ('Student', StudentHome(session: student, onSignOut: () {})),
      ('Teacher', TeacherHome(session: teacher, onSignOut: () {})),
    ]) {
      testWidgets(name, (tester) async {
        setViewport(tester, logical: const Size(320, 640));
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: app(home),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
