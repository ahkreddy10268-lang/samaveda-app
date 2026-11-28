import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Which backend the app talks to.
///
/// [off]: no backend (default). Guest experience only; sign-in explains
///   accounts are not open, booking stays an unsent preview.
/// [emulator]: the local Firebase Emulator Suite (`demo-samaveda`), with
///   synthetic data only. `--dart-define=BACKEND=emulator`.
/// A real Firebase project is added only after owner approval
/// (`flutterfire configure`), never by default.
enum BackendMode { off, emulator }

abstract final class Backend {
  static const BackendMode mode =
      String.fromEnvironment('BACKEND') == 'emulator'
      ? BackendMode.emulator
      : BackendMode.off;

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
}
