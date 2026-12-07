import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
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

/// The Figma bottom navigation (D80).
const List<String> parentTabs = <String>[
  'Home',
  'Progress',
  'Schedule',
  'Communication',
  'Profile',
];

const StudentRecord asha = StudentRecord(
  id: 's1',
  firstName: 'Asha',
  lastName: 'Testchild',
  branchId: 'gachibowli',
  courseIds: <String>['vocal'],
  guardianIds: <String>['g1'],
  synthetic: true,
);

const StudentRecord veer = StudentRecord(
  id: 's2',
  firstName: 'Veer',
  lastName: 'Testchild',
  branchId: 'kondapur',
  courseIds: <String>['violin', 'keyboard'],
  guardianIds: <String>['g1'],
  synthetic: true,
);

/// Another family's child: never visible to g1.
const StudentRecord other = StudentRecord(
  id: 's9',
  firstName: 'Other',
  lastName: 'Family',
  branchId: 'miyapur',
  courseIds: <String>['keyboard'],
  guardianIds: <String>['g2'],
  synthetic: true,
);

/// Fails the first children query, then behaves.
class _FlakyRepo extends FakeRepo {
  int failures = 1;

  @override
  Stream<List<StudentRecord>> childrenOf(String guardianId) {
    if (failures > 0) {
      failures--;
      return Stream<List<StudentRecord>>.error(StateError('offline'));
    }
    return super.childrenOf(guardianId);
  }
}

