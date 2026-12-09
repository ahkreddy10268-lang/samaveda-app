import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/entry/app_auth_port.dart';
import 'package:hemanthreddy/features/entry/entry_contract.dart';
import 'package:hemanthreddy/features/identity/data/identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart' as id;

/// Identity service whose results the test controls. Sessions are emitted
/// by the test (the "backend"), never derived from what was tapped.
class _Fake implements IdentityService {
  final StreamController<id.Session> backend =
      StreamController<id.Session>.broadcast();
  int sessionListens = 0;
  String? sentTo;
  String? failCode;
  bool failCodeOnVerify = false;

  /// What the backend decides after a successful sign-in call.
  id.Session? after;
  Completer<String>? pendingSend;

  @override
  Stream<id.Session> sessions() {
    sessionListens++;
    return backend.stream;
  }

  void _maybeFail() {
    final String? code = failCode;
    if (code != null) throw id.AuthFailure('x', code: code);
  }

  void _settle() {
    final id.Session? s = after;
    if (s != null) scheduleMicrotask(() => backend.add(s));
  }

  @override
  Future<String> sendCode(String e164) async {
    sentTo = e164;
    if (!failCodeOnVerify) _maybeFail();
    final Completer<String>? p = pendingSend;
    if (p != null) return p.future;
    return 'vid';
  }

  @override
  Future<void> verifyCode(String verificationId, String code) async {
    _maybeFail();
    _settle();
  }

  @override
  Future<void> signInStaff(String email, String password) async {
    _maybeFail();
    _settle();
  }

  @override
  Future<void> sendPasswordReset(String email) async => _maybeFail();
  @override
  Future<void> reauthenticate(String password) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<void> recheck() async {}
}

