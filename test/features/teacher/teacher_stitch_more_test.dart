import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_data.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_stitch_more.dart';
import 'package:hemanthreddy/features/teacher/blueprint/teacher_stitch_students.dart';
import 'package:hemanthreddy/features/teacher/blueprint/tp_more.dart';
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
    TeacherData? data,
  }) async {
    setViewport(tester, logical: Size(width, 2400));
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 2400),
          textScaler: TextScaler.linear(scale),
        ),
        child: app(
          TeacherScope(
            data: data ?? TeacherData.preview,
            onSignOut: () {},
            selectTab: (_) {},
            child: page,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Families opens the sample thread', (tester) async {
    await show(tester, const TeacherFamiliesStitch());
    expect(find.text('No Family Threads Active'), findsOneWidget);
    await tester.tap(find.text('Preview: Family Thread'));
    await tester.pumpAndSettle();
    expect(find.byType(TeacherFamilyThread), findsOneWidget);
  });

  testWidgets('Thread: quick reply, local send, open student', (tester) async {
    await show(tester, const TeacherFamilyThread());
    expect(find.text('Will do. Is the recital piece decided?'), findsOneWidget);
    await tester.tap(find.text('Great progress'));
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(
      find.text('Riya is making great progress. Well done!'),
      findsOneWidget,
    );
    expect(find.textContaining('local preview only'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.text('About Riya · Open student'));
    await tester.pumpAndSettle();
    expect(find.byType(TeacherStudentWorkspace), findsOneWidget);
  });

  testWidgets('Help calls the academy desk', (tester) async {
    final List<Uri> opened = <Uri>[];
    final Future<bool> Function(Uri) before = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = before);
    await show(tester, const TeacherHelpStitch());
    await tester.tap(find.text('Call Academy Desk · 9866513521'));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), contains('9866513521'));
  });

  testWidgets('More: Stitch rows keep every tool; announcements route', (
    tester,
  ) async {
    await show(tester, const TeacherMore());
    expect(find.text('Profile & More'), findsOneWidget);
    expect(find.text('Pending Decision 5'), findsOneWidget);
    for (final String row in <String>[
      'Faculty Announcements',
      'Faculty Help & Support',
      'Privacy & Terms',
      'Request leave',
      'Recital performers',
      'Discover',
    ]) {
      expect(find.text(row), findsOneWidget);
    }
    await tester.tap(find.text('Faculty Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('No Academy Notices Today'), findsOneWidget);
  });

  testWidgets('every batch C screen fits at 360 dp and 2× text', (
    tester,
  ) async {
    for (final Widget page in <Widget>[
      const TeacherFamiliesStitch(),
      const TeacherFamilyThread(),
      const TeacherNotificationsStitch(),
      const TeacherHelpStitch(),
      const TeacherMore(),
    ]) {
      await show(tester, page, scale: 2, width: 360);
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
    }
  });
}
