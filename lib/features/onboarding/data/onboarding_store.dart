import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether this device has finished onboarding.
class OnboardingStore {
  const OnboardingStore();

  static const String _key = 'onboarding_completed_v1';

  /// Design-review aid: show Splash and onboarding on every cold launch.
  /// On only in debug builds started with
  /// `--dart-define=REPLAY_ONBOARDING_EVERY_LAUNCH=true` (exact text); a
  /// compile-time constant, so profile and release builds can never enable
  /// it. Completion is still saved, and the session gate still resolves the
  /// real session afterwards.
  static const bool replayEveryLaunch =
      kDebugMode &&
      String.fromEnvironment('REPLAY_ONBOARDING_EVERY_LAUNCH') == 'true';

  /// The same rule as [replayEveryLaunch], for tests.
  static bool resolveReplay({required bool isDebug, required String flag}) =>
      isDebug && flag == 'true';

  /// False when unknown: if storage fails, showing onboarding again is the
  /// safe fallback.
  Future<bool> isCompleted() async {
    if (replayEveryLaunch) return false;
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> markCompleted() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {
      // Not fatal: the user just sees onboarding again next launch.
    }
  }
}
