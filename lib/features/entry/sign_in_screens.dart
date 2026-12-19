import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/preview/preview_mode.dart';
import '../../core/test_mode/test_mode.dart';

import '../../design_system/design_system.dart';
import 'account_state_screen.dart';
import 'entry_contract.dart';
import 'entry_widgets.dart';
import 'test_sign_in_screen.dart';

/// Applies a sign-in result: hands a signed-in role to the app, opens the
/// not-linked / disabled screens, and returns any other failure so the
/// screen can show it inline (see [failureText]). Returns null when the
/// result was handled.
AuthFailure? _route(
  BuildContext context,
  AuthOutcome outcome, {
  String? mobile,
  required VoidCallback retry,
}) {
  final EntryScope scope = EntryScope.of(context);
  // Test mode: failures that open their own screen still show the raw code.
  if (TestMode.enabled &&
      outcome is AuthFailure &&
      (outcome.kind == AuthFailureKind.offline ||
          outcome.kind == AuthFailureKind.notLinked ||
          outcome.kind == AuthFailureKind.disabled)) {
    showSvToast(context, 'Test mode · error code: ${outcome.code ?? 'none'}');
  }
  switch (outcome) {
    case AuthFailure(kind: AuthFailureKind.offline):
      _showOffline(context, retry);
      return null;
    case AuthSignedIn(:final SvRole role):
      scope.actions.onSignedIn(context, role);
      return null;
    case AuthFailure(kind: AuthFailureKind.notLinked):
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => AccountStateScreen(
            state: AccountState.notLinked,
            mobileNumber: mobile,
            parent: mobile != null,
          ),
        ),
      );
      return null;
    case AuthFailure(kind: AuthFailureKind.disabled):
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              const AccountStateScreen(state: AccountState.disabled),
        ),
      );
      return null;
    case AuthFailure():
      return outcome;
    case AuthCodeSent() || AuthResetRequested():
      return null;
  }
}

/// The inline message for [f]; in test mode it ends with the backend's own
/// error code, so "backend unreachable" and "wrong code" read differently.
String failureText(AuthFailure f) => TestMode.enabled
    ? '${failureMessage(f.kind)}\nTest mode · error code: ${f.code ?? 'none'}'
    : failureMessage(f.kind);

/// G08 Offline: a full screen over the form; Try again closes it and
/// repeats the action that failed.
void _showOffline(BuildContext context, VoidCallback retry) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (BuildContext ctx) => AccountStateScreen(
        state: AccountState.offline,
        onPrimary: () {
          Navigator.of(ctx).pop();
          retry();
        },
      ),
    ),
  );
}

/// G02 Phone number — parent and guardian sign-in.
class PhoneSignInScreen extends StatefulWidget {
  const PhoneSignInScreen({super.key});

  @override
  State<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends State<PhoneSignInScreen> {
  final TextEditingController _number = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String digits = _number.text;
    if (!PreviewMode.openLogin && !isValidMobile(digits)) {
      setState(() => _error = failureMessage(AuthFailureKind.invalidNumber));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final AuthOutcome outcome = await EntryScope.of(context).auth
        .sendPhoneCode(digits);
    if (!mounted) return;
    setState(() => _busy = false);
    if (outcome is AuthCodeSent) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => VerifyCodeScreen(mobileNumber: digits),
        ),
      );
      return;
    }
    final AuthFailure? inline = _route(
      context,
      outcome,
      mobile: digits,
      retry: _send,
    );
    if (inline != null) setState(() => _error = failureText(inline));
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      title: 'Continue with Your Mobile Number',
      subtitle:
          'Enter your registered mobile number to securely access your '
          'parent space.',
      tag: 'Parent',
      bottom: SvPill(
        label: 'Continue',
        height: 48,
        trailingIcon: Icons.arrow_forward_rounded,
        busy: _busy,
        onPressed: _send,
      ),
      footer: EntryFooter(
        links: <(String, VoidCallback)>[
          entryHelpLink(context),
          (
            'Explore as Guest',
            () => EntryScope.of(context).actions.onExploreGuest(context),
          ),
        ],
      ),
      children: <Widget>[
        SvField(
          label: 'Registered Mobile Number',
          controller: _number,
          prefixText: '+91',
          keyboardType: TextInputType.phone,
          autofillHints: const <String>[AutofillHints.telephoneNumberNational],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _send(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          helper: 'We will send a one-time verification code to this number.',
          error: _error,
        ),
      ],
    );
  }
}

