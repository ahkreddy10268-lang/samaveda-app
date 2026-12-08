import 'dart:async';
import 'dart:io' show SocketException;

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';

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

/// Whether live reads are being served from the phone's saved copy (M06).
///
/// Firestore keeps answering listeners from its local cache when it can't
/// reach the server, and marks those snapshots `isFromCache`. A short grace
/// period skips the normal cache-first flash at start-up, so the flag means
/// "still from cache after [grace]": the phone is offline. Read-only; it
/// changes no write, collection or rule (D89).
class SavedDataTracker {
  SavedDataTracker({this.grace = const Duration(seconds: 3)});

  final Duration grace;
  final ValueNotifier<bool> _showing = ValueNotifier<bool>(false);
  final Map<Object, bool> _fromCache = <Object, bool>{};
  Timer? _wait;

  ValueListenable<bool> get showing => _showing;

  /// Passes [source] through, recording whether each event came from cache.
  /// The listener is forgotten when the subscription ends.
  Stream<T> track<T>(Stream<T> source, bool Function(T) fromCache) {
    final Object key = Object();
    late final StreamSubscription<T> sub;
    late final StreamController<T> out;
    out = StreamController<T>(
      onListen: () => sub = source.listen(
        (T e) {
          _mark(key, fromCache(e));
          out.add(e);
        },
        onError: out.addError,
        onDone: out.close,
      ),
      onPause: () => sub.pause(),
      onResume: () => sub.resume(),
      onCancel: () {
        _fromCache.remove(key);
        _update();
        return sub.cancel();
      },
    );
    return out.stream;
  }

  void _mark(Object key, bool fromCache) {
    _fromCache[key] = fromCache;
    _update();
  }

  void _update() {
    final bool any = _fromCache.values.any((bool b) => b);
    if (!any) {
      _wait?.cancel();
      _wait = null;
      _showing.value = false;
    } else if (!_showing.value && _wait == null) {
      _wait = Timer(grace, () {
        _wait = null;
        _showing.value = _fromCache.values.any((bool b) => b);
      });
    }
  }
}
