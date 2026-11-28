import 'package:flutter/foundation.dart';

/// A piece of academy information with its verification state.
///
/// Screens render [value] as normal content once [verified] is true, so
/// confirmed details are switched on by editing data only, never layouts.
/// Until then it appears only in content-review builds, inside a Draft frame.
@immutable
class Pending<T> {
  const Pending(this.value, {this.verified = false});

  final T value;
  final bool verified;
}
