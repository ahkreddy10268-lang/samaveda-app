import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/backend/backend.dart';
import '../domain/session.dart';

/// Sign-in, session and recovery operations.
abstract interface class IdentityService {
  Stream<Session> sessions();

  /// Sends an OTP to [e164] (+91…); returns the verification id.
  Future<String> sendCode(String e164);
  Future<void> verifyCode(String verificationId, String code);

  Future<void> signInStaff(String email, String password);
  Future<void> sendPasswordReset(String email);

  /// Step-up before privileged admin actions (email accounts).
  Future<void> reauthenticate(String password);
  Future<void> signOut();
}

/// Firebase Authentication + the `claimGuardianAccess` function.
class FirebaseIdentityService implements IdentityService {
  FirebaseIdentityService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<Session> sessions() async* {
    yield const SessionLoading();
    await for (final User? user in _auth.idTokenChanges()) {
      yield await _resolve(user);
    }
  }

  Future<Session> _resolve(User? user) async {
    if (user == null) return const SignedOut();
    try {
      final IdTokenResult token = await user.getIdTokenResult();
      final Map<String, dynamic> claims = token.claims ?? <String, dynamic>{};
      final AppRole? role = AppRole.parse(claims['role']);
      if (role != null) {
        return ActiveSession(
          uid: user.uid,
          role: role,
          label: user.email ?? user.phoneNumber ?? user.displayName,
          branches: List<String>.from(claims['branches'] as List? ?? const []),
          guardianId: claims['guardianId'] as String?,
          studentId: claims['studentId'] as String?,
        );
      }
      final String? phone = user.phoneNumber;
      if (phone == null) return UnapprovedSession(user.email ?? user.uid);
      // First phone sign-in: ask the server to match an invited guardian.
      try {
        await Backend.functions.httpsCallable('claimGuardianAccess').call();
        await user.getIdToken(true); // emits again with the new claims
        return const SessionLoading();
      } on FirebaseFunctionsException catch (e) {
        if (e.message == 'account-disabled') return const DisabledSession();
        return UnapprovedSession(phone);
      }
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'user-disabled' => const DisabledSession(),
        _ => const ExpiredSession(),
      };
    }
  }

  @override
  Future<String> sendCode(String e164) {
    final Completer<String> sent = Completer<String>();
    _auth.verifyPhoneNumber(
      phoneNumber: e164,
      codeSent: (String id, int? _) {
        if (!sent.isCompleted) sent.complete(id);
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!sent.isCompleted) sent.completeError(_failure(e));
      },
      verificationCompleted: (PhoneAuthCredential c) =>
          _auth.signInWithCredential(c),
      codeAutoRetrievalTimeout: (_) {},
    );
    return sent.future;
  }

  @override
  Future<void> verifyCode(String verificationId, String code) => _guard(
    () => _auth.signInWithCredential(
      PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      ),
    ),
  );

  @override
  Future<void> signInStaff(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> reauthenticate(String password) => _guard(() async {
    final User? user = _auth.currentUser;
    final String? email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure('Sign in again to continue.');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
    await user.getIdToken(true);
  });

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  static AuthFailure _failure(FirebaseAuthException e) =>
      AuthFailure(authMessage(e.code), code: e.code);
}

/// User-facing text for Firebase Auth error codes. Deliberately vague about
/// whether an account exists.
String authMessage(String code) => switch (code) {
  'invalid-phone-number' => 'Enter a valid 10-digit mobile number.',
  'invalid-verification-code' =>
    "That code isn't right. Check it and try again.",
  'session-expired' ||
  'code-expired' => 'That code has expired. Send a new one.',
  'too-many-requests' =>
    'Too many attempts. Please wait a little and try again.',
  'user-disabled' => 'This account has been disabled. Contact the academy.',
  'network-request-failed' =>
    "You're offline. Check your connection and try again.",
  'invalid-email' => 'Enter a valid email address.',
  'wrong-password' ||
  'user-not-found' ||
  'invalid-credential' ||
  'INVALID_LOGIN_CREDENTIALS' => 'Email or password is incorrect.',
  'requires-recent-login' => 'Please confirm your password to continue.',
  _ => 'Something went wrong. Please try again.',
};
