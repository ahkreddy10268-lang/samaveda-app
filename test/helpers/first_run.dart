import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/app/samaveda_app.dart';
import 'package:hemanthreddy/features/onboarding/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String onboardingKey = 'onboarding_completed_v1';
const Duration testSplash = Duration(milliseconds: 100);

/// Starts the real app with stored first-run state and waits past Splash.
Future<void> launchApp(
  WidgetTester tester, {
  required bool returningUser,
}) async {
  SharedPreferences.setMockInitialValues(
    returningUser ? <String, Object>{onboardingKey: true} : <String, Object>{},
  );
  await tester.pumpWidget(const SaMaVeDaApp(splashDuration: testSplash));
  expect(find.byType(SplashScreen), findsOneWidget);
  await tester.pump(testSplash + const Duration(milliseconds: 50));
  await tester.pumpAndSettle();
}

Future<bool?> storedCompletion() async =>
    (await SharedPreferences.getInstance()).getBool(onboardingKey);
