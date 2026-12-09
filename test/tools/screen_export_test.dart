import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/guest/guest_shell.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/teacher/data/class_repository.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';

import '../features/guardian/guardian_home_test.dart' show parent, parentTabs;
import '../features/identity/identity_admin_test.dart' show FakeRepo;

/// Renders every role's tab roots with the real fonts into build/screens/
/// for the per-role Figma comparison (Phase 1 batch 3). Runs only with
///   EXPORT_SCREENS=1 flutter test --update-goldens test/tools/
final bool _on = Platform.environment['EXPORT_SCREENS'] == '1';

Future<void> _fonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader l = FontLoader(family);
    for (final String a in assets) {
      l.addFont(rootBundle.load(a));
    }
    await l.load();
  }

  await load('MaterialIcons', <String>['fonts/MaterialIcons-Regular.otf']);
  await load('packages/lucide_icons_flutter/Lucide', <String>[
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ]);
  await load('CormorantGaramond', <String>[
    'assets/fonts/CormorantGaramond-SemiBold.ttf',
    'assets/fonts/CormorantGaramond-Bold.ttf',
  ]);
  await load('Manrope', <String>[
    for (final String w in <String>['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/Manrope-$w.ttf',
  ]);
}

Future<void> _shoot(
  WidgetTester t,
  String role,
  Widget home,
  List<String> tabs, {
  ThemeData? theme,
}) async {
  t.view.physicalSize = const Size(402, 1400);
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 44, bottom: 34);
  addTearDown(t.view.reset);
  t.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  for (final String tab in tabs) {
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: theme ?? SvTheme.light(),
        home: home,
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text(tab).last);
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../build/screens/${role}_${tab.toLowerCase().replaceAll(' ', '_')}.png',
      ),
    );
  }
}

void main() {
  setUpAll(_fonts);

  testWidgets('guest', (WidgetTester t) async {
    await _shoot(t, 'guest', const GuestTabs(), <String>[
      'Home',
      'Courses',
      'Events',
      'Community',
      'Journey',
    ], theme: AppTheme.guest());
  }, skip: !_on);

  testWidgets('student', (WidgetTester t) async {
    await _shoot(
      t,
      'student',
      StudentHome(
        session: const ActiveSession(uid: 's', role: AppRole.student),
        data: StudentData.forAccount('Student'),
        onSignOut: () {},
      ),
      <String>['Home', 'Learning', 'Practice', 'Growth', 'Me'],
    );
  }, skip: !_on);

  testWidgets('parent', (WidgetTester t) async {
    await _shoot(
      t,
      'parent',
      GuardianHome(
        session: parent,
        repository: FakeRepo(),
        data: ParentData.preview,
        onSignOut: () {},
      ),
      parentTabs,
    );
  }, skip: !_on);

  testWidgets('teacher', (WidgetTester t) async {
    await _shoot(
      t,
      'teacher',
      TeacherHome(
        session: const ActiveSession(uid: 't', role: AppRole.teacher),
        // The canonical frames show a real teacher before classes exist.
        data: TeacherData.forAccount('Vocal teacher 1'),
        classes: _NoClasses(),
        onSignOut: () {},
      ),
      <String>['Today', 'Calendar', 'Students', 'Families', 'More'],
    );
  }, skip: !_on);

  testWidgets('admin', (WidgetTester t) async {
    await _shoot(
      t,
      'admin',
      AdminShell(
        session: const ActiveSession(uid: 'a', role: AppRole.admin),
        repository: const PreviewAcademyRepository(),
        service: PreviewIdentityService(),
      ),
      <String>['Home', 'Admissions', 'People', 'Fees', 'More'],
    );
  }, skip: !_on);
}

/// A real teacher before the academy assigns classes.
class _NoClasses implements ClassRepository {
  @override
  Stream<List<ClassSession>> sessions(String u, String f, String t) =>
      Stream<List<ClassSession>>.value(const <ClassSession>[]);
  @override
  Stream<Map<String, RosterStudent>> roster(String u) =>
      Stream<Map<String, RosterStudent>>.value(const <String, RosterStudent>{});
  @override
  Future<Map<String, Mark>> marks(ClassSession s) async => <String, Mark>{};
  @override
  Future<void> markAttendance(String id, Map<String, Mark> m) async {}
  @override
  Future<void> setPractice({
    required String batchId,
    required String title,
    required String instructions,
    required List<String> steps,
    String? due,
    List<String> studentIds = const <String>[],
    bool askRecording = false,
  }) async {}
  @override
  Future<void> addObservation(String id, String area, String text) async {}
}
