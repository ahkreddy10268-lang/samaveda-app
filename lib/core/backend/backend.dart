import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Which backend the app talks to.
///
/// [off]: no backend (default). Guest experience only; sign-in explains
///   accounts are not open, booking stays an unsent preview.
/// [emulator]: the local Firebase Emulator Suite (`demo-samaveda`), with
///   synthetic data only. `--dart-define=BACKEND=emulator`.
/// [production]: the academy's real Firebase project (owner approved
///   preparing it 2026-12-20). `--dart-define=BACKEND=production` plus the
///   project values from an untracked file, see
///   docs/production-backend-setup.md.
enum BackendMode { off, emulator, production }

abstract final class Backend {
  static const String _mode = String.fromEnvironment('BACKEND');
  static const BackendMode mode = _mode == 'emulator'
      ? BackendMode.emulator
      : _mode == 'production'
      ? BackendMode.production
      : BackendMode.off;

  /// The real project's public client values (not secrets, but kept out of
  /// git): `--dart-define-from-file=firebase.prod.json`.
  static const FirebaseOptions _production = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
  );

  static bool get enabled => mode != BackendMode.off;

  /// Emulator host: 10.0.2.2 is the Android emulator's alias for the Mac.
  static const String emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static const String region = 'asia-south1';

  static FirebaseFunctions get functions =>
      FirebaseFunctions.instanceFor(region: region);

  /// Initialises Firebase for [mode]. Safe to call when [enabled] is false.
  static Future<void> init() async {
    if (!enabled) return;
    if (mode == BackendMode.production) return _initProduction();
    await Firebase.initializeApp(
      // Emulator-only project: these values are placeholders by design.
      options: const FirebaseOptions(
        // Syntactically valid (the Android SDK checks the format); the
        // emulator never validates it. Not a real credential.
        apiKey: 'AIzaSyDlocalEmulatorOnlyNotARealKey0000',
        appId: '1:000000000000:android:0000000000000000',
        messagingSenderId: '000000000000',
        projectId: 'demo-samaveda',
      ),
    );
    // The host is always explicit: 10.0.2.2 for the Android emulator, or
    // 127.0.0.1 for a USB phone using `adb reverse`. FlutterFire's automatic
    // mapping would silently turn 127.0.0.1 into 10.0.2.2 and break the
    // phone, so it is off. Emulator builds only; never a production host.
    await FirebaseAuth.instance.useAuthEmulator(
      emulatorHost,
      9099,
      automaticHostMapping: false,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      emulatorHost,
      8080,
      automaticHostMapping: false,
    );
    functions.useFunctionsEmulator(
      emulatorHost,
      5001,
      automaticHostMapping: false,
    );
    // ponytail: App Check (Play Integrity / App Attest) is activated with the
    // real project; the emulator does not enforce it.
  }

  static Future<void> _initProduction() async {
    final List<String> missing = <String>[
      if (_production.apiKey.isEmpty) 'FIREBASE_API_KEY',
      if (_production.appId.isEmpty) 'FIREBASE_APP_ID',
      if (_production.messagingSenderId.isEmpty) 'FIREBASE_SENDER_ID',
      if (_production.projectId.isEmpty) 'FIREBASE_PROJECT_ID',
    ];
    if (missing.isNotEmpty) {
      throw StateError('Production build is missing ${missing.join(', ')}.');
    }
    // Sample photos and drafts are for the owner's review phone only.
    if (const bool.fromEnvironment('CONTENT_REVIEW')) {
      throw StateError('CONTENT_REVIEW must be off in production builds.');
    }
    await Firebase.initializeApp(options: _production);
    // The functions enforce App Check outside the emulator.
    await FirebaseAppCheck.instance.activate();
  }
}
