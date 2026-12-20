import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/entry/entry.dart';

/// Test double: records calls and returns scripted outcomes.
class FakeAuth implements AuthPort {
  AuthOutcome sendResult = const AuthCodeSent();
  AuthOutcome verifyResult = const AuthSignedIn(SvRole.parent);
  AuthOutcome emailResult = const AuthSignedIn(SvRole.teacher);
  AuthOutcome resetResult = const AuthResetRequested();
  final List<String> calls = <String>[];

  @override
  Future<AuthOutcome> sendPhoneCode(String n) async {
    calls.add('send:$n');
    return sendResult;
  }

  @override
  Future<AuthOutcome> verifyPhoneCode(String code) async {
    calls.add('verify:$code');
    return verifyResult;
  }

  @override
  Future<AuthOutcome> signInWithEmail(String e, String p) async {
    calls.add('email:$e');
    return emailResult;
  }

  @override
  Future<AuthOutcome> requestPasswordReset(String e) async {
    calls.add('reset:$e');
    return resetResult;
  }

  @override
  Future<void> signOut() async => calls.add('signOut');
}

class Harness {
  Harness() : auth = FakeAuth();
  final FakeAuth auth;
  SvRole? signedIn;
  final List<String> handoffs = <String>[];

  Widget app({
    Widget home = const WelcomeScreen(),
    ThemeMode mode = ThemeMode.light,
  }) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SvTheme.light(),
    darkTheme: SvTheme.dark(),
    themeMode: mode,
    builder: (BuildContext context, Widget? child) => EntryScope(
      auth: auth,
      resendAfter: const Duration(seconds: 3),
      actions: EntryActions(
        onSignedIn: (_, SvRole r) => signedIn = r,
        onExploreGuest: (_) => handoffs.add('guest'),
        onBookDemo: (_) => handoffs.add('demo'),
        onFindBranch: (_) => handoffs.add('branch'),
      ),
      child: child!,
    ),
    home: home,
  );
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text).last);
  await t.pumpAndSettle();
  await t.tap(find.text(text).last);
  await t.pumpAndSettle();
}

