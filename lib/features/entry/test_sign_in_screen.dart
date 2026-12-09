import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/backend/backend.dart';
import '../../core/test_mode/test_mode.dart';
import '../../design_system/design_system.dart';
import 'entry_contract.dart';
import 'entry_widgets.dart';
import 'sign_in_screens.dart' show failureText;

/// Test mode only (`TestMode.enabled`): one tap signs in as a seeded
/// emulator account. Parents go through the real phone-code flow; the code
/// is read from the Auth emulator and shown before it is entered.
class TestSignInScreen extends StatefulWidget {
  const TestSignInScreen({super.key});

  static const String title = 'Sign in as…';

  @override
  State<TestSignInScreen> createState() => _TestSignInScreenState();
}

class _TestSignInScreenState extends State<TestSignInScreen> {
  String? _status;
  bool _busy = false;

  Future<void> _signIn(TestAccount a) async {
    final AuthPort auth = EntryScope.of(context).auth;
    setState(() {
      _busy = true;
      _status = 'Signing in as ${a.label}…';
    });
    AuthOutcome outcome;
    if (a.email != null) {
      outcome = await auth.signInWithEmail(a.email!, TestMode.seedPassword);
    } else {
      outcome = await auth.sendPhoneCode(a.phone!);
      if (outcome is AuthCodeSent) {
        final String? code = await _waitForCode(a.phone!);
        if (!mounted) return;
        if (code == null) {
          outcome = const AuthFailure(
            AuthFailureKind.unknown,
            'no-emulator-code',
          );
        } else {
          setState(() => _status = 'Emulator code: $code · verifying…');
          outcome = await auth.verifyPhoneCode(code);
        }
      }
    }
    if (!mounted) return;
    if (outcome is AuthSignedIn) {
      // The session gate replaces this stack with the role home.
      EntryScope.of(context).actions.onSignedIn(context, outcome.role);
      return;
    }
    setState(() {
      _busy = false;
      _status = outcome is AuthFailure
          ? '${a.label}: ${failureText(outcome)}'
          : null;
    });
  }

  /// The emulator records the code a moment after "send"; poll briefly.
  Future<String?> _waitForCode(String phone) async {
    for (int i = 0; i < 10; i++) {
      final String? code = await TestMode.emulatorCode(phone);
      if (code != null) return code;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return EntryScaffold(
      title: TestSignInScreen.title,
      subtitle:
          'Test mode only. Seeded emulator accounts with synthetic data; '
          'never in a release build.',
      children: <Widget>[
        if (!Backend.enabled) ...<Widget>[
          const EntryNote(
            'The backend is off. Build with --dart-define=BACKEND=emulator '
            'and start the Firebase emulators.',
          ),
          entryGap,
        ],
        if (_status != null) ...<Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              _status!,
              style: SvType.bodyBold.copyWith(color: c.textPrimary),
            ),
          ),
          entryGap,
        ],
        for (final TestAccount a in TestMode.accounts) ...<Widget>[
          SvNavRow(
            title: a.label,
            subtitle: '${a.who} · ${a.email ?? formatMobile(a.phone!)}',
            icon: a.phone != null ? SvIcon.family : SvIcon.shield,
            onTap: _busy || !Backend.enabled ? null : () => _signIn(a),
          ),
          entryGap,
        ],
      ],
    );
  }
}

/// Test mode only: the Auth emulator's latest code for [mobileNumber], with
/// a tap to fill it in. Shows nothing when the backend is not the emulator.
class TestCodeHint extends StatefulWidget {
  const TestCodeHint({
    super.key,
    required this.mobileNumber,
    required this.onUse,
  });

  final String mobileNumber;
  final ValueChanged<String> onUse;

  @override
  State<TestCodeHint> createState() => _TestCodeHintState();
}

class _TestCodeHintState extends State<TestCodeHint> {
  String? _code;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final String? code = await TestMode.emulatorCode(widget.mobileNumber);
    if (mounted) {
      setState(() {
        _code = code;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Backend.mode != BackendMode.emulator) return const SizedBox.shrink();
    final String text = _loading
        ? 'Test mode · reading the emulator code…'
        : _code == null
        ? 'Test mode · no emulator code yet.'
        : 'Test mode · emulator code: $_code';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        EntryNote(text),
        Wrap(
          spacing: SvSpace.s16,
          children: <Widget>[
            if (_code != null)
              SvTextAction(
                label: 'Use this code',
                onPressed: () => widget.onUse(_code!),
              ),
            SvTextAction(
              label: 'Read again',
              onPressed: _loading ? null : _load,
            ),
          ],
        ),
      ],
    );
  }
}