/// G03 Verify code (and its error state).
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key, required this.mobileNumber});

  final String mobileNumber;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final TextEditingController _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  String? _error;
  bool _busy = false;
  bool _resending = false;
  int _sends = 0; // re-reads the test-mode code hint after a resend

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer == null) _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = EntryScope.of(context).resendAfter.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) return;
      setState(() => _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0);
      if (_secondsLeft == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!PreviewMode.openLogin && _code.text.length != 6) {
      setState(() => _error = 'Enter the 6 digits from the SMS.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final AuthOutcome outcome = await EntryScope.of(context).auth
        .verifyPhoneCode(_code.text);
    if (!mounted) return;
    setState(() => _busy = false);
    final AuthFailure? inline = _route(
      context,
      outcome,
      mobile: widget.mobileNumber,
      retry: _verify,
    );
    if (inline != null) setState(() => _error = failureText(inline));
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });
    final AuthOutcome outcome = await EntryScope.of(context).auth
        .sendPhoneCode(widget.mobileNumber);
    if (!mounted) return;
    setState(() => _resending = false);
    if (outcome is AuthCodeSent) {
      _code.clear();
      _sends++;
      _startCountdown();
      showSvToast(context, 'A new code is on its way.');
      return;
    }
    final AuthFailure? inline = _route(
      context,
      outcome,
      mobile: widget.mobileNumber,
      retry: _resend,
    );
    if (inline != null) setState(() => _error = failureText(inline));
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String mm = (_secondsLeft ~/ 60).toString();
    final String ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    return EntryScaffold(
      title: 'Verify Your Mobile Number',
      subtitle:
          'We’ve sent a one-time verification code to '
          '${formatMobile(widget.mobileNumber)}.',
      tag: 'Parent',
      footer: EntryFooter(
        links: <(String, VoidCallback)>[
          entryHelpLink(context),
          (
            'Explore as Guest',
            () => EntryScope.of(context).actions.onExploreGuest(context),
          ),
        ],
      ),
      bottom: SvPill(
        label: 'Verify & Continue',
        height: 48,
        trailingIcon: Icons.arrow_forward_rounded,
        busy: _busy,
        onPressed: _verify,
      ),
      children: <Widget>[
        SvField(
          label: 'Enter the 6-digit code',
          controller: _code,
          autofocus: true,
          keyboardType: TextInputType.number,
          autofillHints: const <String>[AutofillHints.oneTimeCode],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _verify(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          helper: 'Enter the 6 digits from the SMS.',
          error: _error,
        ),
        const SizedBox(height: SvSpace.s8),
        Align(
          alignment: Alignment.centerLeft,
          child: _secondsLeft > 0
              ? Semantics(
                  label: 'Resend code available in $_secondsLeft seconds',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Text(
                      'Resend code in $mm:$ss',
                      style: SvType.action.copyWith(color: c.textSecondaryAa),
                    ),
                  ),
                )
              : SvTextAction(
                  label: _resending ? 'Sending…' : 'Resend OTP',
                  onPressed: _resending ? null : _resend,
                ),
        ),
        if (TestMode.enabled)
          TestCodeHint(
            key: ValueKey<int>(_sends),
            mobileNumber: widget.mobileNumber,
            onUse: (String code) => setState(() {
              _code.text = code;
              _error = null;
            }),
          ),
      ],
    );
  }
}

