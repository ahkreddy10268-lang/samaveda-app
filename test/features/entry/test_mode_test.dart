import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/test_mode/test_mode.dart';
import 'package:hemanthreddy/features/entry/entry.dart';
import 'package:hemanthreddy/features/entry/test_sign_in_screen.dart';

import 'entry_flow_test.dart' show Harness, tapText;

void main() {
  test('on only for a debug build with TEST_MODE=true exactly', () {
    expect(TestMode.resolve(isDebug: true, flag: 'true'), isTrue);
    expect(TestMode.resolve(isDebug: false, flag: 'true'), isFalse);
    expect(TestMode.resolve(isDebug: true, flag: 'TRUE'), isFalse);
    expect(TestMode.resolve(isDebug: true, flag: ''), isFalse);
    // This run has no TEST_MODE define, so the app behaves as shipped.
    expect(TestMode.enabled, isFalse);
  });

  test('six seeded accounts; parents by phone, the rest by email', () {
    expect(TestMode.accounts.map((TestAccount a) => a.label), <String>[
      'Admin',
      'Front desk (Gachibowli)',
      'Teacher',
      'Parent with 2 children',
      'Parent with 1 child',
      'Student',
    ]);
    for (final TestAccount a in TestMode.accounts) {
      expect((a.email == null) != (a.phone == null), isTrue, reason: a.label);
    }
  });

  test('reads the newest emulator code for a number', () {
    final Map<String, Object> body = <String, Object>{
      'verificationCodes': <Object>[
        <String, String>{'phoneNumber': '+919800000101', 'code': '111111'},
        <String, String>{'phoneNumber': '+919800000102', 'code': '222222'},
        <String, String>{'phoneNumber': '+919800000101', 'code': '333333'},
      ],
    };
    expect(TestMode.latestCode(body, '9800000101'), '333333');
    expect(TestMode.latestCode(body, '9800000103'), isNull);
    expect(TestMode.latestCode('not json', '9800000101'), isNull);
  });

  test('outside test mode the error code is not shown', () {
    expect(
      failureText(const AuthFailure(AuthFailureKind.wrongCode, 'invalid-code')),
      failureMessage(AuthFailureKind.wrongCode),
    );
  });

  testWidgets('shipped behaviour: no Sign in as…, Student stays pending', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(h.app());
    await t.pumpAndSettle();
    expect(find.textContaining(TestSignInScreen.title), findsNothing);
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Student');
    expect(find.byType(StudentAccessScreen), findsOneWidget);
    expect(find.byType(StaffSignInScreen), findsNothing);
  });

  testWidgets('Sign in as… lists the accounts and is inert without a backend', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(h.app(home: const TestSignInScreen()));
    await t.pumpAndSettle();
    expect(find.textContaining('The backend is off'), findsOneWidget);
    await tapText(t, 'Admin');
    expect(h.auth.calls, isEmpty);
    expect(find.text('Student'), findsOneWidget);
  });

  testWidgets('email sign-in reached from Student has a neutral title', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(h.app(home: const StaffSignInScreen(neutral: true)));
    await t.pumpAndSettle();
    expect(find.text('Student Sign-in'), findsOneWidget);
    expect(find.text('Teacher Sign-in'), findsNothing);
    expect(find.text('Registered Email Address'), findsOneWidget);
  });
}
