import 'dart:io' show SocketException;

import 'package:firebase_core/firebase_core.dart' show FirebaseException;

/// Firebase codes that mean the phone couldn't reach the server (Auth,
/// Firestore and Functions), as opposed to a server refusal.
const Set<String> offlineCodes = <String>{
  'network-request-failed',
  'unavailable',
};

/// True when [e] is a network failure: show the offline state (G08/M06),
/// never sign out and never call it a server error.
bool isOfflineError(Object? e) =>
    e is SocketException ||
    (e is FirebaseException && offlineCodes.contains(e.code));
