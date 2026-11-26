import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_people.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/data/identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/identity/presentation/session_gate.dart';
import 'package:hemanthreddy/features/identity/presentation/sign_in_screens.dart';

import '../../helpers/test_app.dart';

class FakeIdentity implements IdentityService {
  final StreamController<Session> controller =
      StreamController<Session>.broadcast();
  final List<String> calls = <String>[];
  AuthFailure? failNext;

  Future<void> _maybeFail() async {
    final AuthFailure? f = failNext;
    failNext = null;
    if (f != null) throw f;
  }

  @override
  Stream<Session> sessions() => controller.stream;
  @override
  Future<String> sendCode(String e164) async {
    calls.add('send $e164');
    await _maybeFail();
    return 'vid';
  }

  @override
  Future<void> verifyCode(String id, String code) async {
    calls.add('verify $id $code');
    await _maybeFail();
  }

  @override
  Future<void> signInStaff(String email, String password) async {
    calls.add('staff $email');
    await _maybeFail();
  }

  @override
  Future<void> sendPasswordReset(String email) async =>
      calls.add('reset $email');
  @override
  Future<void> reauthenticate(String password) async =>
      calls.add('reauth $password');
  @override
  Future<void> signOut() async => calls.add('signOut');
}

class FakeRepo implements AcademyRepository {
  List<StudentRecord> studentList = <StudentRecord>[];
  final List<String> calls = <String>[];
  int reauthFailures = 0;

  Future<T> _write<T>(String call, T value) async {
    if (reauthFailures > 0) {
      reauthFailures--;
      throw const AcademyFailure(
        'reauth-required',
        code: 'failed-precondition',
      );
    }
    calls.add(call);
    return value;
  }

  @override
  Stream<List<StudentRecord>> students(ActiveSession s) =>
      Stream.value(studentList);
  @override
  Stream<List<StudentRecord>> childrenOf(String guardianId) => Stream.value(
    studentList
        .where((StudentRecord s) => s.guardianIds.contains(guardianId))
        .toList(),
  );
  @override
  Stream<List<GuardianRecord>> guardians(ActiveSession s) =>
      Stream.value(const <GuardianRecord>[]);
  @override
  Stream<List<GuardianLink>> linksForStudent(ActiveSession s, String id) =>
      Stream.value(const <GuardianLink>[]);
  @override
  Stream<List<AdmissionRecord>> admissions(ActiveSession s) =>
      Stream.value(const <AdmissionRecord>[]);
  @override
  Stream<List<EnquiryRecord>> enquiries(ActiveSession s) =>
      Stream.value(const <EnquiryRecord>[]);
  @override
  Stream<List<StaffRecord>> staff() => Stream.value(const <StaffRecord>[]);
  @override
  Stream<List<AuditEntry>> audit() => Stream.value(const <AuditEntry>[]);
  @override
  Future<String> createStudent({
    required String firstName,
    required String lastName,
    required String branchId,
    required List<String> courseIds,
  }) => _write(
    'student $firstName $lastName $branchId ${courseIds.join(',')}',
    's1',
  );
  @override
  Future<String> createGuardian({
    required String displayName,
    required String phoneE164,
    String? email,
  }) => _write('guardian $displayName $phoneE164 ${email ?? '-'}', 'g1');
  @override
  Future<void> linkGuardian(String s, String g, String r) =>
      _write('link $s $g $r', null);
  @override
  Future<void> unlinkGuardian(String s, String g) =>
      _write('unlink $s $g', null);
  @override
  Future<String> createAdmission({
    required String courseId,
    required String branchId,
    String? studentId,
    String? demoRequestId,
  }) => _write('admission', 'a1');
  @override
  Future<void> moveAdmission(
    String id,
    AdmissionStatus status, {
    String? note,
    String? studentId,
  }) => _write('move $id ${status.wire}', null);
  @override
  Future<String?> inviteStaff({
    required String email,
    required String displayName,
    required String role,
    required List<String> branchIds,
  }) => _write('invite $email $role', null);
  @override
  Future<void> setDisabled(String uid, {required bool disabled}) =>
      _write('disable $uid', null);
}

