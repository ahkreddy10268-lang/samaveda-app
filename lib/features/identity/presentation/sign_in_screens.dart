import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../booking/domain/contact_validation.dart';
import '../data/identity_service.dart';
import '../domain/session.dart';

/// After a successful sign-in, return to the app root, where the session
/// gate shows the right home for the account's role.
void _done(BuildContext context) =>
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);

/// Choose how to sign in. No public registration: accounts are created by
/// the academy (guardians by phone, staff by email invitation).
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key, required this.service});

  final IdentityService service;

  static const String title = 'Sign in';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s,
              AppSpace.s,
              AppSpace.l,
              AppSpace.xxl,
            ),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: BackSquareButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  background: scheme.surfaceContainer,
                  iconColor: scheme.primary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: text.displaySmall?.copyWith(
                          color: scheme.primary,
                          height: null,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Accounts are set up by SaMaVeDa Music Academy.',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    NavRow(
                      icon: Icons.family_restroom_outlined,
                      title: 'Parent or guardian',
                      subtitle: 'Sign in with your mobile number',
                      onTap: () => open(PhoneSignInScreen(service: service)),
                    ),
                    NavRow(
                      icon: Icons.badge_outlined,
                      title: 'Academy staff',
                      subtitle: 'Sign in with your work email',
                      onTap: () => open(StaffSignInScreen(service: service)),
                    ),
                    const SizedBox(height: AppSpace.l),
                    Text(
                      'Student access is arranged through the academy and '
                      'your parent or guardian.',
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Parent / guardian: mobile number → one-time code.
class PhoneSignInScreen extends StatefulWidget {
  const PhoneSignInScreen({super.key, required this.service});

  final IdentityService service;

  @override
  State<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends State<PhoneSignInScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  String? _verificationId;
  String? _error;
  bool _busy = false;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final String digits = ContactValidation.normaliseMobile(_phone.text)!;
    await _run(() async {
      final String id = await widget.service.sendCode('+91$digits');
      if (!mounted) return;
      setState(() {
        _verificationId = id;
        _code.clear();
        _resendIn = 30;
      });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
        if (!mounted || _resendIn <= 1) t.cancel();
        if (mounted) setState(() => _resendIn = (_resendIn - 1).clamp(0, 30));
      });
    });
  }

  Future<void> _verify() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      await widget.service.verifyCode(_verificationId!, _code.text.trim());
      if (mounted) _done(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool codeStep = _verificationId != null;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: 'Parent sign-in',
      subtitle: codeStep
          ? 'Enter the 6-digit code sent to +91 ${_phone.text.trim()}.'
          : "We'll send a one-time code to your mobile number.",
      ctaLabel: codeStep ? 'Verify and sign in' : 'Send code',
      busyLabel: codeStep ? 'Signing in…' : 'Sending…',
      busy: _busy,
      onCta: codeStep ? _verify : _send,
      children: <Widget>[
        const SizedBox(height: AppSpace.xxl),
        Form(
          key: _form,
          child: codeStep
              ? TextFormField(
                  key: const ValueKey<String>('code'),
                  controller: _code,
                  autofocus: true,
                  decoration: brandInputDecoration(context, 'One-time code'),
                  keyboardType: TextInputType.number,
                  autofillHints: const <String>[AutofillHints.oneTimeCode],
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (String? v) => RegExp(r'^\d{6}$').hasMatch(v ?? '')
                      ? null
                      : 'Enter the 6-digit code',
                  onFieldSubmitted: (_) => _verify(),
                )
              : TextFormField(
                  key: const ValueKey<String>('phone'),
                  controller: _phone,
                  decoration: brandInputDecoration(
                    context,
                    'Mobile number',
                  ).copyWith(prefixText: '+91 '),
                  keyboardType: TextInputType.phone,
                  autofillHints: const <String>[
                    AutofillHints.telephoneNumberNational,
                  ],
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  validator: ContactValidation.mobile,
                  onFieldSubmitted: (_) => _send(),
                ),
        ),
        if (_error case final String e) _ErrorText(e),
        if (codeStep) ...<Widget>[
          const SizedBox(height: AppSpace.m),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _verificationId = null),
                style: TextButton.styleFrom(foregroundColor: scheme.primary),
                child: const Text('Change number'),
              ),
              TextButton(
                onPressed: _busy || _resendIn > 0 ? null : _send,
                style: TextButton.styleFrom(foregroundColor: scheme.primary),
                child: Text(
                  _resendIn > 0 ? 'Resend in ${_resendIn}s' : 'Resend code',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Academy staff: work email + password, with password set/reset.
class StaffSignInScreen extends StatefulWidget {
  const StaffSignInScreen({super.key, required this.service});

  final IdentityService service;

  @override
  State<StaffSignInScreen> createState() => _StaffSignInScreenState();
}

class _StaffSignInScreenState extends State<StaffSignInScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _error;
  String? _notice;
  bool _busy = false;
  bool _obscure = true;

  static String? validateEmail(String? v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim())
      ? null
      : 'Enter a valid email address';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      await widget.service.signInStaff(_email.text.trim(), _password.text);
      if (mounted) _done(context);
    });
  }

  Future<void> _reset() async {
    final String? invalid = validateEmail(_email.text);
    if (invalid != null) {
      setState(() => _error = 'Enter your work email first.');
      return;
    }
    await _run(() async {
      await widget.service.sendPasswordReset(_email.text.trim());
      if (mounted) {
        setState(
          () => _notice =
              'If an account exists for this email, a link to set your '
              'password has been sent.',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: 'Staff sign-in',
      subtitle: 'Use the work email the academy invited.',
      ctaLabel: 'Sign in',
      busyLabel: 'Signing in…',
      busy: _busy,
      onCta: _signIn,
      children: <Widget>[
        const SizedBox(height: AppSpace.xxl),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: <Widget>[
                TextFormField(
                  controller: _email,
                  decoration: brandInputDecoration(context, 'Work email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const <String>[AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: AppSpace.l),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: brandInputDecoration(context, 'Password')
                      .copyWith(
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Show password' : 'Hide password',
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                  autofillHints: const <String>[AutofillHints.password],
                  validator: (String? v) =>
                      (v ?? '').isEmpty ? 'Enter your password' : null,
                  onFieldSubmitted: (_) => _signIn(),
                ),
              ],
            ),
          ),
        ),
        if (_error case final String e) _ErrorText(e),
        if (_notice case final String n)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.m),
            child: Semantics(
              liveRegion: true,
              child: Text(n, style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
        const SizedBox(height: AppSpace.s),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _busy ? null : _reset,
            style: TextButton.styleFrom(
              foregroundColor: scheme.primary,
              minimumSize: const Size(48, 48),
            ),
            child: const Text('Set or reset your password'),
          ),
        ),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.m),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}