/// G04 Staff sign-in — teachers, admins and the owner.
class StaffSignInScreen extends StatefulWidget {
  const StaffSignInScreen({
    super.key,
    this.neutral = false,
    this.admin = false,
  });

  /// Reached from "Academy Admin": Stitch G11 wording.
  final bool admin;

  /// Test mode, reached from the Student role: "Sign in with email" instead
  /// of the staff wording (D92).
  final bool neutral;

  @override
  State<StaffSignInScreen> createState() => _StaffSignInScreenState();
}

class _StaffSignInScreenState extends State<StaffSignInScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _emailError;
  String? _formError;
  bool _busy = false;
  bool _resetting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final bool open = PreviewMode.openLogin;
    final bool emailOk = open || isValidEmail(_email.text);
    setState(() {
      _emailError = emailOk
          ? null
          : widget.neutral
          ? 'Enter your email.'
          : 'Enter your work email.';
      _formError = !open && emailOk && _password.text.isEmpty
          ? 'Enter your password.'
          : null;
    });
    if (!open && (!emailOk || _password.text.isEmpty)) return;
    setState(() => _busy = true);
    final AuthOutcome outcome = await EntryScope.of(context).auth
        .signInWithEmail(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    final AuthFailure? inline = _route(context, outcome, retry: _signIn);
    if (inline != null) setState(() => _formError = failureText(inline));
  }

  Future<void> _reset() async {
    if (!isValidEmail(_email.text)) {
      setState(
        () => _emailError = widget.neutral
            ? 'Enter your email, then tap Reset password.'
            : 'Enter your work email, then tap Reset password.',
      );
      return;
    }
    setState(() {
      _resetting = true;
      _emailError = null;
      _formError = null;
    });
    final AuthOutcome outcome = await EntryScope.of(context).auth
        .requestPasswordReset(_email.text.trim());
    if (!mounted) return;
    setState(() => _resetting = false);
    if (outcome is AuthFailure && outcome.kind == AuthFailureKind.offline) {
      _showOffline(context, _reset);
      return;
    }
    // Same message whatever the result, so the screen never confirms
    // whether an address has an account.
    showSvToast(
      context,
      'If this email is registered, a reset link is on its way.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: EntryScaffold(
        title: widget.neutral
            ? 'Student Sign-in'
            : widget.admin
            ? 'Admin Sign-in'
            : 'Teacher Sign-in',
        subtitle: widget.neutral
            ? 'Use the email the academy gave you.'
            : widget.admin
            ? 'Authorised academy administrators can sign in to manage '
                  'academy operations.'
            : 'Welcome back. Sign in to continue your teaching journey '
                  'with SaMaVeDa.',
        tag: widget.neutral
            ? 'Student'
            : widget.admin
            ? 'Operations'
            : 'Faculty',
        bottom: SvPill(
          label: 'Sign In',
          height: 48,
          trailingIcon: Icons.arrow_forward_rounded,
          busy: _busy,
          onPressed: _signIn,
        ),
        footer: EntryFooter(
          links: <(String, VoidCallback)>[entryHelpLink(context)],
        ),
        children: <Widget>[
          SvField(
            label: 'Registered Email Address',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[
              AutofillHints.username,
              AutofillHints.email,
            ],
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            error: _emailError,
          ),
          const SizedBox(height: SvSpace.s8),
          SvField(
            label: 'Password',
            controller: _password,
            obscureText: true,
            autofillHints: const <String>[AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signIn(),
            onChanged: (_) {
              if (_formError != null) setState(() => _formError = null);
            },
            error: _formError,
          ),
          const SizedBox(height: SvSpace.s4),
          Align(
            alignment: Alignment.centerLeft,
            child: SvTextAction(
              label: _resetting ? 'Sending…' : 'Forgot password?',
              onPressed: _resetting ? null : _reset,
            ),
          ),
        ],
      ),
    );
  }
}
