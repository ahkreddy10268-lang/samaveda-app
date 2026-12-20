import 'package:flutter/services.dart';

/// Haptics map (motion guide §8). Key actions only: never on scroll, typing
/// or plain navigation. Android and iOS skip these when the user has turned
/// touch feedback off.
abstract final class SvHaptics {
  /// Chip, tab, toggle or option selected.
  static Future<void> select() => HapticFeedback.selectionClick();

  /// Submit or confirm pressed; validation error.
  static Future<void> light() => HapticFeedback.lightImpact();

  /// Request sent, practice saved.
  static Future<void> medium() => HapticFeedback.mediumImpact();

  /// Admission approved, payment verified, streak milestone: once, after
  /// the mark lands.
  static Future<void> success() => HapticFeedback.heavyImpact();
}
