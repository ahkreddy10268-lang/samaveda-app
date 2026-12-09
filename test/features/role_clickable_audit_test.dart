import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/guest/guest_shell.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../helpers/test_app.dart';
import 'guardian/guardian_home_test.dart' show testchild1, parent, parentTabs;
import 'identity/identity_admin_test.dart' show FakeRepo, app;
import 'student/clickable_audit_test.dart' show auditPage, reset;

/// Clickable audit for Teacher, Parent and Admin
/// (docs/qa/clickable-control-audit.md): on every tab root, tap each
/// enabled control once from a fresh page and require no exception.
/// Outcomes of the important controls are asserted in the role tests.
Future<int> auditShell(
  WidgetTester tester,
  String role,
  Widget shell,
  List<String> tabs,
) async {
  setViewport(tester, logical: const Size(412, 3000));
  await tester.pumpWidget(app(shell));
  await tester.pumpAndSettle();
  int total = 0;
  for (final String tab in tabs) {
    total += await auditPage(tester, '$role › $tab', () async {
      await reset(tester);
      await tester.tap(find.text(tab).last);
    });
  }
  // ignore: avoid_print
  print('Clickable audit ($role): $total controls tapped');
  return total;
}

void main() {
  testWidgets('Guest: every control on every tab works', (tester) async {
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async => true;
    addTearDown(() => ExternalLinks.opener = original);
    setViewport(tester, logical: const Size(412, 3000));
    int total = 0;
    for (final String tab in <String>[
      'Home',
      'Courses',
      'Events',
      'Community',
      'Journey',
    ]) {
      // Guest tabs keep their own page stacks, so rebuild the app fresh.
      total += await auditPage(tester, 'Guest › $tab', () async {
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.guest(),
            home: const GuestTabs(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(tab).last);
      });
    }
    // ignore: avoid_print
    print('Clickable audit (Guest): $total controls tapped');
    expect(total, greaterThan(40));
  });

  testWidgets('Teacher: every control on every tab works', (tester) async {
    final int n = await auditShell(
      tester,
      'Teacher',
      TeacherHome(
        session: const ActiveSession(
          uid: 't',
          role: AppRole.teacher,
          branches: <String>['gachibowli'],
        ),
        onSignOut: () {},
      ),
      <String>['Today', 'Calendar', 'Students', 'Families', 'More'],
    );
    expect(n, greaterThan(20));
  });

  testWidgets('Teacher preview: every control on every tab works', (
    tester,
  ) async {
    final int n = await auditShell(
      tester,
      'Teacher preview',
      TeacherHome(
        session: const ActiveSession(uid: 't', role: AppRole.teacher),
        data: TeacherData.preview,
        onSignOut: () {},
      ),
      <String>['Today', 'Calendar', 'Students', 'Families', 'More'],
    );
    expect(n, greaterThan(40));
  });

  testWidgets('Parent: every control on every tab works', (tester) async {
    final FakeRepo repo = FakeRepo()
      ..studentList = <StudentRecord>[testchild1]
      ..linkList = const <GuardianLink>[
        GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
      ];
    final int n = await auditShell(
      tester,
      'Parent',
      GuardianHome(session: parent, repository: repo, onSignOut: () {}),
      parentTabs,
    );
    expect(n, greaterThan(20));
  });

  testWidgets('Parent preview: every control on every tab works', (
    tester,
  ) async {
    final int n = await auditShell(
      tester,
      'Parent preview',
      GuardianHome(
        session: parent,
        repository: FakeRepo(),
        data: ParentData.preview,
        onSignOut: () {},
      ),
      parentTabs,
    );
    // Four canonical tab roots (D85); the archived Dashboard had more.
    // Discover dropped "Our teachers" with P06 (batch 3).
    expect(n, greaterThanOrEqualTo(30));
  });

  testWidgets('Admin: every control on every tab works', (tester) async {
    final int n = await auditShell(
      tester,
      'Admin',
      AdminShell(
        session: const ActiveSession(uid: 'a', role: AppRole.admin),
        repository: const PreviewAcademyRepository(),
        service: PreviewIdentityService(),
      ),
      <String>['Home', 'Admissions', 'People', 'Fees', 'More'],
    );
    expect(n, greaterThan(20));
  });
}
