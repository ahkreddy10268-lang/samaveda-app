import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/preview/preview_mode.dart';
import 'package:hemanthreddy/features/admin/data/academy_records.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/admin/data/preview_academy_repository.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';
import 'package:hemanthreddy/features/identity/presentation/sign_in_screens.dart';
import 'package:hemanthreddy/features/student/presentation/student_home.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';

import '../../helpers/test_app.dart';
import 'identity_admin_test.dart' show FakeIdentity, app;

// None of these tests initialise Firebase: any Firebase access from the
// preview classes would throw "No Firebase App has been created".
void main() {
  group('Preview mode gate (fails closed)', () {
    test('on only for a debug build with PREVIEW_AUTH=true', () {
      expect(PreviewMode.resolve(isDebug: true, flag: 'true'), isTrue);
    });

    test('off in release/profile even with the flag', () {
      expect(PreviewMode.resolve(isDebug: false, flag: 'true'), isFalse);
    });

    test('off when the flag is missing or not exactly "true"', () {
      for (final String flag in <String>[
        '',
        'TRUE',
        'True',
        '1',
        'yes',
        ' true',
      ]) {
        expect(
          PreviewMode.resolve(isDebug: true, flag: flag),
          isFalse,
          reason: flag,
        );
      }
    });

    test('off in this build (no PREVIEW_AUTH define)', () {
      expect(PreviewMode.enabled, isFalse);
    });

    test('preview together with a backend is rejected, not guessed', () {
      expect(
        () => PreviewMode.checkCompatible(preview: true, backendEnabled: true),
        throwsStateError,
      );
      PreviewMode.checkCompatible(preview: true, backendEnabled: false);
      PreviewMode.checkCompatible(preview: false, backendEnabled: true);
    });
  });

  group('Preview identity', () {
    test('any non-empty identifier and code sign in, locally', () async {
      final PreviewIdentityService s = PreviewIdentityService();
      final List<Session> seen = <Session>[];
      final sub = s.sessions().listen(seen.add);
      final String id = await s.sendCode('x');
      await s.verifyCode(id, 'y');
      await Future<void>.delayed(Duration.zero);
      final ActiveSession a = seen.whereType<ActiveSession>().single;
      expect(a.role, AppRole.guardian);
      expect(a.uid, startsWith('preview-'));
      expect(a.label, contains('(preview)'));
      await sub.cancel();
    });

    test('PREVIEW_ROLE starts signed in as that role, locally', () async {
      expect(PreviewIdentityService.startRole('teacher'), AppRole.teacher);
      expect(PreviewIdentityService.startRole('Teacher'), isNull);
      expect(PreviewIdentityService.startRole(''), isNull);
      final PreviewIdentityService s = PreviewIdentityService(
        initialRole: AppRole.admin,
        startSignedIn: true,
      );
      final Session first = await s.sessions().first;
      expect((first as ActiveSession).role, AppRole.admin);
      expect(first.uid, startsWith('preview-'));
    });

    test('empty input is refused', () async {
      final PreviewIdentityService s = PreviewIdentityService();
      expect(() => s.sendCode('  '), throwsA(isA<AuthFailure>()));
      expect(() => s.signInStaff('a', ''), throwsA(isA<AuthFailure>()));
    });

    test('staff sign-in uses the locally chosen role', () async {
      final PreviewIdentityService s = PreviewIdentityService()
        ..role.value = AppRole.teacher;
      final Future<Session> next = s.sessions().firstWhere(
        (Session x) => x is ActiveSession,
      );
      await s.signInStaff('anything', 'anything');
      expect((await next as ActiveSession).role, AppRole.teacher);
    });
  });

  group('Preview repository cannot perform privileged operations', () {
    const PreviewAcademyRepository repo = PreviewAcademyRepository();
    const ActiveSession admin = ActiveSession(uid: 'p', role: AppRole.admin);

    test('every write is refused with preview-read-only', () async {
      final List<Future<Object?>> writes = <Future<Object?>>[
        repo.createStudent(
          firstName: 'a',
          lastName: 'b',
          branchId: 'gachibowli',
          courseIds: const <String>['vocal'],
        ),
        repo.createGuardian(displayName: 'a', phoneE164: '+910000000000'),
        repo.linkGuardian('s', 'g', 'mother'),
        repo.unlinkGuardian('s', 'g'),
        repo.createAdmission(courseId: 'vocal', branchId: 'gachibowli'),
        repo.moveAdmission('a', AdmissionStatus.applied),
        repo.inviteStaff(
          email: 'a@b.c',
          displayName: 'a',
          role: 'teacher',
          branchIds: const <String>['kondapur'],
        ),
        repo.setDisabled('u', disabled: true),
      ];
      for (final Future<Object?> w in writes) {
        await expectLater(
          w,
          throwsA(
            isA<AcademyFailure>().having(
              (AcademyFailure f) => f.code,
              'code',
              'preview-read-only',
            ),
          ),
        );
      }
    });

    test('reads are synthetic and branch-scoped', () async {
      expect(
        (await repo.students(admin).first).every(
          (StudentRecord s) => s.synthetic,
        ),
        isTrue,
      );
      const ActiveSession staff = ActiveSession(
        uid: 's',
        role: AppRole.staff,
        branches: <String>['miyapur'],
      );
      expect(
        (await repo.students(staff).first).map((StudentRecord s) => s.branchId),
        everyElement('miyapur'),
      );
    });
  });

  group('Sign-in screens', () {
    testWidgets('preview: choosing a role sets it; any text signs in', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      final PreviewIdentityService s = PreviewIdentityService();
      await tester.pumpWidget(app(SignInScreen(service: s)));
      expect(find.textContaining('Preview mode'), findsOneWidget);

      await tester.tap(find.text('Admin or owner'));
      await tester.pumpAndSettle();
      expect(s.role.value, AppRole.admin);
      expect(find.text('Admin sign-in'), findsOneWidget);
      final Finder fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'not an email');
      await tester.enterText(fields.at(1), 'x');
      final List<Session> seen = <Session>[];
      final sub = s.sessions().listen(seen.add);
      await tester.tap(find.text('Sign in to preview'));
      await tester.pumpAndSettle();
      expect(seen.whereType<ActiveSession>().single.role, AppRole.admin);
      // Not awaited: awaiting a subscription's cancel hangs inside
      // testWidgets' fake-async zone (verified by bisecting).
      unawaited(sub.cancel());
    });

    testWidgets('preview: Student entry opens the Student sign-in form', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      final PreviewIdentityService s = PreviewIdentityService();
      await tester.pumpWidget(app(SignInScreen(service: s)));
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();
      expect(find.text(StudentAccessScreen.pendingTitle), findsOneWidget);
      await tester.tap(find.text('Student preview sign-in'));
      await tester.pumpAndSettle();
      expect(find.text('Student sign-in'), findsOneWidget);
      final Finder fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'fresh.student@samaveda.test');
      await tester.enterText(fields.at(1), 'Fresh@123');
      final List<Session> seen = <Session>[];
      final sub = s.sessions().listen(seen.add);
      await tester.tap(find.text('Sign in to preview'));
      await tester.pumpAndSettle();
      final ActiveSession a = seen.whereType<ActiveSession>().single;
      expect(a.role, AppRole.student);
      expect(a.studentId, PreviewIdentityService.freshStudentId);
      unawaited(sub.cancel());
    });

    testWidgets('real sign-in shows no preview controls', (tester) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(app(SignInScreen(service: FakeIdentity())));
      expect(find.textContaining('Preview mode'), findsNothing);
      await tester.tap(find.text('Teacher or guru'));
      await tester.pumpAndSettle();
      expect(find.text('Teacher sign-in'), findsOneWidget);
      expect(find.text('Sign in to preview'), findsNothing);
      await tester.enterText(find.byType(TextFormField).at(0), 'not an email');
      await tester.enterText(find.byType(TextFormField).at(1), 'x');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('real Student entry is a pending state, never a sign-up', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      await tester.pumpWidget(app(SignInScreen(service: FakeIdentity())));
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();
      expect(find.text(StudentAccessScreen.pendingTitle), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Preview as a student'), findsNothing);
      expect(find.text('Sign in as a parent'), findsOneWidget);
    });
  });

  group('Student preview accounts (D71)', () {
    Future<ActiveSession> signIn(String id, String pw) async {
      final PreviewIdentityService s = PreviewIdentityService();
      final Future<Session> next = s.sessions().firstWhere(
        (Session x) => x is ActiveSession,
      );
      await s.signInStaff(id, pw);
      return await next as ActiveSession;
    }

    test('fresh credentials open the Fresh Student experience', () async {
      final ActiveSession a = await signIn(
        'fresh.student@samaveda.test',
        'Fresh@123',
      );
      expect(a.role, AppRole.student);
      expect(
        StudentHome.dataFor(a, preview: true).experience,
        StudentExperience.fresh,
      );
    });

    test(
      'existing credentials open the Established Student experience',
      () async {
        final ActiveSession a = await signIn(
          'existing.student@samaveda.test',
          'Existing@123',
        );
        expect(a.role, AppRole.student);
        expect(
          StudentHome.dataFor(a, preview: true).experience,
          StudentExperience.established,
        );
      },
    );

    test(
      'wrong password is rejected; identifiers are case-insensitive',
      () async {
        final PreviewIdentityService s = PreviewIdentityService();
        await expectLater(
          s.signInStaff('fresh.student@samaveda.test', 'wrong'),
          throwsA(isA<AuthFailure>()),
        );
        final ActiveSession a = await signIn(
          'Existing.Student@SaMaVeDa.test',
          'Existing@123',
        );
        expect(a.studentId, PreviewIdentityService.establishedStudentId);
      },
    );

    test('outside debug preview neither credential works', () {
      // Release/profile builds: preview mode is a compile-time false, so the
      // preview service is never constructed and Firebase handles sign-in.
      expect(PreviewMode.resolve(isDebug: false, flag: 'true'), isFalse);
      // A real (non-preview) session never gets synthetic data.
      const ActiveSession real = ActiveSession(
        uid: 'u',
        role: AppRole.student,
        studentId: PreviewIdentityService.freshStudentId,
      );
      final StudentData d = StudentHome.dataFor(real, preview: false);
      expect(d.synthetic, isFalse);
      expect(d.experience, StudentExperience.real);
    });
  });
}