void main() {
  late FakeRepo repo;
  int signOuts = 0;

  setUp(() {
    repo = FakeRepo();
    signOuts = 0;
  });

  Future<void> show(
    WidgetTester tester, {
    ParentData? data,
    Size size = const Size(412, 915),
  }) async {
    setViewport(tester, logical: size);
    await tester.pumpWidget(
      app(
        GuardianHome(
          session: parent,
          repository: repo,
          data: data,
          onSignOut: () => signOuts++,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    for (int i = 0; i < 40 && find.text(text).evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    await Scrollable.ensureVisible(
      tester.element(find.text(text).first),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  Future<void> expectUnavailable(WidgetTester tester) async {
    expect(find.text('Not available yet'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets('Figma navigation: Home, Progress, Schedule, Communication, '
      'Profile', (tester) async {
    await show(tester);
    for (final String t in parentTabs) {
      expect(find.text(t), findsWidgets);
    }
  });

  testWidgets('no linked children: Dashboard Empty; linking is done by the '
      'academy, never from the app', (tester) async {
    await show(tester);
    expect(find.text('No Child Profile Linked'), findsOneWidget);
    await tester.tap(find.text('Link Child Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Linked by the academy'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Need help? Contact Academy'));
    await tester.pumpAndSettle();
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('No Support Tickets'), findsOneWidget);
  });

  testWidgets('real account: only linked children, no sample data, empty '
      'states on every tab', (tester) async {
    repo.studentList = <StudentRecord>[asha, other];
    repo.linkList = const <GuardianLink>[
      GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
    ];
    await show(tester);
    expect(find.text('Asha Testchild'), findsOneWidget);
    expect(find.textContaining('Other Family'), findsNothing);
    expect(find.textContaining('Priya'), findsNothing);
    expect(find.text('No class scheduled yet'), findsOneWidget);
    expect(find.text('Enter Live Classroom'), findsNothing);

    await tab(tester, 'Progress');
    expect(find.text('No progress shared yet'), findsOneWidget);
    await tab(tester, 'Schedule');
    expect(find.text('No Attendance Records'), findsOneWidget);
    await tab(tester, 'Communication');
    expect(find.text('No Messages'), findsOneWidget);
    await tester.tap(find.text('Message Teacher'));
    await tester.pumpAndSettle();
    await expectUnavailable(tester);

    // Public Discover content stays reachable from the Parent app.
    await tester.tap(find.text('View Announcements'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsWidgets);
  });

  testWidgets('client also drops a record not linked to this guardian', (
    tester,
  ) async {
    final ParentData d = ParentData.forAccount(
      guardianId: 'g1',
      students: const <StudentRecord>[asha, other],
      links: const <GuardianLink>[],
    );
    expect(d.children.map((ParentChild c) => c.name), <String>[
      'Asha Testchild',
    ]);
    expect(d.synthetic, isFalse);
    expect(d.sample, isNull);
  });

  testWidgets('Profile: enrollment, link and consent stays disabled', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[asha];
    repo.linkList = const <GuardianLink>[
      GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
    ];
    await show(tester);
    await tab(tester, 'Profile');
    expect(find.text('Child Profile'), findsOneWidget);
    expect(find.text('Vocal'), findsOneWidget);
    expect(find.text('Mother'), findsOneWidget);
    await tapText(tester, 'Not requested yet');
    expect(find.byType(ConsentLayoutScreen), findsOneWidget);
    final Finder give = find.ancestor(
      of: find.text('Give consent'),
      matching: find.byWidgetPredicate((Widget w) => w is ButtonStyleButton),
    );
    expect(tester.widget<ButtonStyleButton>(give).onPressed, isNull);
  });

  testWidgets('two children: switch through the family sheet and dialog', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[asha, veer];
    await show(tester);
    expect(find.text('Asha Testchild'), findsOneWidget);
    await tester.tap(find.text('Asha Testchild'));
    await tester.pumpAndSettle();
    expect(find.text('Your Family'), findsOneWidget);
    await tester.tap(find.text('Veer Testchild'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to Veer?'), findsOneWidget);
    await tester.tap(find.text('Switch to Veer'));
    await tester.pumpAndSettle();
    expect(find.text('Veer Testchild'), findsOneWidget);
    expect(find.text('Asha Testchild'), findsNothing);
    await tab(tester, 'Progress');
    expect(find.text("Veer's Progress"), findsOneWidget);
  });

  testWidgets('fees: honest empty state, no payment offered', (tester) async {
    repo.studentList = <StudentRecord>[asha];
    await show(tester);
    await tapText(tester, 'Fees');
    expect(find.text('Fee details not in the app yet'), findsOneWidget);
    expect(find.text('Pay Now'), findsNothing);
  });

  testWidgets('settings: preferences are not faked; sign out asks first', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[asha];
    await show(tester);
    await tab(tester, 'Profile');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+919800000101'), findsOneWidget);
    await tester.tap(find.byType(Switch).at(1));
    await tester.pumpAndSettle();
    await expectUnavailable(tester);

    await tapText(tester, 'Sign Out');
    expect(find.text('Sign Out?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out').last);
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  testWidgets('connection error shows Connection Lost; Try Again reloads', (
    tester,
  ) async {
    repo = _FlakyRepo()..studentList = <StudentRecord>[asha];
    await show(tester);
    expect(find.text('Connection Lost'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Asha Testchild'), findsOneWidget);
  });

  testWidgets('loading shows the skeleton until both queries answer', (
    tester,
  ) async {
    final StreamController<List<StudentRecord>> kids =
        StreamController<List<StudentRecord>>();
    addTearDown(kids.close);
    repo = _SlowRepo(kids.stream);
    setViewport(tester, logical: const Size(412, 915));
    await tester.pumpWidget(
      app(GuardianHome(session: parent, repository: repo, onSignOut: () {})),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Loading your family'), findsOneWidget);
    kids.add(const <StudentRecord>[asha]);
    await tester.pumpAndSettle();
    expect(find.text('Asha Testchild'), findsOneWidget);
  });

  group('preview (Figma sample, debug only)', () {
    testWidgets('dashboard follows the frame; joining a class never fakes '
        'success', (tester) async {
      await show(tester, data: ParentData.preview);
      expect(find.textContaining('Priya'), findsOneWidget);
      expect(find.text('Ananya Sharma'), findsOneWidget);
      expect(find.text('Vocal Intermediate Group B'), findsOneWidget);
      await tester.tap(find.text('Enter Live Classroom'));
      await tester.pumpAndSettle();
      expect(find.text('Join Live Classroom?'), findsOneWidget);
      await tester.tap(find.text('Join Now'));
      await tester.pumpAndSettle();
      await expectUnavailable(tester);
    });

    testWidgets('payment is never simulated', (tester) async {
      await show(tester, data: ParentData.preview);
      await tapText(tester, 'Fee Due - Aug 15');
      expect(find.text('Action Required'), findsOneWidget);
      await tester.tap(find.text('Pay Now'));
      await tester.pumpAndSettle();
      await expectUnavailable(tester);
    });

    testWidgets('request leave validates, then shows the success state', (
      tester,
    ) async {
      await show(tester, data: ParentData.preview);
      await tab(tester, 'Schedule');
      await tapText(tester, 'Request Leave');
      expect(find.text('Submit Request'), findsOneWidget);
      await tester.tap(find.text('Submit Request'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a date and a reason.'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Medical'));
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Request'));
      await tester.pumpAndSettle();
      expect(find.text('Leave Request Submitted'), findsOneWidget);
    });

    testWidgets('message thread: sending adds to the preview thread', (
      tester,
    ) async {
      await show(tester, data: ParentData.preview);
      await tab(tester, 'Communication');
      await tester.tap(find.text('Message').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Namaste Guru ji');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Namaste Guru ji'), findsOneWidget);
      expect(find.text('Just now'), findsOneWidget);
    });

    testWidgets('second child shows empty modules, not the first child\'s '
        'sample', (tester) async {
      await show(tester, data: ParentData.preview);
      await tester.tap(find.text('Ananya Sharma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arjun Sharma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch to Arjun'));
      await tester.pumpAndSettle();
      await tab(tester, 'Schedule');
      expect(find.text('No Attendance Records'), findsOneWidget);
    });
  });

  testWidgets('long names and 2x text do not overflow (real and preview)', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[
      const StudentRecord(
        id: 's3',
        firstName: 'Venkata Lakshmi Narasimha',
        lastName: 'Subrahmanyam Testchild',
        branchId: 'nallagandla',
        courseIds: <String>['vocal', 'violin', 'keyboard'],
        guardianIds: <String>['g1'],
      ),
    ];
    for (final ParentData? data in <ParentData?>[null, ParentData.preview]) {
      setViewport(tester, logical: const Size(320, 640));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: app(
            GuardianHome(
              key: UniqueKey(),
              session: parent,
              repository: repo,
              data: data,
              onSignOut: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final String t in parentTabs) {
        await tester.tap(find.text(t).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$t ${data != null}');
      }
    }
  });
}

class _SlowRepo extends FakeRepo {
  _SlowRepo(this.kids);

  final Stream<List<StudentRecord>> kids;

  @override
  Stream<List<StudentRecord>> childrenOf(String guardianId) => kids;
}
