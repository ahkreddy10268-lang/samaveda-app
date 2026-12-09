import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../booking/domain/contact_validation.dart';
import '../../discover/discover_routes.dart';
import '../data/identity_service.dart';
import '../data/preview_identity_service.dart';
import '../domain/session.dart';

/// After a successful sign-in, return to the app root, where the session
/// gate shows the right home for the account's role.
void _done(BuildContext context) =>
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);

/// Whether the person is signing in or activating a new account.
enum EntryMode { signIn, activate }

/// The account types behind the role chooser.
enum EntryRole {
  student(
    'Student',
    'Learning, practice and Musical Growth',
    Icons.music_note_outlined,
    AppRole.student,
  ),
  guardian(
    'Parent or guardian',
    'Sign in with your mobile number',
    Icons.family_restroom_outlined,
    AppRole.guardian,
  ),
  teacher(
    'Teacher',
    'Sign in with your academy email',
    Icons.school_outlined,
    AppRole.teacher,
  ),
  admin(
    'Admin or owner',
    'Academy administration',
    Icons.admin_panel_settings_outlined,
    AppRole.admin,
  );

  const EntryRole(this.title, this.subtitle, this.icon, this.previewRole);

  final String title;
  final String subtitle;
  final IconData icon;

  /// The role a local preview sign-in uses for this choice.
  final AppRole previewRole;
}

/// Role selection (Onboarding → Sign in, with Activate and Guest below it;
/// D58, D77). No
/// public registration: every account is created by the academy, so each
/// role leads to its own sign-in or its own activation explanation.
///
/// [service] is null in builds without a backend: every role then explains
/// that member sign-in is not open in this version.
class SignInScreen extends StatelessWidget {
  const SignInScreen({
    super.key,
    required this.service,
    this.mode = EntryMode.signIn,
    this.onGuest,
  });

  final IdentityService? service;
  final EntryMode mode;

  /// Shown as "Explore as a guest" when the person came from Welcome.
  final VoidCallback? onGuest;

  static const String title = 'Sign in';
  static const String activateTitle = 'Activate your account';

