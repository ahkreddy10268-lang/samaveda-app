import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_admissions.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_common.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_people.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_setup.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_staff.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart'
    show FakeIdentity, FakeRepo, admin, app, staff;

/// FakeRepo with records for the Admin screens (synthetic only).
class _Repo extends FakeRepo {
  List<AuditEntry> auditList = <AuditEntry>[];
  List<EnquiryRecord> enquiryList = <EnquiryRecord>[];
  List<AdmissionRecord> admissionList = <AdmissionRecord>[];
  List<GuardianRecord> guardianList = <GuardianRecord>[];
  List<StaffRecord> staffList = <StaffRecord>[];
  bool auditFails = false;
  int staffReads = 0;

  @override
  Stream<List<AuditEntry>> audit() => auditFails
      ? Stream<List<AuditEntry>>.error(Exception('denied'))
      : Stream.value(auditList);
  @override
  Stream<List<EnquiryRecord>> enquiries(ActiveSession s) =>
      Stream.value(enquiryList);
  @override
  Stream<List<AdmissionRecord>> admissions(ActiveSession s) =>
      Stream.value(admissionList);
  @override
  Stream<List<GuardianRecord>> guardians(ActiveSession s) =>
      Stream.value(guardianList);
  @override
  Stream<List<StaffRecord>> staff() {
    staffReads++;
    return Stream.value(staffList);
  }
}

const StudentRecord _meera = StudentRecord(
  id: 'st-testchild3',
  firstName: 'Testchild Three',
  lastName: '',
  branchId: 'miyapur',
  courseIds: <String>['keyboard'],
  synthetic: true,
);

const EnquiryRecord _diya = EnquiryRecord(
  id: 'dq1',
  contactName: 'Test Parent',
  mobile: '9800000103',
  courseId: 'violin',
  branchId: 'gachibowli',
  status: 'new',
  learnerFirstName: 'Testchild Four',
  reference: 'SMV-TEST01',
);

AdminContext _ctx(FakeRepo repo, {ActiveSession session = admin}) =>
    AdminContext(session: session, repository: repo, identity: FakeIdentity());