void main() {
  group('helpers', () {
    test('mobile validation accepts Indian 10-digit numbers only', () {
      expect(isValidMobile('9800000101'), isTrue);
      expect(isValidMobile('5800000101'), isFalse);
      expect(isValidMobile('980000010'), isFalse);
      expect(formatMobile('9800000101'), '+91 98000 00101');
    });
    test('email validation', () {
      expect(isValidEmail(' name@academy.example '), isTrue);
      expect(isValidEmail('name@academy'), isFalse);
    });
  });

  testWidgets('welcome hands guest and demo to the app', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(h.app());
    await tapText(t, 'Explore as Guest');
    await tapText(t, 'Book a Free Demo');
    expect(h.handoffs, <String>['guest', 'demo']);
  });

  testWidgets('parent: invalid number is caught before any request', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(h.app(home: const PhoneSignInScreen()));
    await t.enterText(find.byType(TextField), '12345');
    await tapText(t, 'Continue');
    expect(find.text('Enter a valid 10-digit mobile number.'), findsOneWidget);
    expect(h.auth.calls, isEmpty);
  });

  testWidgets(
    'parent: wrong code shows inline error, right code signs in with backend role',
    (WidgetTester t) async {
      final Harness h = Harness()
        ..auth.verifyResult = const AuthFailure(AuthFailureKind.wrongCode);
      await t.pumpWidget(h.app());
      await tapText(t, "I'm Already a Member");
      await tapText(t, 'Parent / Guardian');
      await t.enterText(find.byType(TextField), '9800000101');
      await tapText(t, 'Continue');
      expect(
        find.text(
          'We’ve sent a one-time verification code to +91 98000 00101.',
        ),
        findsOneWidget,
      );
      await t.enterText(find.byType(TextField), '020713');
      await tapText(t, 'Verify & Continue');
      expect(
        find.text('That code doesn’t match. Check the SMS and try again.'),
        findsOneWidget,
      );
      expect(h.signedIn, isNull);

      h.auth.verifyResult = const AuthSignedIn(SvRole.parent);
      await tapText(t, 'Verify & Continue');
      expect(h.signedIn, SvRole.parent);
      await t.pump(const Duration(seconds: 4));
    },
  );

  testWidgets('resend appears after the countdown and restarts it', (
    WidgetTester t,
  ) async {
    final Harness h = Harness();
    await t.pumpWidget(
      h.app(home: const VerifyCodeScreen(mobileNumber: '9800000101')),
    );
    expect(find.text('Resend code in 0:03'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    await tapText(t, 'Resend OTP');
    expect(h.auth.calls, <String>['send:9800000101']);
    expect(find.text('Resend code in 0:03'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('parent not linked: account not ready; another number signs '
      'out and returns to the number', (WidgetTester t) async {
    final Harness h = Harness()
      ..auth.sendResult = const AuthFailure(AuthFailureKind.notLinked);
    await t.pumpWidget(h.app());
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Parent / Guardian');
    await t.enterText(find.byType(TextField), '9811111111');
    await tapText(t, 'Continue');
    expect(find.text('Your Parent Account Isn’t Ready Yet'), findsOneWidget);
    expect(
      find.textContaining('+91 98111 11111 is not linked'),
      findsOneWidget,
    );
    expect(find.text('Contact the Academy'), findsOneWidget);
    await tapText(t, 'Try Another Number');
    expect(h.auth.calls.last, 'signOut');
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('staff: disabled account opens G06', (WidgetTester t) async {
    final Harness h = Harness()
      ..auth.emailResult = const AuthFailure(AuthFailureKind.disabled);
    await t.pumpWidget(h.app(home: const StaffSignInScreen()));
    await t.enterText(find.byType(TextField).at(0), 'name@academy.example');
    await t.enterText(find.byType(TextField).at(1), 'secret');
    await tapText(t, 'Sign In');
    expect(find.text('Your Account Is Paused'), findsOneWidget);
  });

  testWidgets('offline sign-in opens G08; Try again repeats the request', (
    WidgetTester t,
  ) async {
    final Harness h = Harness()
      ..auth.emailResult = const AuthFailure(AuthFailureKind.offline);
    await t.pumpWidget(h.app(home: const StaffSignInScreen()));
    await t.enterText(find.byType(TextField).at(0), 'name@academy.example');
    await t.enterText(find.byType(TextField).at(1), 'secret');
    await tapText(t, 'Sign In');
    expect(find.text('You’re Offline'), findsOneWidget);
    expect(h.auth.calls, <String>['email:name@academy.example']);
    h.auth.emailResult = const AuthSignedIn(SvRole.teacher);
    await tapText(t, 'Try Again');
    expect(find.text('You’re Offline'), findsNothing);
    expect(h.auth.calls.length, 2);
    expect(h.signedIn, SvRole.teacher);
  });

  testWidgets('offline code request opens G08, not an inline error', (
    WidgetTester t,
  ) async {
    final Harness h = Harness()
      ..auth.sendResult = const AuthFailure(AuthFailureKind.offline);
    await t.pumpWidget(h.app(home: const PhoneSignInScreen()));
    await t.enterText(find.byType(TextField), '9800000101');
    await tapText(t, 'Continue');
    expect(find.text('You’re Offline'), findsOneWidget);
    await t.binding.handlePopRoute(); // G08 allows Back
    await t.pumpAndSettle();
    expect(find.text('Continue with Your Mobile Number'), findsOneWidget);
  });

  testWidgets('staff: role comes from the backend, not the tapped row', (
    WidgetTester t,
  ) async {
    final Harness h = Harness()
      ..auth.emailResult = const AuthSignedIn(SvRole.admin);
    await t.pumpWidget(h.app());
    await tapText(t, "I'm Already a Member");
    await tapText(t, 'Teacher / Guru');
    await t.enterText(find.byType(TextField).at(0), 'name@academy.example');
    await t.enterText(find.byType(TextField).at(1), 'secret');
    await tapText(t, 'Sign In');
    expect(h.signedIn, SvRole.admin);
  });

  testWidgets('staff: wrong password is inline; reset never reveals accounts', (
    WidgetTester t,
  ) async {
    final Harness h = Harness()
      ..auth.emailResult = const AuthFailure(AuthFailureKind.invalidCredentials)
      ..auth.resetResult = const AuthFailure(AuthFailureKind.unknown);
    await t.pumpWidget(h.app(home: const StaffSignInScreen()));
    await t.enterText(find.byType(TextField).at(0), 'name@academy.example');
    await t.enterText(find.byType(TextField).at(1), 'wrong');
    await tapText(t, 'Sign In');
    expect(find.text('That email and password don’t match.'), findsOneWidget);
    await tapText(t, 'Forgot password?');
    // X06: the same screen whatever the result.
    expect(find.text('Check Your Email'), findsOneWidget);
    expect(find.text('n•••••@academy.example'), findsOneWidget);
    expect(find.text('Resend email in 0:45'), findsOneWidget);
    await t.pump(const Duration(seconds: 46));
    expect(find.text('Resend email'), findsOneWidget);
    await tapText(t, 'Resend email');
    expect(h.auth.calls.where((String c) => c.startsWith('reset')).length, 2);
    expect(find.text('Resend email in 0:45'), findsOneWidget);
    await tapText(t, 'Back to Sign In');
    expect(find.text('Check Your Email'), findsNothing);
  });

  testWidgets(
    'student access hides the debug preview when no preview is wired',
    (WidgetTester t) async {
      final Harness h = Harness();
      await t.pumpWidget(h.app(home: const StudentAccessScreen()));
      expect(find.textContaining('debug preview only'), findsNothing);
      await tapText(t, 'Ask at your branch');
      expect(h.handoffs, <String>['branch']);
    },
  );

  group('layout and accessibility', () {
    final Map<String, Widget> screens = <String, Widget>{
      'welcome': const WelcomeScreen(),
      'choose sign in': const ChooseRoleScreen(mode: RoleMode.signIn),
      'choose activate': const ChooseRoleScreen(mode: RoleMode.activate),
      'activate parent': const ActivateParentScreen(),
      'accept invitation': const AcceptInvitationScreen(),
      'student access': const StudentAccessScreen(),
      'phone': const PhoneSignInScreen(),
      'code': const VerifyCodeScreen(mobileNumber: '9800000101'),
      'staff': const StaffSignInScreen(),
      for (final AccountState s in AccountState.values)
        'state ${s.name}': AccountStateScreen(
          state: s,
          mobileNumber: '9811111111',
          onPrimary: () {},
        ),
    };

    for (final MapEntry<String, Widget> e in screens.entries) {
      for (final (double width, double scale) in <(double, double)>[
        (360, 1),
        (360, 1.3),
        (402, 1),
      ]) {
        testWidgets(
          '${e.key} at ${width.toInt()} px, text ×$scale: no overflow, a11y guidelines',
          (WidgetTester t) async {
            t.view.physicalSize = Size(width * 3, 800 * 3);
            t.view.devicePixelRatio = 3;
            t.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(t.view.reset);
            addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
            final SemanticsHandle sem = t.ensureSemantics();
            for (final ThemeMode mode in <ThemeMode>[
              ThemeMode.light,
              ThemeMode.dark,
            ]) {
              await t.pumpWidget(Harness().app(home: e.value, mode: mode));
              // Settle the theme cross-fade so contrast is measured on final colours.
              await t.pumpAndSettle();
              expect(t.takeException(), isNull);
              await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(
                t,
                meetsGuideline(
                  const MinimumTapTargetGuideline(
                    size: Size(44, 44),
                    link: 'SC 2.5.8',
                  ),
                ),
              );
              if (scale == 1) {
                await expectLater(t, meetsGuideline(textContrastGuideline));
              }
            }
            sem.dispose();
            await t.pumpWidget(const SizedBox());
            await t.pump(const Duration(seconds: 61));
          },
        );
      }
    }
  });

  testWidgets('G09b: expired code offers a new code at once', (t) async {
    final Harness h = Harness()
      ..auth.verifyResult = const AuthFailure(AuthFailureKind.codeExpired);
    await t.pumpWidget(
      h.app(home: const VerifyCodeScreen(mobileNumber: '9800000101')),
    );
    await t.enterText(find.byType(TextField), '123456');
    await tapText(t, 'Verify & Continue');
    expect(
      find.text('This code has expired. Send a new code to continue.'),
      findsOneWidget,
    );
    await tapText(t, 'Send a New Code');
    expect(h.auth.calls.last, startsWith('send'));
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('G09b: too many attempts offers the academy line', (t) async {
    final Harness h = Harness()
      ..auth.verifyResult = const AuthFailure(AuthFailureKind.tooManyAttempts);
    await t.pumpWidget(
      h.app(home: const VerifyCodeScreen(mobileNumber: '9800000101')),
    );
    await t.enterText(find.byType(TextField), '123456');
    await tapText(t, 'Verify & Continue');
    expect(find.textContaining('Too many incorrect attempts'), findsOneWidget);
    expect(find.text('Call the Academy (9866513521)'), findsOneWidget);
    expect(find.text('Resend OTP'), findsNothing);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('X03 paused: guest, WhatsApp and sign out', (t) async {
    final Harness h = Harness();
    int signedOut = 0;
    await t.pumpWidget(
      h.app(
        home: AccountStateScreen(
          state: AccountState.disabled,
          onPrimary: () => signedOut++,
        ),
      ),
    );
    expect(find.text('Your Account Is Paused'), findsOneWidget);
    expect(find.text('WhatsApp the Academy'), findsOneWidget);
    await tapText(t, 'Explore as Guest');
    expect(h.handoffs, <String>['guest']);
    await tapText(t, 'Sign Out');
    expect(signedOut, 1);
  });

  testWidgets('X02 and X04 follow Stitch', (t) async {
    final Harness h = Harness();
    await t.pumpWidget(
      h.app(
        home: AccountStateScreen(
          state: AccountState.sessionExpired,
          onPrimary: () {},
        ),
      ),
    );
    expect(find.text('Please Sign In Again'), findsOneWidget);
    expect(find.text('Sign In Again'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      h.app(
        home: AccountStateScreen(state: AccountState.offline, onPrimary: () {}),
      ),
    );
    expect(find.text('You’re Offline'), findsOneWidget);
    expect(
      find.textContaining('Saved on this phone: nothing yet.'),
      findsOneWidget,
    );
    expect(find.text('Call the Academy (9866513521)'), findsOneWidget);
  });
}