Widget app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

const ActiveSession admin = ActiveSession(
  uid: 'a',
  role: AppRole.admin,
  label: 'owner@samaveda.test',
);
const ActiveSession staff = ActiveSession(
  uid: 's',
  role: AppRole.staff,
  label: 'staff@samaveda.test',
  branches: <String>['gachibowli'],
);

void main() {
  group('Session gate', () {
    late FakeIdentity identity;
    late FakeRepo repo;
    setUp(() {
      identity = FakeIdentity();
      repo = FakeRepo();
    });

    Future<void> show(WidgetTester tester, Session s) async {
      setViewport(tester, logical: const Size(412, 2000));
      await tester.pumpWidget(
        app(
          SessionGate(
            service: identity,
            repository: repo,
            guest: const Text('GUEST APP'),
          ),
        ),
      );
      identity.controller.add(s);
      await tester.pumpAndSettle();
    }

    testWidgets('signed out shows the Guest app', (tester) async {
      await show(tester, const SignedOut());
      expect(find.text('GUEST APP'), findsOneWidget);
    });

    testWidgets('admin and branch staff get the admin area; only admins '
        'see Staff', (tester) async {
      await show(tester, admin);
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.text('Staff'), findsOneWidget);
      identity.controller.add(staff);
      await tester.pumpAndSettle();
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.text('Staff'), findsNothing);
      expect(find.textContaining('Branch staff · Gachibowli'), findsOneWidget);
    });

    testWidgets('guardian sees only their linked children', (tester) async {
      repo.studentList = <StudentRecord>[
        const StudentRecord(
          id: 's1',
          firstName: 'Asha',
          lastName: 'Test',
          branchId: 'gachibowli',
          courseIds: <String>['vocal'],
          guardianIds: <String>['g1'],
        ),
        const StudentRecord(
          id: 's2',
          firstName: 'Other',
          lastName: 'Child',
          branchId: 'miyapur',
          guardianIds: <String>['g9'],
        ),
      ];
      await show(
        tester,
        const ActiveSession(
          uid: 'p',
          role: AppRole.guardian,
          guardianId: 'g1',
          label: '+919800000101',
        ),
      );
      expect(find.byType(GuardianHome), findsOneWidget);
      expect(find.text('Asha Test'), findsOneWidget);
      expect(find.text('Other Child'), findsNothing);
      await tester.tap(find.text('Sign out'));
      expect(identity.calls, contains('signOut'));
    });

    for (final (Session s, String title) in <(Session, String)>[
      (
        const UnapprovedSession('+919811111111'),
        "This account isn't linked yet",
      ),
      (const DisabledSession(), 'Account disabled'),
      (const ExpiredSession(), 'Session expired'),
      (
        const ActiveSession(uid: 't', role: AppRole.teacher),
        'Welcome to SaMaVeDa',
      ),
    ]) {
      testWidgets('$title state offers a way out', (tester) async {
        await show(tester, s);
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.byType(OutlinedButton));
        expect(identity.calls, contains('signOut'));
      });
    }
  });

  group('Sign-in', () {
    testWidgets('phone: validates, sends +91 number, verifies 6-digit code', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      final FakeIdentity identity = FakeIdentity();
      await tester.pumpWidget(app(PhoneSignInScreen(service: identity)));
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
      expect(identity.calls, isEmpty);

      await tester.enterText(find.byType(TextFormField), '98480 12345');
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();
      expect(identity.calls, <String>['send +919848012345']);
      expect(find.text('One-time code'), findsOneWidget);
      expect(find.textContaining('Resend in'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '12');
      await tester.tap(find.text('Verify and sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the 6-digit code'), findsOneWidget);

      identity.failNext = const AuthFailure(
        "That code isn't right. Check it and try again.",
      );
      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.tap(find.text('Verify and sign in'));
      await tester.pumpAndSettle();
      expect(
        find.text("That code isn't right. Check it and try again."),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 31));
    });

    testWidgets('staff: validates, shows server error, sends reset', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      final FakeIdentity identity = FakeIdentity();
      await tester.pumpWidget(app(StaffSignInScreen(service: identity)));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Work email'),
        'teacher@samaveda.test',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'wrong',
      );
      identity.failNext = AuthFailure(authMessage('invalid-credential'));
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Email or password is incorrect.'), findsOneWidget);

      await tester.tap(find.text('Set or reset your password'));
      await tester.pumpAndSettle();
      expect(identity.calls.last, 'reset teacher@samaveda.test');
      expect(find.textContaining('If an account exists'), findsOneWidget);
    });

    test('auth errors never reveal whether an account exists', () {
      for (final String c in <String>[
        'user-not-found',
        'wrong-password',
        'invalid-credential',
      ]) {
        expect(authMessage(c), 'Email or password is incorrect.');
      }
    });
  });

  group('Admin forms and privileged actions', () {
    testWidgets('student form validates and creates a branch-scoped record', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 1600));
      final FakeRepo repo = FakeRepo();
      await tester.pumpWidget(
        app(
          StudentForm(
            ctx: AdminContext(
              session: staff,
              repository: repo,
              identity: FakeIdentity(),
            ),
          ),
        ),
      );
      expect(
        find.text('Kondapur'),
        findsNothing,
        reason: 'staff see only their branches',
      );
      await tester.tap(find.text('Create student'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a first name'), findsOneWidget);
      expect(find.text('Choose at least one course'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'First name'),
        'Asha',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Last name'),
        'Test',
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Violin'));
      await tester.tap(find.text('Create student'));
      await tester.pumpAndSettle();
      expect(repo.calls, <String>['student Asha Test gachibowli violin']);
    });

    testWidgets('guardian form normalises the mobile number', (tester) async {
      setViewport(tester, logical: const Size(412, 1400));
      final FakeRepo repo = FakeRepo();
      await tester.pumpWidget(
        app(
          GuardianForm(
            ctx: AdminContext(
              session: admin,
              repository: repo,
              identity: FakeIdentity(),
            ),
          ),
        ),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Parent One',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile number'),
        '98000 00101',
      );
      await tester.tap(find.text('Add guardian'));
      await tester.pumpAndSettle();
      expect(repo.calls, <String>['guardian Parent One +919800000101 -']);
    });

    testWidgets('fresh sign-in required: asks for password, retries once', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 1400));
      final FakeRepo repo = FakeRepo()..reauthFailures = 1;
      final FakeIdentity identity = FakeIdentity();
      await tester.pumpWidget(
        app(
          GuardianForm(
            ctx: AdminContext(
              session: admin,
              repository: repo,
              identity: identity,
            ),
          ),
        ),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full name'),
        'Parent One',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile number'),
        '9800000101',
      );
      await tester.tap(find.text('Add guardian'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm it’s you'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'secret',
      );
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(identity.calls, <String>['reauth secret']);
      expect(repo.calls, hasLength(1));
    });
  });

  group('Admission rules mirror the server', () {
    test('allowed next steps', () {
      expect(AdmissionStatus.enquiry.next, <AdmissionStatus>[
        AdmissionStatus.demoScheduled,
        AdmissionStatus.applied,
        AdmissionStatus.closed,
      ]);
      expect(AdmissionStatus.applied.next, contains(AdmissionStatus.admitted));
      expect(AdmissionStatus.admitted.next, isEmpty);
      expect(
        AdmissionStatus.parse('demo_scheduled'),
        AdmissionStatus.demoScheduled,
      );
      expect(AdmissionStatus.demoScheduled.wire, 'demo_scheduled');
    });

    test('server refusal codes map to friendly text', () {
      expect(const AcademyFailure('reauth-required').needsReauth, isTrue);
    });
  });
}
