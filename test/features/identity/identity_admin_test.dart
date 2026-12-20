import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_people.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_shell.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_staff.dart';
import 'package:hemanthreddy/features/family/family_repository.dart' show Fee;
import 'package:hemanthreddy/features/guardian/presentation/guardian_home.dart';
import 'package:hemanthreddy/features/identity/data/identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/identity/presentation/session_gate.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/teacher/presentation/teacher_home.dart';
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
  @override
  Future<void> recheck() async => calls.add('recheck');
}

class FakeRepo implements AcademyRepository {
  List<StudentRecord> studentList = <StudentRecord>[];

  /// Drives the M06 banner in tests.
  final ValueNotifier<bool> saved = ValueNotifier<bool>(false);
  @override
  ValueListenable<bool> get showingSavedData => saved;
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
  List<GuardianLink> linkList = <GuardianLink>[];
  @override
  Stream<List<GuardianLink>> linksOfGuardian(String guardianId) => Stream.value(
    linkList.where((GuardianLink l) => l.guardianId == guardianId).toList(),
  );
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
  List<Fee> feeList = <Fee>[];
  @override
  Stream<List<Fee>> fees(ActiveSession s) => Stream.value(feeList);
  @override
  Future<void> createInvoice({
    required String studentId,
    required String period,
    required int amountPaise,
    required String dueDate,
    String? label,
  }) => _write('fee $studentId $period $amountPaise $dueDate $label', null);
  @override
  Future<void> recordDeskPayment(
    String invoiceId, {
    required String method,
    String? paidBy,
    String? upiRef,
  }) => _write('pay $invoiceId $method $paidBy $upiRef', null);
  @override
  Future<void> scheduleDemoVisit(
    String demoRequestId, {
    required String branchId,
    required String date,
    required String time,
  }) => _write('visit $demoRequestId $branchId $date $time', null);
  bool learner = false;
  @override
  Stream<bool> guardianIsLearner(String guardianId) => Stream.value(learner);
  @override
  Future<void> setGuardianLearner(String guardianId, {required bool learner}) =>
      _write('learner $guardianId $learner', null);
  @override
  Future<void> setDemoVisitStatus(String demoRequestId, String status) =>
      _write('visitStatus $demoRequestId $status', null);
  @override
  Future<void> undoPayment(String paymentId) =>
      _write('undoPay $paymentId', null);
  @override
  Future<void> decidePaymentClaim(
    String invoiceId, {
    required bool accept,
    String? reason,
  }) =>
      _write('claim $invoiceId ${accept ? 'accept' : 'reject'} $reason', null);
  List<MakeupRequest> makeupList = <MakeupRequest>[];
  @override
  Stream<List<MakeupRequest>> makeupRequests(ActiveSession s) =>
      Stream.value(makeupList);
  @override
  Future<void> decideMakeup(
    String requestId, {
    required bool confirm,
    String? note,
  }) => _write(
    'makeup $requestId ${confirm ? 'confirm' : 'decline'} $note',
    null,
  );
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
  }) => _write('invite $email $role', 'https://x.test/reset?oobCode=SECRET123');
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
      expect(find.text('Staff team'), findsOneWidget); // Home staff row
      identity.controller.add(staff);
      await tester.pumpAndSettle();
      expect(find.byType(AdminShell), findsOneWidget);
      expect(find.text('Staff team'), findsNothing);
      expect(find.text('Branch Desk'), findsOneWidget);
      expect(find.text('GACHIBOWLI · OPERATIONS'), findsOneWidget);
    });

    testWidgets('guardian sees only their linked children', (tester) async {
      repo.studentList = <StudentRecord>[
        const StudentRecord(
          id: 's1',
          firstName: 'Testchild One',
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
      expect(find.text('Testchild One Test'), findsOneWidget);
      expect(find.text('Other Child'), findsNothing);
      await tester.tap(find.text('Account').last);
      await tester.pumpAndSettle();
      expect(find.text('+91 98000 00101'), findsOneWidget);
      final Finder signOut = find.text('Sign out');
      await tester.scrollUntilVisible(
        signOut,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      expect(find.text('Sign Out of SaMaVeDa?'), findsOneWidget);
      expect(identity.calls, isNot(contains('signOut')));
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();
      expect(identity.calls, contains('signOut'));
    });

    for (final (Session s, String title, String action)
        in <(Session, String, String)>[
          (
            const UnapprovedSession('+919811111111'),
            'This account isn’t linked yet',
            'Sign out',
          ),
          (const DisabledSession(), 'Your Account Is Paused', 'Sign Out'),
          (const ExpiredSession(), 'Please Sign In Again', 'Sign In Again'),
        ]) {
      testWidgets('$title state offers a way out', (tester) async {
        await show(tester, s);
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text(action));
        expect(identity.calls, contains('signOut'));
      });
    }

    testWidgets('not linked (email account) keeps the plain card', (
      tester,
    ) async {
      await show(tester, const UnapprovedSession('name@academy.example'));
      expect(
        find.textContaining('name@academy.example is not registered'),
        findsOneWidget,
      );
    });

    testWidgets('teachers get the Teacher Home, students the Student Home', (
      tester,
    ) async {
      await show(tester, const ActiveSession(uid: 't', role: AppRole.teacher));
      expect(find.byType(TeacherHome), findsOneWidget);
      expect(find.textContaining('Pranam, '), findsOne);
      await show(tester, const ActiveSession(uid: 's', role: AppRole.student));
      expect(find.byType(StudentHome), findsOneWidget);
      expect(find.text('Quick Actions'), findsWidgets);
    });
  });

  group('Session loss', () {
    late FakeIdentity identity;
    setUp(() => identity = FakeIdentity());

    Future<void> signedInWithOpenPage(WidgetTester tester) async {
      setViewport(tester, logical: const Size(412, 2000));
      await tester.pumpWidget(
        app(
          SessionGate(
            service: identity,
            repository: FakeRepo(),
            guest: const Text('GUEST APP'),
          ),
        ),
      );
      identity.controller.add(admin);
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('STUDENT RECORD')),
            ),
          );
      await tester.pumpAndSettle();
      expect(find.text('STUDENT RECORD'), findsOneWidget);
    }

    testWidgets('sign-out closes pages opened while signed in', (tester) async {
      await signedInWithOpenPage(tester);
      identity.controller.add(const SignedOut());
      await tester.pumpAndSettle();
      expect(find.text('STUDENT RECORD'), findsNothing);
      expect(find.text('GUEST APP'), findsOneWidget);
      // Nothing left to go back to.
      expect(
        tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
        isFalse,
      );
    });

    testWidgets('disabled: closes open pages, Sign Out returns to the guest app', (
      tester,
    ) async {
      await signedInWithOpenPage(tester);
      identity.controller.add(const DisabledSession());
      await tester.pumpAndSettle();
      expect(find.text('STUDENT RECORD'), findsNothing);
      expect(find.text('Your Account Is Paused'), findsOneWidget);
      await tester.ensureVisible(find.text('Sign Out'));
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('GUEST APP'), findsOneWidget);
    });

    testWidgets('expired: Sign in again opens sign-in over the guest app', (
      tester,
    ) async {
      await signedInWithOpenPage(tester);
      identity.controller.add(const ExpiredSession());
      await tester.pumpAndSettle();
      expect(find.text('Please Sign In Again'), findsOneWidget);
      await tester.tap(find.text('Sign In Again'));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets('returning to the app re-checks an active session', (
      tester,
    ) async {
      await signedInWithOpenPage(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(identity.calls, contains('recheck'));
    });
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
        'Testchild One',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Last name'),
        'Test',
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Violin'));
      await tester.tap(find.text('Create student'));
      await tester.pumpAndSettle();
      expect(repo.calls, <String>[
        'student Testchild One Test gachibowli violin',
      ]);
    });

    for (final bool localTest in <bool>[false, true]) {
      testWidgets(
        localTest
            ? 'invite: local test build shows the set-password link'
            : 'invite: production never shows the link, says not sent',
        (tester) async {
          setViewport(tester, logical: const Size(412, 1600));
          final FakeRepo repo = FakeRepo();
          await tester.pumpWidget(
            app(
              Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => InviteStaffForm(
                        ctx: AdminContext(
                          session: admin,
                          repository: repo,
                          identity: FakeIdentity(),
                        ),
                        showTestLink: localTest,
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          );
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          // Figma A09 order: work email, then name.
          await tester.enterText(
            find.byType(TextFormField).at(0),
            'kavya@samaveda.test',
          );
          await tester.enterText(
            find.byType(TextFormField).at(1),
            'Testparent Eight',
          );
          await tester.tap(find.text('Kondapur'));
          await tester.tap(find.text('Save invitation'));
          await tester.pumpAndSettle();
          expect(repo.calls, contains('invite kavya@samaveda.test teacher'));
          if (localTest) {
            expect(find.text('Set-password link'), findsOneWidget);
          } else {
            expect(find.text('Invitation saved, not sent'), findsOneWidget);
            expect(
              find.textContaining('Email delivery is not set up'),
              findsOneWidget,
            );
            expect(find.text('Set-password link'), findsNothing);
            expect(find.text('Copy link'), findsNothing);
            expect(find.textContaining('oobCode'), findsNothing);
          }
        },
      );
    }

    test('invitation link is off by default outside emulator builds', () {
      // Tests run without BACKEND=emulator, like a production build.
      final InviteStaffForm form = InviteStaffForm(
        ctx: AdminContext(
          session: admin,
          repository: FakeRepo(),
          identity: FakeIdentity(),
        ),
      );
      expect(form.showTestLink, isFalse);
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
