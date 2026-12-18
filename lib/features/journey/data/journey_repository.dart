import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../core/backend/backend.dart';
import '../domain/guest_request.dart';

/// Why a lookup step failed; each has its own message on screen.
enum JourneyFailure {
  incorrectCode,
  expiredCode,
  tooMany,
  notFound,
  unavailable,
}

class JourneyException implements Exception {
  const JourneyException(this.kind);
  final JourneyFailure kind;

  String get message => switch (kind) {
    JourneyFailure.incorrectCode =>
      'That code is incorrect. Check it and try again.',
    JourneyFailure.expiredCode => 'That code has expired. Request a new one.',
    JourneyFailure.tooMany =>
      'Too many attempts. Wait a few minutes, then try again.',
    JourneyFailure.notFound => 'We could not find that request.',
    JourneyFailure.unavailable =>
      'Verification is unavailable right now. Check your connection or call '
          'the academy.',
  };
}

/// Guest request lookup (Stitch G44–G48): verify the mobile number with a
/// one-time code, then read and act on the requests made with it.
abstract interface class JourneyRepository {
  /// False when no backend is connected: lookup is explained, not faked.
  bool get isLive;

  /// Sends a code to [e164]; returns the verification id.
  Future<String> sendCode(String e164);
  Future<void> verifyCode(String verificationId, String code);
  bool get verified;

  Future<List<GuestRequest>> myRequests();

  /// Asks the academy to move ([kind] reschedule) or cancel a visit.
  Future<void> requestChange({
    required String reference,
    required String kind,
    String? branchId,
    String? day,
    String? time,
    String? reason,
  });
}

class UnconnectedJourneyRepository implements JourneyRepository {
  const UnconnectedJourneyRepository();

  @override
  bool get isLive => false;
  @override
  bool get verified => false;

  Never _off() => throw const JourneyException(JourneyFailure.unavailable);

  @override
  Future<String> sendCode(String e164) async => _off();
  @override
  Future<void> verifyCode(String verificationId, String code) async => _off();
  @override
  Future<List<GuestRequest>> myRequests() async => _off();
  @override
  Future<void> requestChange({
    required String reference,
    required String kind,
    String? branchId,
    String? day,
    String? time,
    String? reason,
  }) async => _off();
}

/// Uses its own Firebase app so the guest's phone verification never
/// becomes the app's signed-in session (which would leave the guest area).
class FirebaseJourneyRepository implements JourneyRepository {
  FirebaseJourneyRepository._();
  static final FirebaseJourneyRepository instance =
      FirebaseJourneyRepository._();

  static const String _appName = 'guestJourney';
  FirebaseApp? _app;

  Future<FirebaseApp> _ready() async {
    final FirebaseApp? existing = _app;
    if (existing != null) return existing;
    final FirebaseApp app = Firebase.apps.any((a) => a.name == _appName)
        ? Firebase.app(_appName)
        : await Firebase.initializeApp(
            name: _appName,
            options: Firebase.app().options,
          );
    if (Backend.mode == BackendMode.emulator) {
      await FirebaseAuth.instanceFor(app: app).useAuthEmulator(
        Backend.emulatorHost,
        9099,
        automaticHostMapping: false,
      );
      _functions(app).useFunctionsEmulator(
        Backend.emulatorHost,
        5001,
        automaticHostMapping: false,
      );
    }
    return _app = app;
  }

  FirebaseFunctions _functions(FirebaseApp app) =>
      FirebaseFunctions.instanceFor(app: app, region: Backend.region);

  @override
  bool get isLive => true;

  @override
  bool get verified {
    final FirebaseApp? app = _app;
    return app != null &&
        FirebaseAuth.instanceFor(app: app).currentUser?.phoneNumber != null;
  }

  @override
  Future<String> sendCode(String e164) async {
    final FirebaseAuth auth = FirebaseAuth.instanceFor(app: await _ready());
    final Completer<String> sent = Completer<String>();
    await auth.verifyPhoneNumber(
      phoneNumber: e164,
      codeSent: (String id, int? _) {
        if (!sent.isCompleted) sent.complete(id);
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!sent.isCompleted) sent.completeError(_auth(e));
      },
      verificationCompleted: (PhoneAuthCredential c) =>
          auth.signInWithCredential(c),
      codeAutoRetrievalTimeout: (_) {},
    );
    return sent.future;
  }

  @override
  Future<void> verifyCode(String verificationId, String code) async {
    final FirebaseAuth auth = FirebaseAuth.instanceFor(app: await _ready());
    try {
      await auth.signInWithCredential(
        PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: code,
        ),
      );
    } on FirebaseAuthException catch (e) {
      throw _auth(e);
    }
  }

  @override
  Future<List<GuestRequest>> myRequests() async {
    final Map<Object?, Object?> data = await _call('myDemoRequests', null);
    return <GuestRequest>[
      for (final Object? r in data['requests'] as List? ?? const <Object?>[])
        if (r is Map) GuestRequest.fromJson(r.cast<String, Object?>()),
    ];
  }

  @override
  Future<void> requestChange({
    required String reference,
    required String kind,
    String? branchId,
    String? day,
    String? time,
    String? reason,
  }) => _call('requestVisitChange', <String, Object?>{
    'reference': reference,
    'kind': kind,
    'branchId': ?branchId,
    'day': ?day,
    'time': ?time,
    'reason': ?reason,
  });

  Future<Map<Object?, Object?>> _call(String name, Object? data) async {
    try {
      final HttpsCallableResult<dynamic> r = await _functions(await _ready())
          .httpsCallable(name)
          .call(data);
      return (r.data as Map?) ?? const <Object?, Object?>{};
    } on FirebaseFunctionsException catch (e) {
      throw JourneyException(
        e.code == 'not-found'
            ? JourneyFailure.notFound
            : JourneyFailure.unavailable,
      );
    }
  }

  static JourneyException _auth(FirebaseAuthException e) =>
      JourneyException(switch (e.code) {
        'invalid-verification-code' => JourneyFailure.incorrectCode,
        'session-expired' || 'code-expired' => JourneyFailure.expiredCode,
        'too-many-requests' => JourneyFailure.tooMany,
        _ => JourneyFailure.unavailable,
      });
}

/// The repository for this build.
JourneyRepository get journeyRepository => Backend.enabled
    ? FirebaseJourneyRepository.instance
    : const UnconnectedJourneyRepository();

/// Requests read after verification, kept for this app run only.
abstract final class JourneySession {
  static final ValueNotifier<List<GuestRequest>?> verified =
      ValueNotifier<List<GuestRequest>?>(null);
}
