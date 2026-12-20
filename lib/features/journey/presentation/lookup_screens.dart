import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/test_mode/test_mode.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../booking/domain/contact_validation.dart';
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../entry/test_sign_in_screen.dart';
import '../data/journey_repository.dart';
import '../domain/guest_request.dart';
import 'journey_screens.dart';

/// G44 — Find Your Demo Request: the mobile number used when booking.
/// Nothing is shown until the number is verified (G45).
class FindRequestScreen extends StatefulWidget {
  const FindRequestScreen({
    super.key,
    required this.repository,
    required this.links,
  });

  final JourneyRepository repository;
  final JourneyLinks links;

  static const String title = 'Find Your Demo Request';
  static const String findLabel = 'Find My Request';

  @override
  State<FindRequestScreen> createState() => _FindRequestScreenState();
}

class _FindRequestScreenState extends State<FindRequestScreen> {
  final TextEditingController _mobile = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final String? digits = ContactValidation.normaliseMobile(_mobile.text);
    if (digits == null) {
      SvHaptics.medium();
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() => _busy = true);
    try {
      final String id = await widget.repository.sendCode('+91$digits');
      if (!mounted) return;
      SvHaptics.light();
      await Navigator.of(context).push(
        guestRoute<void>(
          builder: (_) => VerifyRequestScreen(
            repository: widget.repository,
            links: widget.links,
            mobile: digits,
            verificationId: id,
          ),
        ),
      );
    } on JourneyException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool live = widget.repository.isLive;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: FindRequestScreen.title,
      subtitle:
          'Already submitted a demo request? Enter the mobile number you '
          'shared with SaMaVeDa to look it up.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: FindRequestScreen.findLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            busy: _busy,
            onPressed: live ? _find : null,
          ),
          SvTextAction(
            label: 'Call Academy (${AcademyChannels.phone})',
            onPressed: () => callAcademy(context),
          ),
        ],
      ),
      children: <Widget>[
        const BookingCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SvIconTile(Icons.phone_iphone_rounded),
              SizedBox(width: SvSpace.s12),
              Expanded(child: _Within()),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        SvField(
          label: 'Registered Mobile Number *',
          controller: _mobile,
          prefixText: '+91',
          keyboardType: TextInputType.phone,
          autofillHints: const <String>[AutofillHints.telephoneNumberNational],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9 -]')),
            LengthLimitingTextInputFormatter(12),
          ],
          enabled: live,
          error: _error,
          helper:
              'Your number will be used to look up a matching demo request.',
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _find(),
        ),
        const SizedBox(height: SvSpace.s16),
        if (!live)
          const BookingNotice(
            icon: Icons.cloud_off_outlined,
            warning: true,
            message:
                "Request lookup isn't connected in this version of the app. "
                'Call or WhatsApp the academy to ask about your request.',
          )
        else
          const BookingNotice(
            icon: Icons.lock_outline_rounded,
            message:
                'Request lookup requires mobile verification before any '
                'details are shown.',
          ),
        const SizedBox(height: SvSpace.s24),
        BookingCard(
          title: 'New to SaMaVeDa?',
          child: Align(
            alignment: Alignment.centerLeft,
            child: SvTextAction(
              label: 'Request a Free Demo',
              onPressed: widget.links.onBookDemo,
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Need help? Call ${AcademyChannels.phone}.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}

class _Within extends StatelessWidget {
  const _Within();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Your Request, Within Reach',
          style: SvType.title.copyWith(color: c.primary),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(
          'Use the mobile number provided when you submitted your demo '
          "request. We'll help you verify your identity before showing "
          'request details.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}

/// G45 — Verify Your Mobile Number. On success the guest's requests load
/// and the latest opens on its status timeline (G46).
class VerifyRequestScreen extends StatefulWidget {
  const VerifyRequestScreen({
    super.key,
    required this.repository,
    required this.links,
    required this.mobile,
    required this.verificationId,
    this.resendAfter = const Duration(seconds: 30),
  });

  final JourneyRepository repository;
  final JourneyLinks links;

  /// 10 digits.
  final String mobile;
  final String verificationId;
  final Duration resendAfter;

  static const String title = 'Verify Your Mobile Number';
  static const String verifyLabel = 'Verify & Continue';
  static const String noneFound = 'No Demo Request Found';

  @override
  State<VerifyRequestScreen> createState() => _VerifyRequestScreenState();
}

class _VerifyRequestScreenState extends State<VerifyRequestScreen> {
  final TextEditingController _code = TextEditingController();
  late String _id = widget.verificationId;
  Timer? _timer;
  late int _left = widget.resendAfter.inSeconds;
  String? _error;
  bool _busy = false;
  bool _none = false;
  int _sends = 0;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    _left = widget.resendAfter.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != 6) {
      SvHaptics.medium();
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.verifyCode(_id, _code.text);
      final List<GuestRequest> found = await widget.repository.myRequests();
      JourneySession.verified.value = found;
      if (!mounted) return;
      if (found.isEmpty) {
        setState(() => _none = true);
        return;
      }
      SvHaptics.success();
      unawaited(
        Navigator.of(context).pushReplacement(
          guestRoute<void>(
            builder: (_) => RequestStatusScreen(
              request: found.first,
              repository: widget.repository,
              links: widget.links,
            ),
          ),
        ),
      );
    } on JourneyException catch (e) {
      SvHaptics.medium();
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      _id = await widget.repository.sendCode('+91${widget.mobile}');
      if (!mounted) return;
      _code.clear();
      setState(() {
        _error = null;
        _sends++;
      });
      _tick();
      showSvToast(context, 'A new code is on its way.');
    } on JourneyException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String m = widget.mobile;
    if (_none) {
      return BookingStitchPage(
        onBack: () => Navigator.of(context).maybePop(),
        title: VerifyRequestScreen.noneFound,
        subtitle:
            'No demo request was made with +91 •••••• ${m.substring(6)}. '
            'If you used another number, look it up with that one.',
        bottom: SvPill(
          label: 'Request a Free Demo',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: widget.links.onBookDemo,
        ),
        children: const <Widget>[BookingHelpCard()],
      );
    }
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: VerifyRequestScreen.title,
      subtitle:
          'Enter the verification code sent to your registered mobile '
          'number to continue.',
      bottom: SvPill(
        label: VerifyRequestScreen.verifyLabel,
        trailingIcon: Icons.arrow_forward_rounded,
        busy: _busy,
        onPressed: _verify,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '+91 •••••• ${m.substring(6)}',
                style: SvType.title.copyWith(color: c.textPrimary),
              ),
            ),
            SvTextAction(
              label: 'Change Number',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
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
          error: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _verify(),
        ),
        const SizedBox(height: SvSpace.s8),
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                "Didn't receive a code?",
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ),
            if (_left > 0)
              Padding(
                padding: const EdgeInsets.all(SvSpace.s8),
                child: Text(
                  'Resend code in 00:${_left.toString().padLeft(2, '0')}',
                  style: SvType.action.copyWith(color: c.textSecondaryAa),
                ),
              )
            else
              SvTextAction(label: 'Resend Code', onPressed: _resend),
          ],
        ),
        if (TestMode.enabled)
          TestCodeHint(
            key: ValueKey<int>(_sends),
            mobileNumber: m,
            onUse: (String code) => setState(() => _code.text = code),
          ),
        const SizedBox(height: SvSpace.s16),
        const BookingNotice(
          icon: Icons.lock_outline_rounded,
          message:
              'Verification is required before viewing request status or '
              'details.',
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(
          title: 'Need help?',
          body: 'Call the academy if the code does not arrive.',
        ),
      ],
    );
  }
}
