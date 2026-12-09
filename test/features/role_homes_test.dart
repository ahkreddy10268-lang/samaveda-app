import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_setup.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_kit.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_more.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_screens.dart';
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
        'Learning',
        'Practice',
        'Growth',
        'Me',
      ]) {
        expect(find.text(tab), findsWidgets);
      }
      for (final Pattern p in <Pattern>[
        '₹',
        'Testchild Five',
        'Your Vocal teacher',
        '92%',
      ]) {
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is Text && (w.data ?? '').contains(p),
          ),
          findsNothing,
          reason: 'sample value $p in a real build',
        );
      }
      // No course fields exist yet: Learning shows the pending card and
      // never the sample enrollment.
      await tester.tap(find.text('Learning').last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('once the academy links your account'),
        findsOneWidget,
      );
      expect(find.text('Sample data for design review'), findsNothing);
    });

    test('a real build never loads preview data, whatever the account', () {
      for (final ActiveSession s in <ActiveSession>[
        student,
        const ActiveSession(
          uid: 'f',
          role: AppRole.student,
          studentId: PreviewIdentityService.freshStudentId,
        ),
      ]) {
        final StudentData d = StudentHome.dataFor(s, preview: false);
        expect(d.synthetic, isFalse);
        expect(d.enrollment, isEmpty);
        expect(d.notifications, isEmpty);
      }
    });

    testWidgets('preview Learning labels its sample enrollment', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(
          StudentHome(
            session: student,
            data: StudentData.preview,
            onSignOut: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Learning').last);
      await tester.pumpAndSettle();
      expect(find.text('Sample data for design review'), findsOneWidget);
    });

    testWidgets('preview data shows the blueprint sample; Sign out confirms', (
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
      expect(find.text('Testchild Five'), findsOneWidget);
      expect(find.text('ID: SAM-2024-0142'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Sign out'), 300);
      await tester.ensureVisible(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(signOuts, 0);
    });
  });

  group('Teacher Home (Figma Teacher Experience, D79)', () {
    Future<void> showTeacher(WidgetTester tester, {TeacherData? data}) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(TeacherHome(session: teacher, data: data, onSignOut: () {})),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('real account: frame layout, empty states, no sample', (
      tester,
    ) async {
      await showTeacher(tester);
      expect(find.text('Pranam, Teacher'), findsOneWidget);
      for (final String t in <String>[
        'Mark Attendance',
        'Review Practice',
        "Today's Batches",
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      // Hidden until the owner sends its Figma frame (D97).
      expect(find.text('Assign HW'), findsNothing);
      expect(find.textContaining('No batches assigned yet'), findsOneWidget);
      for (final Pattern p in <Pattern>[
        'Testparent One',
        'Testchild Five',
        'Testchild Eight',
        'Veena',
      ]) {
        expect(find.textContaining(p), findsNothing, reason: '$p leaked');
      }
      await tester.tap(find.text('Students').last);
      await tester.pumpAndSettle();
      expect(find.text('No Students Yet'), findsOneWidget);
      await tester.tap(find.text('Calendar').last);
      await tester.pumpAndSettle();
      expect(find.text('No Classes Today'), findsOneWidget);
      await tester.ensureVisible(find.text('Plan Upcoming Lessons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plan Upcoming Lessons'));
      await tester.pumpAndSettle();
      expect(find.text('Not available yet'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Families').last);
      await tester.pumpAndSettle();
      expect(find.text('Review Assignments'), findsNothing); // D97
    });

    testWidgets('real account: Review Practice shows nothing to review; '
        'More signs out after confirmation', (tester) async {
      int signOuts = 0;
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(
        app(TeacherHome(session: teacher, onSignOut: () => signOuts++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review Practice'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing to Review'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('More').last);
      await tester.pumpAndSettle();
      // T12: the archived Profile opens from More.
      await tester.tap(find.byType(BpMenuItem).first);
      await tester.pumpAndSettle();
      expect(find.byType(TeacherWorkspace), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final Finder signOut = find.text('Sign out');
      await tester.scrollUntilVisible(
        signOut,
        300,
        scrollable: find
            .descendant(
              of: find.byType(TeacherMore),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();
      expect(signOuts, 1);
    });

    testWidgets('preview: sample batches, Start Session → live class → '
        'End → Attendance Saved → Back to Schedule', (tester) async {
      await showTeacher(tester, data: TeacherData.preview);
      expect(find.text('Pranam, Vocal teacher 1 (VT-01)'), findsOneWidget);
      expect(find.text('VIOLIN ADVANCED'), findsOneWidget);
      expect(find.textContaining('Veena'), findsNothing);
      await tester.tap(find.text('Start Session'));
      await tester.pumpAndSettle(const Duration(milliseconds: 300));
      expect(find.text('Active Attendance'), findsOneWidget);
      // Testchild Three is absent in the frame; mark her present, then select all.
      await tester.tap(
        find.bySemanticsLabel(RegExp('^Testchild Nine, absent')),
      );
      await tester.pump();
      expect(
        find.bySemanticsLabel(RegExp('^Testchild Nine, present')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('End Classroom Session'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(LiveClass),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('End Classroom Session'));
      await tester.pump();
      await tester.tap(find.text('End Classroom Session'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('End Session'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Attendance Saved'), findsOneWidget);
      expect(find.text('6 Present • 0 Absent'), findsOneWidget);
      await tester.tap(find.text('Back to Schedule'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text("Today's Schedule"), findsOneWidget);
    });

    testWidgets('preview: students filter and search; profile tabs', (
      tester,
    ) async {
      await showTeacher(tester, data: TeacherData.preview);
      await tester.tap(find.text('Students').last);
      await tester.pumpAndSettle();
      expect(find.text('Testchild Five'), findsOneWidget);
      await tester.tap(find.text('Violin').first);
      await tester.pumpAndSettle();
      expect(find.text('Testchild Five'), findsNothing);
      expect(find.text('Testchild Seven'), findsOneWidget);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No students found'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Five');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Testchild Five'));
      await tester.pumpAndSettle();
      expect(find.text('Lesson 12: Shankarabharanam'), findsOneWidget);
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text("Testchild Five's Journey"), findsOneWidget);
      await tester.tap(find.text('Readiness'));
      await tester.pumpAndSettle();
      expect(find.text('Skill Assessment Matrix'), findsOneWidget);
    });

    testWidgets('preview: review workspace re-rates and submits', (
      tester,
    ) async {
      await showTeacher(tester, data: TeacherData.preview);
      await tester.tap(find.text('Review Practice'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review Submission').first);
      await tester.pumpAndSettle();
      expect(find.text('4.3 / 5.0'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Rhythm 5 stars'));
      await tester.pump();
      expect(find.text('4.5 / 5.0'), findsOneWidget);
      await tester.tap(find.text('Submit Review'));
      await tester.pumpAndSettle();
      expect(find.text('Review Submitted'), findsOneWidget);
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

    testWidgets('Academy setup (A13) lists five decisions; teaching '
        'structure opens the A14 layout', (tester) async {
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
      await tester.scrollUntilVisible(find.text('Academy setup'), 300);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Academy setup'));
      await tester.pumpAndSettle();
      expect(find.byType(AcademySetupScreen), findsOneWidget);
      expect(find.text('Decision needed from the academy'), findsNWidgets(5));
      await tester.scrollUntilVisible(find.text('Teaching structure'), 200);
      await tester.ensureVisible(find.text('Teaching structure'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teaching structure'));
      await tester.pumpAndSettle();
      expect(find.byType(TeachingSetupScreen), findsOneWidget);
      expect(find.text('Not open yet'), findsOneWidget);
    });
  });

  group('Teacher tabs fit at 360 dp and 2× text', () {
    for (final (String name, TeacherData data) in <(String, TeacherData)>[
      ('real', TeacherData.forAccount('Test Teacher')),
      ('preview', TeacherData.preview),
    ]) {
      testWidgets(name, (tester) async {
        setViewport(tester, logical: const Size(360, 4000));
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 4000),
              textScaler: TextScaler.linear(2),
            ),
            child: app(
              TeacherHome(session: teacher, data: data, onSignOut: () {}),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final String tab in <String>[
          'Calendar',
          'Students',
          'Families',
          'More',
          'Today',
        ]) {
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$name $tab');
        }
      });
    }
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
