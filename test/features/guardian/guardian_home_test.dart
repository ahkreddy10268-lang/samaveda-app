import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/guardian/presentation/child_profile_screen.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show FakeRepo, app;

const ActiveSession parent = ActiveSession(
  uid: 'p',
  role: AppRole.guardian,
  guardianId: 'g1',
  label: '+919800000101',
);

const StudentRecord asha = StudentRecord(
  id: 's1',
  firstName: 'Asha',
  lastName: 'Testchild',
  branchId: 'gachibowli',
  courseIds: <String>['vocal'],
  guardianIds: <String>['g1'],
  synthetic: true,
);

void main() {
  late FakeRepo repo;
  int signOuts = 0;

  setUp(() {
    repo = FakeRepo();
    signOuts = 0;
  });

  Future<void> show(WidgetTester tester) async {
    setViewport(tester, logical: const Size(412, 915));
    await tester.pumpWidget(
      app(
        GuardianHome(
          session: parent,
          repository: repo,
          onSignOut: () => signOuts++,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('no linked children: explained empty state', (tester) async {
    await show(tester);
    expect(find.text('My Family'), findsOneWidget);
    expect(find.text('No children linked yet'), findsOneWidget);
  });

  testWidgets('child card opens the profile: classes, growth dimensions '
      'without scores, pending practice and consent not requested', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[asha];
    repo.linkList = const <GuardianLink>[
      GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
    ];
    await show(tester);
    expect(find.textContaining('Test records'), findsOneWidget);
    await tester.tap(find.text('Asha Testchild'));
    await tester.pumpAndSettle();

    expect(find.byType(ChildProfileScreen), findsOneWidget);
    expect(find.text('Gachibowli Branch'), findsWidgets);
    expect(find.text('Vocal'), findsOneWidget);
    for (final String d in musicalGrowthDimensions) {
      expect(find.text(d), findsOneWidget);
    }
    expect(find.text('No observations yet'), findsNWidgets(6));
    await tester.scrollUntilVisible(find.text('Not requested yet'), 200);
    expect(find.textContaining('Linked as Mother'), findsOneWidget);
    expect(find.textContaining('Opens when teachers are assigned'), findsOne);
  });

  testWidgets('Hub is pending and leads to Discover', (tester) async {
    await show(tester);
    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    expect(find.text('The Hub opens soon'), findsOneWidget);
    await tester.tap(find.text('Open Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Latest from the academy'), findsOneWidget);
  });

  testWidgets('Discover opens public courses with a way back', (tester) async {
    await show(tester);
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('About SaMaVeDa'), findsOneWidget);
  });

  testWidgets('Account: privacy is pending; sign out needs confirmation', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('+919800000101'), findsOneWidget);
    await tester.tap(find.text('Privacy and terms'));
    await tester.pumpAndSettle();
    expect(find.text('Not published yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  testWidgets('long names and 2x text do not overflow', (tester) async {
    repo.studentList = <StudentRecord>[
      const StudentRecord(
        id: 's2',
        firstName: 'Venkata Lakshmi Narasimha',
        lastName: 'Subrahmanyam Testchild',
        branchId: 'nallagandla',
        courseIds: <String>['vocal', 'violin', 'keyboard'],
        guardianIds: <String>['g1'],
      ),
    ];
    setViewport(tester, logical: const Size(320, 640));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: app(
          GuardianHome(session: parent, repository: repo, onSignOut: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.textContaining('Venkata'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Venkata'));
    await tester.pumpAndSettle();
    expect(find.byType(ChildProfileScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