  void _choose(BuildContext context, EntryRole role) {
    final IdentityService? s = service;
    if (s case final PreviewIdentityService p) p.role.value = role.previewRole;
    final Widget page = switch ((role, mode, s)) {
      (EntryRole.student, _, _) => StudentAccessScreen(
        service: s,
        onGuest: onGuest,
      ),
      (_, _, null) => ActivationGuideScreen(role: role, service: null),
      (_, EntryMode.activate, final IdentityService svc) =>
        ActivationGuideScreen(role: role, service: svc),
      (EntryRole.guardian, _, final IdentityService svc) => PhoneSignInScreen(
        service: svc,
      ),
      (EntryRole.teacher, _, final IdentityService svc) => StaffSignInScreen(
        service: svc,
        title: 'Teacher sign-in',
      ),
      (EntryRole.admin, _, final IdentityService svc) => StaffSignInScreen(
        service: svc,
        title: 'Admin sign-in',
      ),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool activating = mode == EntryMode.activate;
    final VoidCallback? guest = onGuest;
    return DetailPage(
      title: activating ? activateTitle : title,
      subtitle: activating
          ? 'Accounts are created by SaMaVeDa Music Academy. Choose who you '
                'are to see how to start.'
          : 'Choose who you are. Accounts are set up by SaMaVeDa Music '
                'Academy.',
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        if (service is PreviewIdentityService) ...<Widget>[
          const PreviewNote(
            'Preview mode: any text signs in to the role you choose. Nothing '
            'is sent to the academy and no real access is granted.',
          ),
          const SizedBox(height: SvSpace.s16),
        ],
        for (final EntryRole r in EntryRole.values)
          NavRow(
            icon: r.icon,
            title: r.title,
            subtitle: activating ? _activateLine(r) : r.subtitle,
            onTap: () => _choose(context, r),
          ),
        if (guest != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          Text(
            'Just looking?',
            style: text.titleMedium?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: SvSpace.s8),
          NavRow(
            icon: Icons.explore_outlined,
            title: 'Guest',
            subtitle: 'Explore the academy without an account',
            onTap: guest,
          ),
        ],
        if (!activating) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          Text(
            'First time?',
            style: text.titleMedium?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: SvSpace.s8),
          NavRow(
            icon: Icons.key_outlined,
            title: activateTitle,
            subtitle: 'How parents, teachers and students get access',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SignInScreen(
                  service: service,
                  mode: EntryMode.activate,
                  onGuest: onGuest,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  static String _activateLine(EntryRole r) => switch (r) {
    EntryRole.student => 'Set up by the academy with your family',
    EntryRole.guardian => 'Use the mobile number given at admission',
    EntryRole.teacher => 'Accept your email invitation',
    EntryRole.admin => 'Created by the academy owner only',
  };
}

/// Gold-outlined note used only in local preview mode.
class PreviewNote extends StatelessWidget {
  const PreviewNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(SvSpace.s16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(SvRadius.xl),
      border: Border.all(color: SvColors.of(context).gold700),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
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

  /// Local preview: any non-empty text, no SMS (see `PreviewMode`).
  bool get _preview => widget.service is PreviewIdentityService;

  static String? _anyText(String? v) =>
      (v ?? '').trim().isEmpty ? 'Enter any text to preview' : null;

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      final String id = await widget.service.sendCode(
        _preview
            ? _phone.text.trim()
            : '+91${ContactValidation.normaliseMobile(_phone.text)!}',
      );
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
      subtitle: _preview
          ? 'Preview: enter any text. No code is sent.'
          : codeStep
          ? 'Enter the 6-digit code sent to +91 ${_phone.text.trim()}.'
          : "We'll send a one-time code to your mobile number.",
      ctaLabel: codeStep ? 'Verify and sign in' : 'Send code',
      busyLabel: codeStep ? 'Signing in…' : 'Sending…',
      busy: _busy,
      onCta: codeStep ? _verify : _send,
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        Form(
          key: _form,
          child: codeStep
              ? TextFormField(
                  key: const ValueKey<String>('code'),
                  controller: _code,
                  autofocus: true,
                  decoration: brandInputDecoration(context, 'One-time code'),
                  keyboardType: _preview
                      ? TextInputType.text
                      : TextInputType.number,
                  autofillHints: const <String>[AutofillHints.oneTimeCode],
                  inputFormatters: _preview
                      ? null
                      : <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                  validator: _preview
                      ? _anyText
                      : (String? v) => RegExp(r'^\d{6}$').hasMatch(v ?? '')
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
                  ).copyWith(prefixText: _preview ? null : '+91 '),
                  keyboardType: _preview
                      ? TextInputType.text
                      : TextInputType.phone,
                  autofillHints: const <String>[
                    AutofillHints.telephoneNumberNational,
                  ],
                  inputFormatters: _preview
                      ? null
                      : <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                          LengthLimitingTextInputFormatter(12),
                        ],
                  validator: _preview ? _anyText : ContactValidation.mobile,
                  onFieldSubmitted: (_) => _send(),
                ),
        ),
        if (_error case final String e) _ErrorText(e),
        if (codeStep) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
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
  const StaffSignInScreen({
    super.key,
    required this.service,
    this.title = 'Staff sign-in',
  });

  final IdentityService service;
  final String title;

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

  bool get _preview => widget.service is PreviewIdentityService;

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
      title: widget.title,
      subtitle: _preview
          ? 'Preview: any non-empty email and password.'
          : 'Use the work email the academy invited.',
      ctaLabel: _preview ? 'Sign in to preview' : 'Sign in',
      busyLabel: 'Signing in…',
      busy: _busy,
      onCta: _signIn,
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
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
                  validator: _preview
                      ? (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter any text to preview'
                            : null
                      : validateEmail,
                ),
                const SizedBox(height: SvSpace.s16),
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
            padding: const EdgeInsets.only(top: SvSpace.s12),
            child: Semantics(
              liveRegion: true,
              child: Text(n, style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
        const SizedBox(height: SvSpace.s8),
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
    padding: const EdgeInsets.only(top: SvSpace.s12),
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

/// Student entry (D59): student accounts are not open until the academy
/// approves its age and account rules, so this is a designed pending state
/// with useful ways forward — never a self-registration form.
class StudentAccessScreen extends StatelessWidget {
  const StudentAccessScreen({super.key, required this.service, this.onGuest});

  final IdentityService? service;
  final VoidCallback? onGuest;

  static const String pendingTitle = "Student accounts aren't open yet";

  @override
  Widget build(BuildContext context) {
    final IdentityService? s = service;
    final VoidCallback? guest = onGuest;
    return DetailPage(
      title: 'Student access',
      subtitle: 'Your learning, practice and Musical Growth in one place.',
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        const PendingFeatureCard(
          icon: Icons.lock_clock_outlined,
          title: pendingTitle,
          message:
              'The academy sets up each student account itself, together '
              'with your family. Until then, your parent or guardian can '
              'follow your classes from their account.',
          waitingFor: 'Opens when the academy approves student sign-in.',
        ),
        if (s case final PreviewIdentityService p) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          const PreviewNote(
            'Preview mode: sign in with a Student preview account '
            '(see the Student QA guide). No account is created and nothing '
            'is sent to the academy.',
          ),
          const SizedBox(height: SvSpace.s12),
          PillButton.filled(
            label: 'Student preview sign-in',
            onPressed: () {
              p.role.value = AppRole.student;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      StaffSignInScreen(service: p, title: 'Student sign-in'),
                ),
              );
            },
          ),
        ],
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Meanwhile'),
        const SizedBox(height: SvSpace.s12),
        if (s != null)
          NavRow(
            icon: Icons.family_restroom_outlined,
            title: 'Sign in as a parent',
            subtitle: 'Follow your child from a guardian account',
            onTap: () {
              if (s case final PreviewIdentityService p) {
                p.role.value = AppRole.guardian;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PhoneSignInScreen(service: s),
                ),
              );
            },
          ),
        NavRow(
          icon: Icons.storefront_outlined,
          title: 'Ask at your branch',
          subtitle: 'Find your SaMaVeDa branch',
          onTap: () => DiscoverRoutes.branches(context),
        ),
        if (guest != null)
          NavRow(
            icon: Icons.explore_outlined,
            title: 'Explore as a guest',
            subtitle: 'Courses, branches and events',
            onTap: guest,
          ),
      ],
    );
  }
}

/// How a parent, teacher or admin account starts (D60). Every step here is
/// what the existing backend actually does; there is no public sign-up.
class ActivationGuideScreen extends StatelessWidget {
  const ActivationGuideScreen({
    super.key,
    required this.role,
    required this.service,
  });

  final EntryRole role;

  /// Null in builds without a backend.
  final IdentityService? service;

  static const String notOpen =
      'Member sign-in is not available in this version of the app yet.';

  (String, List<String>, String, String) get _content => switch (role) {
    EntryRole.guardian => (
      'Activate a parent account',
      <String>[
        'At admission, the academy registers your mobile number.',
        'Sign in with that number and enter the one-time code we send.',
        "Your children appear once the academy links them to you.",
      ],
      "If your number isn't recognised, ask your branch to add it.",
      'Continue with mobile number',
    ),
    EntryRole.teacher => (
      'Accept your invitation',
      <String>[
        'The academy invites each teacher by work email.',
        'Open the link in the invitation email to set your password.',
        'Then sign in with that email and password.',
      ],
      "Didn't get the email? Use \"Set or reset your password\" on the "
          'sign-in screen, or ask the academy admin to invite you again.',
      'Go to teacher sign-in',
    ),
    EntryRole.admin || EntryRole.student => (
      'Admin access',
      <String>[
        'Admin accounts are created only by the academy owner.',
        'You receive an email to set your password.',
        'Sensitive actions ask for your password again.',
      ],
      'There is no public admin sign-up.',
      'Go to admin sign-in',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final (String title, List<String> steps, String help, String cta) =
        _content;
    final IdentityService? s = service;
    return DetailPage(
      title: title,
      subtitle: 'Accounts are created by SaMaVeDa Music Academy.',
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        for (int i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: text.labelLarge?.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: SvSpace.s4),
                    child: Text(steps[i], style: text.bodyMedium),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: SvSpace.s8),
        Text(
          help,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: SvSpace.s24),
        if (s == null)
          const PendingFeatureCard(
            icon: Icons.lock_clock_outlined,
            title: 'Sign-in opens soon',
            message: notOpen,
          )
        else
          PillButton.filled(
            label: cta,
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => role == EntryRole.guardian
                    ? PhoneSignInScreen(service: s)
                    : StaffSignInScreen(
                        service: s,
                        title: role == EntryRole.teacher
                            ? 'Teacher sign-in'
                            : 'Admin sign-in',
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
