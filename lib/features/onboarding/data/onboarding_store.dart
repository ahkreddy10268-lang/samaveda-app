import 'package:shared_preferences/shared_preferences.dart';

/// Remembers whether this device has finished onboarding.
class OnboardingStore {
  const OnboardingStore();

  static const String _key = 'onboarding_completed_v1';

  /// False when unknown: if storage fails, showing onboarding again is the
  /// safe fallback.
  Future<bool> isCompleted() async {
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