Future<void> _open(WidgetTester t, Widget page) async {
  setViewport(t, logical: const Size(412, 1400));
  await t.pumpWidget(app(page));
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  // Lazily built lists: scroll the visible list until the row exists.
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  group('A12 Activity log', () {
    testWidgets('shows server entries read-only, opened from Home', (t) async {
      final _Repo repo = _Repo()
        ..auditList = <AuditEntry>[
          AuditEntry(
            action: 'guardian.linked',
            actorRole: 'admin',
            targetType: 'student',
            targetId: 'st-testchild3',
            at: DateTime.now(),
          ),
          const AuditEntry(
            action: 'demoRequest.created',
            actorRole: '',
            targetType: 'demoRequest',
            targetId: 'dq1',
          ),
        ];
      await _open(
        t,
        AdminShell(session: admin, repository: repo, service: FakeIdentity()),
      );
      await _tap(t, find.text('Activity Log').first);
      expect(find.text('Latest 50 changes'), findsOneWidget);
      expect(find.text('Guardian linked'), findsOneWidget);
      expect(find.textContaining('Admin · '), findsOneWidget);
      expect(find.text('Demo request'), findsOneWidget);
      expect(find.text('Guest'), findsOneWidget);
      expect(
        find.text(
          'Read-only. Entries are written by the server, never edited.',
        ),
        findsOneWidget,
      );
      // No edit or delete control on the log.
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(Dismissible), findsNothing);
    });

    testWidgets('empty and error states', (t) async {
      final _Repo repo = _Repo();
      await _open(t, ActivityLogScreen(ctx: _ctx(repo)));
      expect(find.text('No activity yet'), findsOneWidget);
      repo.auditFails = true;
      await _open(t, ActivityLogScreen(ctx: _ctx(repo)));
      expect(find.textContaining("Couldn't load records"), findsOneWidget);
    });

    test('time label: today shows the time, older entries the date', () {
      final DateTime now = DateTime(2026, 12, 1, 12);
      expect(
        ActivityLogScreen.when(
          AuditEntry(
            action: 'x',
            actorRole: 'staff',
            targetType: 't',
            targetId: 'i',
            at: DateTime(2026, 12, 1, 9, 5),
          ),
          now,
        ),
        'Staff · 09:05',
      );
      expect(
        ActivityLogScreen.when(
          AuditEntry(
            action: 'x',
            actorRole: 'admin',
            targetType: 't',
            targetId: 'i',
            at: DateTime(2026, 11, 26, 23, 17),
          ),
          now,
        ),
        'Admin · 26 Nov 23:17',
      );
    });
  });

  group('Home and More', () {
    testWidgets('admin: Staff tile is a live count; More reaches '
        'Notifications and Academy setup', (t) async {
      final _Repo repo = _Repo()
        ..staffList = const <StaffRecord>[
          StaffRecord(
            uid: 'u1',
            displayName: 'Test Teacher',
            email: 't@samaveda.test',
            role: 'teacher',
            status: 'invited',
          ),
        ];
      await _open(
        t,
        AdminShell(session: admin, repository: repo, service: FakeIdentity()),
      );
      expect(find.text('Staff team'), findsOneWidget); // Home staff row
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      await _tap(t, find.text('Notifications'));
      // Live counts only; fee receipts stay a pending card.
      expect(find.text('0 New Enquiries'), findsOneWidget);
      expect(find.text('Fee receipts awaiting verification'), findsOneWidget);
      await _tap(t, find.text('5 Academy Setup Decisions Pending'));
      expect(find.byType(AcademySetupScreen), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      await _tap(t, find.text('Academy setup'));
      expect(find.text('5 Decisions Awaiting Academy Owner'), findsOneWidget);
    });

    testWidgets('branch staff: no Staff tab, no staff query, no Activity '
        'log', (t) async {
      final _Repo repo = _Repo();
      await _open(
        t,
        AdminShell(session: staff, repository: repo, service: FakeIdentity()),
      );
      expect(repo.staffReads, 0);
      expect(find.text('New Enquiries'), findsOneWidget);
      expect(find.text('Staff team'), findsNothing);
      expect(find.text('Activity Log'), findsNothing);
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('Activity log'), findsNothing);
      expect(find.text('Branch Notifications'), findsOneWidget);
    });

    testWidgets('preview data stays inside the branch staff scope', (t) async {
      await _open(
        t,
        AdminShell(
          session: staff, // Gachibowli only
          repository: const PreviewAcademyRepository(),
          service: FakeIdentity(),
        ),
      );
      await t.tap(find.text('People'));
      await t.pumpAndSettle();
      expect(find.text('Testchild One'), findsOneWidget);
      expect(find.text('Testchild Three'), findsNothing); // Miyapur
      expect(find.text('Testchild Two'), findsNothing); // Kondapur
    });
  });

  group('A02 enquiries', () {
    testWidgets('list masks the number; Details shows it and says a request '
        'is not a class', (t) async {
      final _Repo repo = _Repo()..enquiryList = <EnquiryRecord>[_diya];
      await _open(t, Scaffold(body: AdmissionsTab(ctx: _ctx(repo))));
      expect(find.text('1 waiting'), findsOneWidget);
      expect(find.text('Testchild Four'), findsOneWidget);
      expect(find.textContaining('9800000103'), findsNothing);
      expect(
        find.text('+91 ••••••••03 · Asked for a free demo class'),
        findsOneWidget,
      );
      await _tap(t, find.text('Details'));
      expect(find.text('SMV-TEST01'), findsOneWidget);
      expect(find.text('+91 9800000103'), findsOneWidget);
      expect(find.textContaining('not a confirmed class'), findsOneWidget);
      // Details has no action that books or confirms anything.
      expect(find.byType(FilledButton), findsNothing);
      expect(repo.calls, isEmpty);
    });

    test('maskedMobile keeps only the last two digits', () {
      expect(maskedMobile('9800000103'), '+91 ••••••••03');
      expect(maskedMobile('12'), '+91 ••••');
    });
  });

  group('A03 admission detail', () {
    testWidgets('Move to rows: each move asks for a note and is recorded', (
      t,
    ) async {
      final _Repo repo = _Repo()
        ..admissionList = const <AdmissionRecord>[
          AdmissionRecord(
            id: 'ad1',
            courseId: 'vocal',
            branchId: 'gachibowli',
            status: AdmissionStatus.enquiry,
            label: 'Demo enquiry',
            reference: 'SMV-6EZWUW',
          ),
        ];
      await _open(t, AdmissionDetail(ctx: _ctx(repo), admissionId: 'ad1'));
      expect(find.text('SMV-6EZWUW'), findsOneWidget);
      expect(find.text('Move to'), findsOneWidget);
      expect(find.text('Records who moved it and when'), findsWidgets);
      expect(find.text('Asks for a reason'), findsOneWidget);
      await _tap(t, find.text('Demo scheduled'));
      // Cancel records nothing.
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(repo.calls, isEmpty);
      await _tap(t, find.text('Demo scheduled'));
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect(repo.calls, <String>['move ad1 demo_scheduled']);
    });

    testWidgets('family request: shows what they asked for; follow-up move', (
      t,
    ) async {
      final _Repo repo = _Repo()
        ..admissionList = const <AdmissionRecord>[
          AdmissionRecord(
            id: 'ad2',
            courseId: 'violin',
            branchId: '',
            status: AdmissionStatus.applied,
            label: 'Asha Rao',
            reference: 'SMV-ABC234',
            request: <String, Object?>{
              'learnerFirstName': 'Asha',
              'learnerLastName': 'Rao',
              'learnerAge': 9,
              'contactName': 'Ravi',
              'mode': 'online',
              'preferredDays': <String>['sat', 'sun'],
              'preferredTime': 'evening',
              'note': 'Prefers weekends',
            },
          ),
        ];
      await _open(t, AdmissionDetail(ctx: _ctx(repo), admissionId: 'ad2'));
      expect(find.text('Online (academy office)'), findsOneWidget);
      expect(find.text('Family’s request'), findsOneWidget);
      expect(find.text('Sat, Sun'), findsOneWidget);
      expect(find.text('Prefers weekends'), findsOneWidget);
      await _tap(t, find.text('Follow-up'));
      expect(find.text('Confirm Decision'), findsOneWidget);
      await t.tap(find.text('Request Follow-up').last);
      await t.pumpAndSettle();
      expect(find.text('Write the note the family will see.'), findsOneWidget);
      expect(repo.calls, isEmpty);
      await t.enterText(find.byType(TextField), 'Please call us about timing');
      await t.tap(find.text('Request Follow-up').last);
      await t.pumpAndSettle();
      expect(repo.calls, <String>['move ad2 follow_up']);
      expect(find.text('Follow-up Requested'), findsOneWidget);
      expect(find.text('What happens next'), findsOneWidget);
    });
  });

  group('A03 decision / A02b demo visit', () {
    testWidgets('approval needs the schedule checked', (t) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera]
        ..admissionList = <AdmissionRecord>[
          AdmissionRecord(
            id: 'ad3',
            courseId: 'vocal',
            branchId: _meera.branchId,
            status: AdmissionStatus.applied,
            studentId: _meera.id,
            label: 'Meera',
          ),
        ];
      await _open(t, AdmissionDetail(ctx: _ctx(repo), admissionId: 'ad3'));
      await _tap(t, find.text('Admitted'));
      expect(find.textContaining('not payment confirmation'), findsOneWidget);
      await t.tap(find.text('Confirm Admission Approval'));
      await t.pumpAndSettle();
      expect(
        find.text('Confirm you checked batch availability first.'),
        findsOneWidget,
      );
      await t.tap(find.textContaining('Schedule checked'));
      await t.pump();
      await t.tap(find.text('Confirm Admission Approval'));
      await t.pumpAndSettle();
      expect(repo.calls, <String>['move ad3 admitted']);
      expect(find.text('Admission Approved'), findsOneWidget);
    });

    testWidgets('confirm a demo visit (A02b)', (t) async {
      final _Repo repo = _Repo()..enquiryList = <EnquiryRecord>[_diya];
      await _open(
        t,
        ConfirmVisitScreen(
          ctx: _ctx(repo),
          enquiry: _diya,
          today: DateTime(2026, 12, 19),
        ),
      );
      await t.tap(find.text('Confirm Visit'));
      await t.pumpAndSettle();
      expect(find.text('Choose a date.'), findsOneWidget);
      await t.tap(find.text('Choose a date'));
      await t.pumpAndSettle();
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      await t.tap(find.text('3:00 PM'));
      await t.pump();
      expect(
        find.textContaining('Your demo visit is confirmed for'),
        findsOneWidget,
      );
      await t.tap(find.text('Confirm Visit'));
      await t.pumpAndSettle();
      expect(repo.calls, <String>['visit dq1 gachibowli 2026-12-19 3:00 PM']);
    });

    testWidgets('a confirmed visit can be marked completed', (t) async {
      const EnquiryRecord visited = EnquiryRecord(
        id: 'dq1',
        contactName: 'Test Parent',
        mobile: '9800000103',
        courseId: 'violin',
        branchId: 'gachibowli',
        status: 'new',
        visitStatus: 'confirmed',
        visitDate: '2026-12-20',
        visitTime: '3:00 PM',
        visitBranchId: 'gachibowli',
      );
      final _Repo repo = _Repo()..enquiryList = <EnquiryRecord>[visited];
      await _open(t, EnquiryDetail(enquiry: visited, ctx: _ctx(repo)));
      expect(find.text('Confirm Demo Visit'), findsNothing);
      await _tap(t, find.text('Mark Visit Completed'));
      await t.tap(find.text('Mark completed'));
      await t.pumpAndSettle();
      expect(repo.calls, <String>['visitStatus dq1 completed']);
    });
  });

  group('parent-learner tick', () {
    testWidgets('admin marks a parent as also a student', (t) async {
      final _Repo repo = _Repo()
        ..guardianList = const <GuardianRecord>[
          GuardianRecord(
            id: 'g9',
            displayName: 'Learner Testparent',
            phone: '+919800000103',
            status: 'active',
          ),
        ];
      await _open(t, GuardianDetail(ctx: _ctx(repo), guardianId: 'g9'));
      await _tap(t, find.text('Parent is also a student'));
      await t.pumpAndSettle();
      expect(repo.calls, <String>['learner g9 true']);
    });

    testWidgets('branch staff cannot change it', (t) async {
      final _Repo repo = _Repo()
        ..guardianList = const <GuardianRecord>[
          GuardianRecord(
            id: 'g9',
            displayName: 'Learner Testparent',
            phone: '+919800000103',
            status: 'active',
            learner: true,
          ),
        ];
      await _open(
        t,
        GuardianDetail(ctx: _ctx(repo, session: staff), guardianId: 'g9'),
      );
      expect(find.text('Parent is also a student'), findsNothing);
      expect(find.text('This parent is also a student.'), findsOneWidget);
    });
  });

  group('A05 / A07 student and guardian link', () {
    testWidgets('no guardian: empty card, sheet links with the chosen '
        'relationship; teaching stays pending', (t) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera]
        ..guardianList = const <GuardianRecord>[
          GuardianRecord(
            id: 'g9',
            displayName: 'Nolink Testparent',
            phone: '+919800000103',
            status: 'invited',
            synthetic: true,
          ),
        ];
      await _open(
        t,
        StudentDetail(ctx: _ctx(repo), studentId: 'st-testchild3'),
      );
      expect(find.text('Miyapur Branch · test record'), findsOneWidget);
      expect(find.text('Keyboard'), findsOneWidget);
      expect(find.text('No guardian linked'), findsOneWidget);
      expect(find.text('Teacher and class'), findsOneWidget);
      expect(
        find.text('Academy decision 5: teaching structure.'),
        findsOneWidget,
      );
      await _tap(t, find.text('Link guardian'));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Link a guardian'), findsOneWidget);
      await t.tap(find.widgetWithText(ChoiceChip, 'Father'));
      await t.pumpAndSettle();
      await t.tap(find.text('Link guardian').last);
      await t.pumpAndSettle();
      expect(repo.calls, <String>['link st-testchild3 g9 father']);
    });

    testWidgets('closing the sheet links nothing', (t) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera]
        ..guardianList = const <GuardianRecord>[
          GuardianRecord(
            id: 'g9',
            displayName: 'Nolink Testparent',
            phone: '+919800000103',
            status: 'invited',
          ),
        ];
      await _open(
        t,
        StudentDetail(ctx: _ctx(repo), studentId: 'st-testchild3'),
      );
      await _tap(t, find.text('Link guardian'));
      await t.tapAt(const Offset(200, 40)); // the scrim
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(repo.calls, isEmpty);
    });
  });

  group('G09 / A10 / A11 privileged actions', () {
    testWidgets('re-auth: an expired admin sign-in asks for the password '
        'and retries once', (t) async {
      final _Repo repo = _Repo()
        ..reauthFailures = 1
        ..staffList = const <StaffRecord>[
          StaffRecord(
            uid: 'u1',
            displayName: 'Test Teacher',
            email: 't@samaveda.test',
            role: 'teacher',
            status: 'active',
            branches: <String>['kondapur'],
          ),
        ];
      final FakeIdentity id = FakeIdentity();
      await _open(
        t,
        Scaffold(
          body: StaffScreen(
            ctx: AdminContext(session: admin, repository: repo, identity: id),
          ),
        ),
      );
      expect(find.text('Teacher · Kondapur\nt@samaveda.test'), findsOneWidget);
      await _tap(t, find.text('Test Teacher'));
      expect(find.text('Disable Test Teacher?'), findsOneWidget);
      expect(
        find.textContaining('You can enable the account again.'),
        findsOneWidget,
      );
      await t.tap(find.widgetWithText(FilledButton, 'Disable'));
      await t.pumpAndSettle();
      expect(find.text('Confirm it’s you'), findsOneWidget);
      expect(find.textContaining('sign-in from the last hour'), findsOneWidget);
      expect(repo.calls, isEmpty);
      await t.enterText(find.byType(TextField), 'pw');
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect(id.calls, contains('reauth pw'));
      expect(repo.calls, <String>['disable u1']);
    });

    testWidgets('A10: saved invitation is a page that says nothing was sent', (
      t,
    ) async {
      await _open(t, const InvitationSavedScreen());
      expect(find.text('Invitation saved, not sent'), findsOneWidget);
      expect(find.text('Back to staff'), findsOneWidget);
      expect(find.text('Email invitations'), findsOneWidget);
      expect(find.textContaining('sent to'), findsNothing);
      expect(find.textContaining('oobCode'), findsNothing);
    });
  });

  testWidgets('every Admin root fits at 2x text on 320 dp', (t) async {
    setViewport(t, logical: const Size(320, 640));
    final _Repo repo = _Repo()
      ..enquiryList = <EnquiryRecord>[_diya]
      ..studentList = <StudentRecord>[_meera];
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: app(
          AdminShell(session: admin, repository: repo, service: FakeIdentity()),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final String tab in <String>['Admissions', 'People', 'Fees', 'More']) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: tab);
    }
  });

  group('Canonical tabs (AM01, AE06, D84)', () {
    testWidgets('Fees shows only real fees, never sample amounts', (t) async {
      await _open(
        t,
        AdminShell(
          session: admin,
          repository: _Repo(),
          service: FakeIdentity(),
        ),
      );
      await t.tap(find.text('Fees'));
      await t.pumpAndSettle();
      expect(find.text('No fees added yet.'), findsOneWidget);
      expect(find.text('Add a fee'), findsOneWidget);
      expect(find.textContaining('₹'), findsNothing);
    });

    testWidgets('More follows AM01; unbuilt rows open a pending card', (
      t,
    ) async {
      await _open(
        t,
        AdminShell(
          session: admin,
          repository: _Repo(),
          service: FakeIdentity(),
        ),
      );
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('People and classes'), findsOneWidget);
      await _tap(t, find.text('Staff'));
      expect(find.text('Invite staff'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await _tap(t, find.text('Classes and teachers'));
      expect(find.text('Not available yet'), findsOneWidget);
      expect(find.textContaining('decision 5'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await _tap(t, find.text('Reports'));
      expect(find.text('Not available yet'), findsOneWidget);
    });

    testWidgets('branch staff: Fees tab, no Staff row in More', (t) async {
      final _Repo repo = _Repo();
      await _open(
        t,
        AdminShell(session: staff, repository: repo, service: FakeIdentity()),
      );
      await t.tap(find.text('Fees'));
      await t.pumpAndSettle();
      expect(find.text('Gachibowli'), findsOneWidget);
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('Staff'), findsNothing);
      expect(repo.staffReads, 0);
    });
  });

  group('Stitch admin batch A (A04–A10)', () {
    const GuardianRecord priya = GuardianRecord(
      id: 'g1',
      displayName: 'Testparent One',
      phone: '+919800000101',
      status: 'active',
      synthetic: true,
    );
    const StudentRecord linked = StudentRecord(
      id: 'st-linked',
      firstName: 'Testchild Linked',
      lastName: '',
      branchId: 'kondapur',
      courseIds: <String>['violin'],
      guardianIds: <String>['g9'],
      synthetic: true,
    );

    testWidgets('A06 guardian: masked mobile header, Link Another Child', (
      t,
    ) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera, linked]
        ..guardianList = const <GuardianRecord>[priya];
      await _open(t, GuardianDetail(ctx: _ctx(repo), guardianId: 'g1'));
      expect(find.text('ADMIN PORTAL · GUARDIAN'), findsOneWidget);
      expect(find.textContaining('••••'), findsWidgets);
      await _tap(t, find.text('Link Another Child'));
      expect(find.byType(LinkChildScreen), findsOneWidget);
      // A07: the child already linked elsewhere cannot be chosen.
      expect(find.text('Already linked to another parent'), findsOneWidget);
      await t.tap(find.text('Testchild Linked'));
      await t.pump();
      expect(find.text('Choose a child to link.'), findsOneWidget);
      await t.tap(find.text('Testchild Three'));
      await t.pump();
      expect(
        find.textContaining('Testchild Three will be linked to Testparent One'),
        findsOneWidget,
      );
      await _tap(t, find.text('Link Child'));
      expect(repo.calls, <String>['link st-testchild3 g1 mother']);
    });

    testWidgets('A08 staff filters by role', (t) async {
      final _Repo repo = _Repo()
        ..staffList = const <StaffRecord>[
          StaffRecord(
            uid: 't1',
            displayName: 'Testteacher One',
            email: 't1@samaveda.test',
            role: 'teacher',
            status: 'active',
          ),
          StaffRecord(
            uid: 's1',
            displayName: 'Teststaff One',
            email: 's1@samaveda.test',
            role: 'staff',
            status: 'invited',
          ),
        ];
      await _open(t, StaffScreen(ctx: _ctx(repo)));
      expect(find.text('Testteacher One'), findsOneWidget);
      await t.tap(find.widgetWithText(ChoiceChip, 'Invited'));
      await t.pumpAndSettle();
      expect(find.text('Testteacher One'), findsNothing);
      expect(find.text('Teststaff One'), findsOneWidget);
      expect(find.textContaining('never verify payments'), findsOneWidget);
    });

    testWidgets('A09 branch staff keep one branch', (t) async {
      await _open(t, InviteStaffForm(ctx: _ctx(_Repo()), showTestLink: false));
      expect(find.text(roleDuties['teacher']!), findsOneWidget);
      await _tap(t, find.text('Branch staff'));
      await _tap(t, find.widgetWithText(FilterChip, 'Kondapur'));
      await _tap(t, find.widgetWithText(FilterChip, 'Miyapur'));
      final Iterable<FilterChip> on = t
          .widgetList<FilterChip>(find.byType(FilterChip))
          .where((FilterChip c) => c.selected);
      expect(on.length, 1);
    });

    testWidgets('A10 shows the saved invitation, masked email', (t) async {
      await _open(
        t,
        const InvitationSavedScreen(
          name: 'Testteacher Two',
          role: 'Teacher',
          where: 'Kondapur',
          email: 'teacher2@samaveda.test',
        ),
      );
      expect(find.text('Testteacher Two'), findsOneWidget);
      expect(find.textContaining('teacher2@'), findsNothing);
      expect(find.text('What happens next'), findsOneWidget);
    });

    testWidgets('batch A screens fit at 2x text on 320 dp', (t) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera, linked]
        ..guardianList = const <GuardianRecord>[priya];
      for (final Widget page in <Widget>[
        PeopleTab(ctx: _ctx(repo)),
        StudentDetail(ctx: _ctx(repo), studentId: 'st-testchild3'),
        GuardianDetail(ctx: _ctx(repo), guardianId: 'g1'),
        LinkChildScreen(ctx: _ctx(repo), guardian: priya),
        StaffScreen(ctx: _ctx(repo)),
        InviteStaffForm(ctx: _ctx(repo), showTestLink: false),
        const InvitationSavedScreen(name: 'A', role: 'Teacher', where: 'B'),
      ]) {
        setViewport(t, logical: const Size(320, 1400));
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 1400),
              textScaler: TextScaler.linear(2),
            ),
            child: app(page),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '${page.runtimeType}');
      }
    });
  });

  group('Stitch admin batch B (A12–A14, notifications, More)', () {
    testWidgets('A13 decision expands to what it blocks', (t) async {
      await _open(t, const AcademySetupScreen());
      expect(find.text('5 Waiting'), findsOneWidget);
      await t.tap(find.text('Payments & Financial Policy'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'Confirm official fee schedule and refund policy in writing.',
        ),
        findsOneWidget,
      );
      await _tap(t, find.text('Open Teaching Setup Preview'));
      expect(find.text('Guru-to-Batch Assignment'), findsOneWidget);
      expect(find.text('Blocked'), findsNWidgets(3));
    });

    testWidgets('More: payments opens Fees; staff scope hides admin rows', (
      t,
    ) async {
      await _open(
        t,
        AdminShell(
          session: admin,
          repository: _Repo(),
          service: FakeIdentity(),
        ),
      );
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('More & Settings'), findsOneWidget);
      await _tap(t, find.text('Payments & Verification'));
      expect(find.text('No fees added yet.'), findsOneWidget);

      await _open(
        t,
        AdminShell(
          session: staff,
          repository: _Repo(),
          service: FakeIdentity(),
        ),
      );
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('More & Account'), findsOneWidget);
      expect(find.text('Activity log'), findsNothing);
      expect(find.text('Academy setup'), findsNothing);
    });

    testWidgets('batch B screens fit at 2x text on 320 dp', (t) async {
      final _Repo repo = _Repo()
        ..auditList = <AuditEntry>[
          AuditEntry(
            action: 'guardian.linked',
            actorRole: 'admin',
            targetType: 'student',
            targetId: 'st-testchild3',
            at: DateTime.now(),
          ),
        ];
      for (final Widget page in <Widget>[
        const AcademySetupScreen(),
        const TeachingSetupScreen(),
        AdminNotificationsScreen(ctx: _ctx(repo)),
        ActivityLogScreen(ctx: _ctx(repo)),
        AdminShell(session: admin, repository: repo, service: FakeIdentity()),
      ]) {
        setViewport(t, logical: const Size(320, 1400));
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 1400),
              textScaler: TextScaler.linear(2),
            ),
            child: app(page),
          ),
        );
        await t.pumpAndSettle();
        if (page is AdminShell) {
          await t.tap(find.text('More').last);
          await t.pumpAndSettle();
        }
        expect(t.takeException(), isNull, reason: '${page.runtimeType}');
      }
    });
  });

  group('Stitch branch staff (bs-*)', () {
    const GuardianRecord two = GuardianRecord(
      id: 'g2',
      displayName: 'Testparent Two',
      phone: '+919800000102',
      status: 'active',
      studentIds: <String>['st-testchild3', 'st-elsewhere'],
      synthetic: true,
    );

    testWidgets('home scope note, no Academy Setup row', (t) async {
      await _open(
        t,
        AdminShell(
          session: staff,
          repository: _Repo(),
          service: FakeIdentity(),
        ),
      );
      expect(find.textContaining('Scoped to Gachibowli'), findsOneWidget);
      expect(find.text('Academy Setup'), findsNothing);
    });

    testWidgets('parent detail: branch header, hidden child count, no link', (
      t,
    ) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera]
        ..guardianList = const <GuardianRecord>[two];
      await _open(
        t,
        GuardianDetail(
          ctx: _ctx(repo, session: staff),
          guardianId: 'g2',
        ),
      );
      expect(find.text('GACHIBOWLI · PARENT'), findsOneWidget);
      expect(
        find.text('1 more child at another branch — not shown.'),
        findsOneWidget,
      );
      expect(find.text('Link Another Child'), findsNothing);
      expect(
        find.textContaining('handled by the academy admin'),
        findsOneWidget,
      );
    });

    testWidgets('enquiry detail tells staff who decides', (t) async {
      await _open(t, const EnquiryDetail(enquiry: _diya, staff: true));
      expect(find.textContaining('performed by Academy Admin'), findsOneWidget);
    });

    testWidgets('branch screens fit at 2x text on 320 dp', (t) async {
      final _Repo repo = _Repo()
        ..studentList = <StudentRecord>[_meera]
        ..guardianList = const <GuardianRecord>[two]
        ..enquiryList = <EnquiryRecord>[_diya];
      for (final Widget page in <Widget>[
        PeopleTab(ctx: _ctx(repo, session: staff)),
        StudentDetail(
          ctx: _ctx(repo, session: staff),
          studentId: 'st-testchild3',
        ),
        GuardianDetail(
          ctx: _ctx(repo, session: staff),
          guardianId: 'g2',
        ),
        AdminNotificationsScreen(ctx: _ctx(repo, session: staff)),
        const EnquiryDetail(enquiry: _diya, staff: true),
        AdminShell(session: staff, repository: repo, service: FakeIdentity()),
      ]) {
        setViewport(t, logical: const Size(320, 1400));
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 1400),
              textScaler: TextScaler.linear(2),
            ),
            child: app(page),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '${page.runtimeType}');
        if (page is AdminShell) {
          for (final String tab in <String>['Admissions', 'More']) {
            await t.tap(find.text(tab).last);
            await t.pumpAndSettle();
            expect(t.takeException(), isNull, reason: tab);
          }
        }
      }
    });
  });
}
