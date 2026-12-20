import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/preview/preview_mode.dart';
import '../domain/session.dart';
import 'identity_service.dart';

/// Local preview sign-in (see `PreviewMode`). Accepts any non-empty
/// identifier and code/password, makes no network request, creates no
/// account and grants no server-side role: the session exists only in this
/// app process. Separate from [FirebaseIdentityService], which is unchanged.
class PreviewIdentityService implements IdentityService {
  PreviewIdentityService({
    AppRole initialRole = AppRole.guardian,
    bool startSignedIn = false,
    String? startStudentId,
  }) : role = ValueNotifier<AppRole>(initialRole) {
    // Device review without touch input: open straight into a role.
    if (startSignedIn) {
      _current = _sessionFor('Preview', studentId: startStudentId);
    }
  }

  /// `--dart-define=PREVIEW_ROLE=teacher` (with `PREVIEW_AUTH=true`) starts
  /// preview already signed in as that role; anything else stays signed out.
  static AppRole? startRole(String name) {
    if (name.startsWith('student-')) return AppRole.student;
    for (final AppRole r in AppRole.values) {
      if (r.name == name) return r;
    }
    return null;
  }

  /// The two predefined Student preview accounts (D71): identifier,
  /// password and the `studentId` that selects the Student experience.
  /// Debug preview only — this class is unreachable in release builds.
  static const Map<String, (String, String)> studentAccounts =
      <String, (String, String)>{
        'fresh.student@samaveda.test': ('Fresh@123', freshStudentId),
        'existing.student@samaveda.test': (
          'Existing@123',
          establishedStudentId,
        ),
      };
  static const String freshStudentId = 'preview-fresh';
  static const String establishedStudentId = 'preview-established';

  /// The role the next preview sign-in uses (chosen on the sign-in screen).
  final ValueNotifier<AppRole> role;

  static const String guardianId = 'preview-guardian';

  final StreamController<Session> _sessions =
      StreamController<Session>.broadcast();
  Session _current = const SignedOut();

  void _emit(Session s) {
    _current = s;
    _sessions.add(s);
  }

  /// The current session, then every change. Subscribes synchronously on
  /// listen so no change emitted right after listening is lost.
  @override
  Stream<Session> sessions() =>
      Stream<Session>.multi((MultiStreamController<Session> c) {
        c.add(_current);
        final StreamSubscription<Session> sub = _sessions.stream.listen(c.add);
        c.onCancel = sub.cancel;
      });

  static void _require(String value, String what) {
    if (PreviewMode.openLogin) return;
    if (value.trim().isEmpty) {
      throw AuthFailure('Enter any $what to continue the preview.');
    }
  }

  ActiveSession _sessionFor(String label, {String? studentId}) {
    final AppRole r = PreviewMode.openLogin
        ? AppRole.parse(PreviewMode.openRole) ?? role.value
        : role.value;
    return ActiveSession(
      uid: 'preview-${r.name}',
      role: r,
      label: '$label (preview)',
      branches: switch (r) {
        AppRole.staff || AppRole.teacher => const <String>['gachibowli'],
        _ => const <String>[],
      },
      guardianId: r == AppRole.guardian ? guardianId : null,
      studentId: r == AppRole.student
          ? studentId ?? establishedStudentId
          : null,
    );
  }

  @override
  Future<String> sendCode(String identifier) async {
    _require(identifier, 'mobile number');
    return 'preview:$identifier';
  }

  @override
  Future<void> verifyCode(String verificationId, String code) async {
    _require(code, 'code');
    final String who = verificationId.replaceFirst('preview:', '');
    _emit(_sessionFor(who.isEmpty ? 'Open login' : who));
  }

  @override
  Future<void> signInStaff(String email, String password) async {
    _require(email, 'email');
    _require(password, 'password');
    final String id = email.trim().toLowerCase();
    final (String, String)? student = studentAccounts[id];
    if (PreviewMode.openLogin) {
      // Any email or password; "staff…" opens Branch Staff from Teacher.
      if (PreviewMode.openRole == 'teacher' && id.startsWith('staff')) {
        PreviewMode.openRole = 'staff';
      }
      _emit(
        _sessionFor(id.isEmpty ? 'Open login' : id, studentId: student?.$2),
      );
      return;
    }
    if (student != null) {
      if (password != student.$1) {
        throw const AuthFailure('Incorrect preview password for this account.');
      }
      role.value = AppRole.student;
      _emit(_sessionFor(id, studentId: student.$2));
      return;
    }
    _emit(_sessionFor(email.trim()));
  }

  /// Preview-only sign-in for roles with no public sign-in form (Student).
  void signInAs(String label) => _emit(_sessionFor(label));

  @override
  Future<void> sendPasswordReset(String email) async => throw const AuthFailure(
    'Password reset is not available in preview mode.',
  );

  @override
  Future<void> reauthenticate(String password) async =>
      _require(password, 'password');

  @override
  Future<void> signOut() async => _emit(const SignedOut());

  @override
  Future<void> recheck() async {}
}
