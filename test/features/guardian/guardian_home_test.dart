import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/presentation/child_profile_screen.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/guardian/presentation/parent_tabs.dart'
    show ParentChildProfile;
import 'package:hemanthreddy/features/identity/domain/session.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show FakeRepo, app;

const ActiveSession parent = ActiveSession(
  uid: 'p',
  role: AppRole.guardian,
  guardianId: 'g1',
  label: '+919800000101',
);

/// The canonical bottom navigation (P01–P07, D85).
const List<String> parentTabs = <String>[
  'Family',
  'Hub',
  'Discover',
  'Account',
];

const StudentRecord testchild1 = StudentRecord(
  id: 's1',
  firstName: 'Testchild One',
  lastName: '',
  branchId: 'gachibowli',
  courseIds: <String>['vocal'],
  guardianIds: <String>['g1'],
  synthetic: true,
);

const StudentRecord testchild2 = StudentRecord(
  id: 's2',
  firstName: 'Testchild Two',
  lastName: '',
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

  // D99: the child cards sit below the hero, so scroll them into view.
  Future<void> reveal(WidgetTester tester, String text) async {
    for (int i = 0; i < 40 && find.text(text).evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
    }
  }

  // Stitch: the first tap selects a child, tapping the selected one opens
  // the profile.
  Future<void> openChild(WidgetTester tester, String name) async {
    await tapText(tester, name);
    if (find.byType(ParentChildProfile).evaluate().isEmpty) {
      await tapText(tester, name);
    }
  }

  testWidgets('canonical navigation: Family, Hub, Discover, Account', (
    tester,
  ) async {
    await show(tester);
    for (final String t in parentTabs) {
      expect(find.text(t), findsWidgets);
    }
  });

  testWidgets('no linked children: P02; linking is done by the academy, '
      'never from the app', (tester) async {
    await show(tester);
    // Stitch "Active Parent Account": the only action contacts the academy.
    expect(find.text('Welcome to your SaMaVeDa family.'), findsOneWidget);
    expect(find.textContaining('links their student profile'), findsOneWidget);
    expect(find.byType(SvPill), findsOneWidget);
    expect(find.text('Contact the Academy'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('real account: only linked children, no sample data, empty '
      'states inside the child profile and Hub', (tester) async {
    repo.studentList = <StudentRecord>[testchild1, other];
    repo.linkList = const <GuardianLink>[
      GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
    ];
    await show(tester);
    await reveal(tester, 'Testchild One');
    expect(find.text('Testchild One'), findsOneWidget);
    expect(find.textContaining('Gachibowli'), findsWidgets);
    expect(find.textContaining('Other Family'), findsNothing);
    expect(find.textContaining('Testparent Three'), findsNothing);

    await openChild(tester, 'Testchild One');
    await tapText(tester, 'Schedule & Attendance');
    expect(find.text('No Attendance Records'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapText(tester, 'Learning Progress');
    expect(find.text('No progress shared yet'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tab(tester, 'Hub');
    expect(
      find.text('Teacher messaging is not available just yet.'),
      findsOneWidget,
    );
    expect(find.text('Guru Ananya Lakshmi'), findsNothing);
    // Public Discover content stays reachable from the Hub.
    await tester.tap(find.text('Open Discover'));
    await tester.pumpAndSettle();
    expect(
      find.text('Teacher messaging is not available just yet.'),
      findsNothing,
    );
  });

  testWidgets('client also drops a record not linked to this guardian', (
    tester,
  ) async {
    final ParentData d = ParentData.forAccount(
      guardianId: 'g1',
      students: const <StudentRecord>[testchild1, other],
      links: const <GuardianLink>[],
    );
    expect(d.children.map((ParentChild c) => c.name), <String>[
      'Testchild One',
    ]);
    expect(d.synthetic, isFalse);
    expect(d.sample, isNull);
  });

  testWidgets('child profile: consent stays disabled (P04, P09)', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[testchild1];
    repo.linkList = const <GuardianLink>[
      GuardianLink(studentId: 's1', guardianId: 'g1', relationship: 'mother'),
    ];
    await show(tester);
    await openChild(tester, 'Testchild One');
    expect(find.text('Gachibowli Branch'), findsOneWidget);
    expect(find.text('Vocal'), findsOneWidget);
    await tapText(tester, 'Not requested yet');
    expect(find.byType(ConsentLayoutScreen), findsOneWidget);
    final Finder give = find.ancestor(
      of: find.text('Give consent'),
      matching: find.byType(SvPill),
    );
    expect(tester.widget<SvPill>(give).onPressed, isNull);
  });

  testWidgets('two children: each profile shows that child', (tester) async {
    repo.studentList = <StudentRecord>[testchild1, testchild2];
    await show(tester);
    await reveal(tester, 'Testchild One');
    expect(find.text('Testchild One'), findsOneWidget);
    await openChild(tester, 'Testchild Two');
    expect(find.textContaining('Viewing Testchild Two'), findsOneWidget);
    await tapText(tester, 'Kondapur Branch'); // scrolls it into view
    expect(find.text('Kondapur Branch'), findsOneWidget);
    await tapText(tester, 'Learning Progress');
    expect(find.textContaining('Viewing Testchild Two'), findsOneWidget);
    expect(find.text('No progress shared yet'), findsOneWidget);
  });

  testWidgets('fees: honest empty state, no payment offered', (tester) async {
    repo.studentList = <StudentRecord>[testchild1];
    await show(tester);
    await tab(tester, 'Account');
    await tapText(tester, 'Fees & Financials');
    expect(
      find.text('Fee details are not available in the app yet.'),
      findsOneWidget,
    );
    expect(find.text('Pay Now'), findsNothing);
  });

  testWidgets('account: who is signed in; sign out asks first (P08)', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[testchild1];
    await show(tester);
    await tab(tester, 'Account');
    expect(find.textContaining('98000 00101'), findsWidgets);
    await tapText(tester, 'Sign out');
    expect(find.text('Sign Out of SaMaVeDa?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);
    await tapText(tester, 'Sign out');
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  testWidgets('connection error shows Connection Lost; Try Again reloads', (
    tester,
  ) async {
    repo = _FlakyRepo()..studentList = <StudentRecord>[testchild1];
    await show(tester);
    expect(find.text('Connection Lost'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Testchild One'), findsOneWidget);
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
    kids.add(const <StudentRecord>[testchild1]);
    await tester.pumpAndSettle();
    expect(find.text('Testchild One'), findsOneWidget);
  });

  group('preview (Figma sample, debug only)', () {
    testWidgets('family lists the sample children', (tester) async {
      await show(tester, data: ParentData.preview);
      await reveal(tester, 'Testchild Five');
      expect(find.text('Testchild Five'), findsWidgets);
      await reveal(tester, 'Testchild Six');
      expect(find.text('Testchild Six'), findsWidgets);
      await reveal(tester, 'Me — Testparent');
      expect(find.text('Me — Testparent'), findsOneWidget);
    });

    testWidgets('payment is never simulated', (tester) async {
      await show(tester, data: ParentData.preview);
      await tab(tester, 'Account');
      await tapText(tester, 'Fees & Financials');
      await tapText(tester, 'View Fee Details');
      await tapText(tester, 'Pay Now');
      expect(find.text('Placeholder Only — Not Operational'), findsOneWidget);
      await tapText(tester, 'Share Payment Details');
      final Finder share = find.ancestor(
        of: find.text('Share Payment Details'),
        matching: find.byType(SvPill),
      );
      expect(tester.widget<SvPill>(share).onPressed, isNull);
    });

    testWidgets('leave requests stay a preview: nothing is sent', (
      tester,
    ) async {
      await show(tester, data: ParentData.preview);
      await openChild(tester, 'Testchild Five');
      await tapText(tester, 'Schedule & Attendance');
      expect(find.text('Next Confirmed Class'), findsOneWidget);
      await tapText(tester, 'Attendance');
      expect(find.text('94%'), findsOneWidget);
      await tapText(tester, 'Last Month');
      expect(find.text('100%'), findsOneWidget);
      await tapText(tester, 'Leave Requests');
      expect(find.text('Unavailable'), findsOneWidget);
      expect(
        find.text('Preview only — no leave request is sent.'),
        findsOneWidget,
      );
      expect(find.text('Submit Request'), findsNothing);
    });

    testWidgets('message thread: sending adds to the preview thread', (
      tester,
    ) async {
      await show(tester, data: ParentData.preview);
      await tab(tester, 'Hub');
      await tester.tap(find.text('Message').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Namaste, teacher');
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Namaste, teacher'), findsOneWidget);
      expect(find.text('Just now'), findsOneWidget);
    });

    testWidgets('second child shows empty modules, not the first child\'s '
        'sample', (tester) async {
      await show(tester, data: ParentData.preview);
      await openChild(tester, 'Testchild Six');
      await tapText(tester, 'Schedule & Attendance');
      expect(find.text('No Attendance Records'), findsOneWidget);
    });
  });

  testWidgets('long names and 2x text do not overflow (real and preview)', (
    tester,
  ) async {
    repo.studentList = <StudentRecord>[
      const StudentRecord(
        id: 's3',
        firstName: 'Verylongfirstname Testparent One Middlename',
        lastName: 'Verylonglastname Testchild',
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
      await tester.tap(find.text('Family').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'profile ${data != null}');
    }
  });
}

class _SlowRepo extends FakeRepo {
  _SlowRepo(this.kids);

  final Stream<List<StudentRecord>> kids;

  @override
  Stream<List<StudentRecord>> childrenOf(String guardianId) => kids;
}
