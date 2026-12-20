import 'package:material_ui/material_ui.dart';

/// Who the signed-in account is. Decided by the backend after sign-in,
/// never by the role the person tapped on the choose-role screen.
enum SvRole { parent, student, teacher, admin }

/// Why a sign-in step did not succeed. Each kind has one message in
/// [failureMessage]; [notLinked] and [disabled] open their own screens.
enum AuthFailureKind {
  invalidNumber,
  wrongCode,
  codeExpired,
  tooManyAttempts,
  invalidCredentials,
  notLinked,
  disabled,
  offline,
  unknown,
}

/// Result of one call on [AuthPort].
sealed class AuthOutcome {
  const AuthOutcome();
}

/// The SMS code was sent; the next step is [AuthPort.verifyPhoneCode].
class AuthCodeSent extends AuthOutcome {
  const AuthCodeSent();
}

/// Sign-in finished. Android can verify a number without a code, so
/// [AuthPort.sendPhoneCode] may also return this.
class AuthSignedIn extends AuthOutcome {
  const AuthSignedIn(this.role);
  final SvRole role;
}

/// A password-reset email was requested. Shown with the same message
/// whether or not the address exists, so the screen never reveals accounts.
class AuthResetRequested extends AuthOutcome {
  const AuthResetRequested();
}

class AuthFailure extends AuthOutcome {
  const AuthFailure(this.kind, [this.code]);
  final AuthFailureKind kind;

  /// The backend's own error code (e.g. `network-request-failed`,
  /// `invalid-verification-code`, `timeout`). Shown only in test mode.
  final String? code;
}

/// The only way the entry screens reach authentication. The app implements
/// it with its real auth service (for example Firebase phone and
/// email/password auth plus the academy's account-link lookup). The screens
/// hold no auth logic of their own.
abstract interface class AuthPort {
  /// [nationalNumber] is 10 digits without the country code.
  Future<AuthOutcome> sendPhoneCode(String nationalNumber);
  Future<AuthOutcome> verifyPhoneCode(String code);
  Future<AuthOutcome> signInWithEmail(String email, String password);
  Future<AuthOutcome> requestPasswordReset(String email);
  Future<void> signOut();
}

/// Where the entry flow hands over to the rest of the app.
class EntryActions {
  const EntryActions({
    required this.onSignedIn,
    required this.onExploreGuest,
    required this.onBookDemo,
    required this.onFindBranch,
    this.onStudentPreview,
  });

  /// Replace the entry stack with the role's home.
  final void Function(BuildContext context, SvRole role) onSignedIn;
  final void Function(BuildContext context) onExploreGuest;
  final void Function(BuildContext context) onBookDemo;
  final void Function(BuildContext context) onFindBranch;

  /// Debug builds only: opens the Student experience with synthetic data.
  /// Leave null in release; the button is also hidden outside debug mode.
  final void Function(BuildContext context)? onStudentPreview;
}

/// Gives the entry screens their [AuthPort], [EntryActions] and the
/// academy logo (a replaceable slot: pass the approved logo widget).
class EntryScope extends InheritedWidget {
  const EntryScope({
    super.key,
    required this.auth,
    required this.actions,
    this.logo,
    this.resendAfter = const Duration(seconds: 60),
    required super.child,
  });

  final AuthPort auth;
  final EntryActions actions;
  final Widget? logo;

  /// How long before "Resend code" becomes available.
  final Duration resendAfter;

  static EntryScope of(BuildContext context) {
    final EntryScope? scope = context
        .dependOnInheritedWidgetOfExactType<EntryScope>();
    assert(scope != null, 'Wrap the entry flow in an EntryScope.');
    return scope!;
  }

  @override
  bool updateShouldNotify(EntryScope oldWidget) =>
      auth != oldWidget.auth ||
      actions != oldWidget.actions ||
      logo != oldWidget.logo ||
      resendAfter != oldWidget.resendAfter;
}

String failureMessage(AuthFailureKind kind) => switch (kind) {
  AuthFailureKind.invalidNumber => 'Enter a valid 10-digit mobile number.',
  AuthFailureKind.wrongCode =>
    'That code doesn’t match. Check the SMS and try again.',
  AuthFailureKind.codeExpired =>
    'This code has expired. Send a new code to continue.',
  AuthFailureKind.tooManyAttempts =>
    'Too many incorrect attempts. For your security, please wait a few '
        'minutes before trying again.',
  AuthFailureKind.invalidCredentials => 'That email and password don’t match.',
  AuthFailureKind.notLinked => 'This account isn’t linked yet.',
  AuthFailureKind.disabled => 'This account has been disabled.',
  AuthFailureKind.offline =>
    'You’re offline. Connect to the internet and try again.',
  AuthFailureKind.unknown => 'Something went wrong. Try again.',
};

/// Indian mobile numbers: 10 digits starting 6–9.
bool isValidMobile(String digits) => RegExp(r'^[6-9]\d{9}$').hasMatch(digits);

bool isValidEmail(String value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());

/// "9800000101" → "+91 98000 00101".
String formatMobile(String digits) => digits.length == 10
    ? '+91 ${digits.substring(0, 5)} ${digits.substring(5)}'
    : '+91 $digits';
