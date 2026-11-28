import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/onboarding/data/onboarding_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('replay is on only for a debug build with the exact flag', () {
    expect(OnboardingStore.resolveReplay(isDebug: true, flag: 'true'), isTrue);
    expect(
      OnboardingStore.resolveReplay(isDebug: false, flag: 'true'),
      isFalse,
    );
    for (final String flag in <String>['', 'TRUE', '1', 'yes', ' true']) {
      expect(
        OnboardingStore.resolveReplay(isDebug: true, flag: flag),
        isFalse,
        reason: flag,
      );
    }
  });

  test('off in this build, so completion is remembered', () async {
    expect(OnboardingStore.replayEveryLaunch, isFalse);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const OnboardingStore store = OnboardingStore();
    expect(await store.isCompleted(), isFalse);
    await store.markCompleted();
    expect(await store.isCompleted(), isTrue);
  });
}