void main() {
  late _Fake fake;
  late AppAuthPort port;

  setUp(() {
    fake = _Fake();
    port = AppAuthPort(SharedSessionService(fake));
  });

  AuthFailureKind kindOf(AuthOutcome o) => (o as AuthFailure).kind;

  test('invalid number fails without calling the service', () async {
    final AuthOutcome o = await port.sendPhoneCode('12345');
    expect(kindOf(o), AuthFailureKind.invalidNumber);
    expect(fake.sentTo, isNull);
  });

  test('sends to +91 and reports code sent', () async {
    expect(await port.sendPhoneCode('9800000101'), isA<AuthCodeSent>());
    expect(fake.sentTo, '+919800000101');
  });

  test('Android auto-verify: signed in while the send is pending', () async {
    fake.pendingSend = Completer<String>();
    final Future<AuthOutcome> o = port.sendPhoneCode('9800000101');
    await Future<void>.delayed(Duration.zero);
    fake.backend.add(const id.SessionLoading());
    fake.backend.add(
      const id.ActiveSession(uid: 'u', role: id.AppRole.guardian),
    );
    expect(((await o) as AuthSignedIn).role, SvRole.parent);
  });

  test('right code: role comes from the backend session', () async {
    await port.sendPhoneCode('9800000101');
    fake.after = const id.ActiveSession(uid: 'u', role: id.AppRole.teacher);
    expect(
      ((await port.verifyPhoneCode('123456')) as AuthSignedIn).role,
      SvRole.teacher,
    );
  });

  test('verify before any code was sent → code expired', () async {
    expect(
      kindOf(await port.verifyPhoneCode('123456')),
      AuthFailureKind.codeExpired,
    );
  });

  test('signed in but not linked', () async {
    await port.sendPhoneCode('9800000101');
    fake.after = const id.UnapprovedSession('+919800000101');
    expect(
      kindOf(await port.verifyPhoneCode('123456')),
      AuthFailureKind.notLinked,
    );
  });

  test('disabled account', () async {
    fake.after = const id.DisabledSession();
    expect(
      kindOf(await port.signInWithEmail('a@b.co', 'pw')),
      AuthFailureKind.disabled,
    );
  });

  test('error codes map to failure kinds', () async {
    const Map<String, AuthFailureKind> cases = <String, AuthFailureKind>{
      'invalid-verification-code': AuthFailureKind.wrongCode,
      'session-expired': AuthFailureKind.codeExpired,
      'too-many-requests': AuthFailureKind.tooManyAttempts,
      'user-disabled': AuthFailureKind.disabled,
      'network-request-failed': AuthFailureKind.offline,
      'something-else': AuthFailureKind.unknown,
    };
    await port.sendPhoneCode('9800000101');
    fake.failCodeOnVerify = true;
    for (final MapEntry<String, AuthFailureKind> c in cases.entries) {
      fake.failCode = c.key;
      expect(
        kindOf(await port.verifyPhoneCode('123456')),
        c.value,
        reason: c.key,
      );
    }
  });

  test('failures keep the backend error code (shown in test mode)', () async {
    String? codeOf(AuthOutcome o) => (o as AuthFailure).code;
    await port.sendPhoneCode('9800000101');
    fake.failCodeOnVerify = true;
    fake.failCode = 'network-request-failed';
    expect(codeOf(await port.verifyPhoneCode('1')), 'network-request-failed');
    fake.failCode = 'invalid-verification-code';
    expect(
      codeOf(await port.verifyPhoneCode('1')),
      'invalid-verification-code',
    );
    fake
      ..failCode = null
      ..after = const id.UnapprovedSession('+919800000101');
    expect(codeOf(await port.verifyPhoneCode('1')), 'not-linked');
  });

  test('send error is mapped', () async {
    fake.failCode = 'too-many-requests';
    expect(
      kindOf(await port.sendPhoneCode('9800000101')),
      AuthFailureKind.tooManyAttempts,
    );
  });

  test('email credential errors → invalid credentials', () async {
    for (final String code in <String>[
      'wrong-password',
      'invalid-credential',
      'user-not-found',
      'INVALID_LOGIN_CREDENTIALS',
    ]) {
      fake.failCode = code;
      expect(
        kindOf(await port.signInWithEmail('a@b.co', 'pw')),
        AuthFailureKind.invalidCredentials,
        reason: code,
      );
    }
  });

  test('staff account opens the admin home', () async {
    fake.after = const id.ActiveSession(uid: 'u', role: id.AppRole.staff);
    expect(
      ((await port.signInWithEmail(' a@b.co ', 'pw')) as AuthSignedIn).role,
      SvRole.admin,
    );
  });

  test('failure without a code → unknown', () async {
    final AppAuthPort p = AppAuthPort(SharedSessionService(_NoCode()));
    expect(
      kindOf(await p.signInWithEmail('a@b.co', 'pw')),
      AuthFailureKind.unknown,
    );
  });

  test('reset: requested, unknown address looks the same, offline', () async {
    expect(
      await port.requestPasswordReset('a@b.co'),
      isA<AuthResetRequested>(),
    );
    fake.failCode = 'user-not-found';
    expect(
      await port.requestPasswordReset('a@b.co'),
      isA<AuthResetRequested>(),
    );
    fake.failCode = 'network-request-failed';
    expect(
      kindOf(await port.requestPasswordReset('a@b.co')),
      AuthFailureKind.offline,
    );
  });

  test('gate and adapter share one backend subscription', () async {
    final SharedSessionService shared = SharedSessionService(fake);
    final AppAuthPort p = AppAuthPort(shared);
    final StreamSubscription<id.Session> gate = shared.sessions().listen(
      (_) {},
    );
    fake.after = const id.ActiveSession(uid: 'u', role: id.AppRole.admin);
    await p.signInWithEmail('a@b.co', 'pw');
    expect(fake.sessionListens, 1);
    await gate.cancel();
  });

  test('a late listener gets the latest session', () async {
    final SharedSessionService shared = SharedSessionService(fake);
    final StreamSubscription<id.Session> first = shared.sessions().listen(
      (_) {},
    );
    await Future<void>.delayed(Duration.zero); // async* subscribes next tick
    fake.backend.add(const id.SignedOut());
    await Future<void>.delayed(Duration.zero);
    expect(await shared.sessions().first, isA<id.SignedOut>());
    await first.cancel();
  });
}

/// Throws an [id.AuthFailure] with no code.
class _NoCode extends _Fake {
  @override
  Future<void> signInStaff(String email, String password) async =>
      throw const id.AuthFailure('x');
}
