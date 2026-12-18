import 'dart:async';

import '../../core/preview/preview_mode.dart';

import '../identity/data/identity_service.dart';
import '../identity/domain/session.dart' as id;
import 'entry_contract.dart';

/// [AuthPort] on top of the app's [IdentityService]. The role always comes
/// from the backend session (ID-token claims), never from what was tapped.
class AppAuthPort implements AuthPort {
  AppAuthPort(this.service);

  final SharedSessionService service;
  String? _verificationId;

  // ponytail: fixed wait for the backend to settle the session after a
  // successful sign-in (includes claimGuardianAccess). Raise if real
  // devices on slow networks time out.
  static const Duration resolveTimeout = Duration(seconds: 30);

  @override
  Future<AuthOutcome> sendPhoneCode(String nationalNumber) async {
    if (!PreviewMode.openLogin && !isValidMobile(nationalNumber)) {
      return const AuthFailure(AuthFailureKind.invalidNumber);
    }
    _verificationId = null;
    // Android may verify the number itself and sign in without a code.
    return Future.any(<Future<AuthOutcome>>[
      service.sendCode('+91$nationalNumber').then<AuthOutcome>((String v) {
        _verificationId = v;
        return const AuthCodeSent();
      }, onError: (Object e) => _mapError(e)),
      _nextOutcome(),
    ]);
  }

  @override
  Future<AuthOutcome> verifyPhoneCode(String code) {
    final String? v = _verificationId;
    if (v == null) {
      return Future<AuthOutcome>.value(
        const AuthFailure(AuthFailureKind.codeExpired),
      );
    }
    return _signIn(() => service.verifyCode(v, code));
  }

  @override
  Future<AuthOutcome> signInWithEmail(String email, String password) =>
      _signIn(() => service.signInStaff(email.trim(), password));

  @override
  Future<AuthOutcome> requestPasswordReset(String email) async {
    try {
      await service.sendPasswordReset(email.trim());
      return const AuthResetRequested();
    } on id.AuthFailure catch (e) {
      // Same answer whether or not the address exists.
      if (e.code == 'user-not-found') return const AuthResetRequested();
      return AuthFailure(failureKind(e.code), e.code);
    }
  }

  @override
  Future<void> signOut() {
    _verificationId = null;
    return service.signOut();
  }

  Future<AuthOutcome> _signIn(Future<void> Function() action) async {
    final Future<AuthOutcome> outcome = _nextOutcome(); // listen first
    try {
      await action();
    } on Object catch (e) {
      outcome.ignore();
      return _mapError(e);
    }
    return outcome;
  }

  /// The next settled session after a sign-in call.
  Future<AuthOutcome> _nextOutcome() => service.changes
      .where((id.Session s) => s is! id.SessionLoading && s is! id.SignedOut)
      .first
      .timeout(resolveTimeout)
      .then<AuthOutcome>(
        (id.Session s) => switch (s) {
          id.ActiveSession(:final id.AppRole role) => AuthSignedIn(
            svRole(role),
          ),
          id.UnapprovedSession() => const AuthFailure(
            AuthFailureKind.notLinked,
            'not-linked',
          ),
          id.DisabledSession() => const AuthFailure(
            AuthFailureKind.disabled,
            'disabled',
          ),
          _ => AuthFailure(AuthFailureKind.unknown, '${s.runtimeType}'),
        },
        // The session never settled: usually Firestore or Functions on the
        // emulator host are unreachable even though Auth answered.
        onError: (Object e) => AuthFailure(
          AuthFailureKind.unknown,
          e is TimeoutException ? 'timeout' : '${e.runtimeType}',
        ),
      );

  static AuthOutcome _mapError(Object e) {
    final String? code = e is id.AuthFailure ? e.code : null;
    return AuthFailure(failureKind(code), code ?? '${e.runtimeType}');
  }
}

SvRole svRole(id.AppRole role) => switch (role) {
  id.AppRole.admin || id.AppRole.staff => SvRole.admin,
  id.AppRole.teacher => SvRole.teacher,
  id.AppRole.guardian => SvRole.parent,
  id.AppRole.student => SvRole.student,
};

AuthFailureKind failureKind(String? code) => switch (code) {
  'invalid-phone-number' => AuthFailureKind.invalidNumber,
  'invalid-verification-code' => AuthFailureKind.wrongCode,
  'session-expired' || 'code-expired' => AuthFailureKind.codeExpired,
  'too-many-requests' => AuthFailureKind.tooManyAttempts,
  'wrong-password' ||
  'invalid-credential' ||
  'user-not-found' ||
  'INVALID_LOGIN_CREDENTIALS' => AuthFailureKind.invalidCredentials,
  'user-disabled' => AuthFailureKind.disabled,
  'network-request-failed' => AuthFailureKind.offline,
  _ => AuthFailureKind.unknown,
};

/// One backend session subscription shared by the gate and the adapter,
/// so sign-in side effects (claimGuardianAccess, audit entries) run once.
class SharedSessionService implements IdentityService {
  SharedSessionService(this._inner);

  final IdentityService _inner;
  id.Session? _last;

  /// Every session from now on (no replay).
  late final Stream<id.Session> changes = _inner
      .sessions()
      .map((id.Session s) => _last = s)
      .asBroadcastStream();

  /// The latest session, then every change.
  @override
  Stream<id.Session> sessions() async* {
    final id.Session? last = _last;
    if (last != null) yield last;
    yield* changes;
  }

  @override
  Future<String> sendCode(String e164) => _inner.sendCode(e164);
  @override
  Future<void> verifyCode(String verificationId, String code) =>
      _inner.verifyCode(verificationId, code);
  @override
  Future<void> signInStaff(String email, String password) =>
      _inner.signInStaff(email, password);
  @override
  Future<void> sendPasswordReset(String email) =>
      _inner.sendPasswordReset(email);
  @override
  Future<void> reauthenticate(String password) =>
      _inner.reauthenticate(password);
  @override
  Future<void> signOut() => _inner.signOut();
  @override
  Future<void> recheck() => _inner.recheck();
}
