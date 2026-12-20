import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../data/last_request_store.dart';
import '../domain/demo_request.dart';
import 'your_request_screen.dart';
import 'widgets/booking_stitch.dart';

/// Outcome of sending (Google Stitch G38–G40). Only
/// [DemoRequestSubmitted] reads as sent (G38, with the backend's
/// reference). Not connected or unreachable is G39 "wasn't sent"; reached
/// but not stored is G40, "status unclear" when the call timed out.
/// Pops with `true` for Try Again so the review page sends again.
class BookingResultScreen extends StatefulWidget {
  const BookingResultScreen({
    super.key,
    required this.request,
    required this.result,
  });

  final DemoRequest request;
  final SubmissionResult result;

  /// Set by the Guest tabs: "View My Journey" and "Back to Guest Home"
  /// leave the flow onto those tabs. Without them (other entry points) the
  /// flow just closes, and My Journey opens Your Booking instead.
  static VoidCallback? viewJourney;
  static VoidCallback? goHome;

  static const String receivedTitle = 'Your Request Has Been Received!';
  static const String notSentTitle = "Your Request Wasn't Sent";
  static const String failedTitle = "We Couldn't Complete Your Request";

  @override
  State<BookingResultScreen> createState() => _BookingResultScreenState();
}

class _BookingResultScreenState extends State<BookingResultScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.result is DemoRequestSubmitted) {
      SvHaptics.success();
    } else {
      SvHaptics.medium();
    }
  }

  /// Leaves the booking flow, returning to the screen it was opened from.
  void _leave() =>
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);

  /// Result → review → details.
  void _editDetails() {
    final NavigatorState nav = Navigator.of(context);
    nav.pop();
    nav.pop();
  }

  void _retry() => Navigator.of(context).pop(true);

  @override
  Widget build(BuildContext context) {
    final bool sent = widget.result is DemoRequestSubmitted;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: PopScope(
        // After a successful send, Back leaves the flow, never to the form.
        canPop: !sent,
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) _leave();
        },
        child: switch (widget.result) {
          DemoRequestSubmitted(:final String reference) => _received(reference),
          DemoRequestFailed(:final bool unclear) => _failed(unclear),
          DemoRequestNotConnected() || DemoRequestUnreachable() => _notSent(),
        },
      ),
    );
  }

  List<(String, String)> get _summary => <(String, String)>[
    ("Learner's name", widget.request.learnerName),
    ...choiceRows(widget.request).where((r) => r.$1 != 'Who is learning'),
  ];

  Widget _received(String reference) {
    final SvColors c = SvColors.of(context);
    return BookingStitchPage(
      leading: const Center(child: _SuccessMark()),
      title: BookingResultScreen.receivedTitle,
      subtitle:
          'Thank you for your interest in SaMaVeDa Music Academy. Your '
          'demo request has been submitted for academy review.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'Back to Guest Home',
            onPressed: () {
              _leave();
              BookingResultScreen.goHome?.call();
            },
          ),
          SvTextAction(
            label: 'View My Journey',
            onPressed: () {
              final VoidCallback? journey = BookingResultScreen.viewJourney;
              if (journey == null) {
                Navigator.of(context).push(
                  guestRoute<void>(
                    builder: (_) => YourRequestScreen(
                      request: SentRequest.of(
                        widget.request,
                        reference,
                        DateTime.now(),
                      ),
                    ),
                  ),
                );
                return;
              }
              _leave();
              journey();
            },
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          child: Semantics(
            label: 'Request reference $reference',
            excludeSemantics: true,
            child: Column(
              children: <Widget>[
                Text(
                  'Request Reference',
                  style: SvType.label.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s4),
                SelectableText(
                  reference,
                  style: SvType.statNumber.copyWith(color: c.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Submitted Request Summary',
          child: BookingRows(_summary),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          message:
              'Your demo request has been received, but your visit is not yet '
              'confirmed. Please wait for the academy to contact you.',
        ),
        const SizedBox(height: SvSpace.s24),
        Semantics(
          header: true,
          child: Text(
            'What Happens Next?',
            style: SvType.h2.copyWith(color: c.primary),
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        for (final (int n, String title, String body)
            in const <(int, String, String)>[
              (
                1,
                'Request received',
                'Your demo request has reached the academy.',
              ),
              (
                2,
                'Academy review',
                'The academy will review your learning preferences and contact '
                    'details.',
              ),
              (
                3,
                'Follow-up',
                'The academy will contact you to discuss the next steps.',
              ),
            ])
          SvEntrance(
            index: n,
            child: Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: n == 1 ? c.accent : c.surface,
                    child: Text(
                      '$n',
                      style: SvType.label.copyWith(
                        color: n == 1 ? c.onBrand : c.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: SvType.title.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          body,
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: SvSpace.s12),
        const BookingHelpCard(),
      ],
    );
  }

  Widget _notSent() {
    final SvColors c = SvColors.of(context);
    final bool preview = widget.result is DemoRequestNotConnected;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).pop(),
      leading: Center(child: _StatusMark(color: c.gold700)),
      title: BookingResultScreen.notSentTitle,
      subtitle: preview
          ? "Online booking isn't connected in this version of the app, so "
                'nothing was sent or saved.'
          : "We couldn't send your demo request right now. Your entered "
                'details and preferences are still available so you can try '
                'again.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'Try Again',
            icon: Icons.refresh_rounded,
            onPressed: _retry,
          ),
          SvTextAction(label: 'Edit Your Details', onPressed: _editDetails),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'What Happened?',
          child: Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              preview
                  ? 'This version of the app is not connected to the academy, '
                        'so requests cannot be submitted from it. Call or '
                        'WhatsApp ${AcademyChannels.phone} instead.'
                  : 'Your request could not be submitted because the '
                        'connection or submission service was unavailable.',
              style: SvType.body.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Saved Request Details',
          trailing: const SvChip(
            label: 'Not submitted',
            tone: SvChipTone.warning,
          ),
          child: BookingRows(_summary),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingHelpCard(
          title: 'Need Help?',
          body:
              'Contact the academy if you need assistance with your '
              'request.',
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          message:
              'Your preferred timing is not reserved. Please wait for the '
              'academy to respond before treating a visit as confirmed.',
        ),
      ],
    );
  }

  Widget _failed(bool unclear) {
    final SvColors c = SvColors.of(context);
    return BookingStitchPage(
      onBack: () => Navigator.of(context).pop(),
      leading: Center(child: _StatusMark(color: c.errorAa)),
      title: BookingResultScreen.failedTitle,
      subtitle:
          'Something went wrong while processing your demo request. '
          "Let's make sure you know what happened before trying again.",
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'Review and Try Again',
            icon: Icons.refresh_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: SvSpace.s8),
          SvPill(
            label: 'Contact Academy — ${AcademyChannels.phone}',
            icon: Icons.call_outlined,
            style: SvPillStyle.outlined,
            onPressed: () => callAcademy(context),
          ),
          SvTextAction(label: 'Edit My Details', onPressed: _editDetails),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'Submission Status',
          trailing: SvChip(
            label: unclear ? 'Status Unclear' : 'Not Submitted',
            tone: unclear ? SvChipTone.warning : SvChipTone.error,
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              unclear
                  ? 'We could not confirm whether the academy received your '
                        'request. Call the academy before sending it again.'
                  : 'Your request was not accepted. Your details are '
                        'available so you can review and try again.',
              style: SvType.body.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Saved Form Information',
          trailing: const SvChip(label: 'Not accepted', tone: SvChipTone.error),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: SvSpace.s8),
              Text(
                'These details are saved on this device only and have not '
                'been confirmed as received by the academy.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              BookingRows(<(String, String)>[
                ..._summary.take(2),
                ('Learner type', widget.request.bookingFor.label),
                ..._summary.skip(2),
              ]),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          message:
              'Your preferred branch and timing are not reserved. A visit is '
              'confirmed only after the academy responds.',
        ),
      ],
    );
  }
}

/// Success "wow" moment: the check grows in with a soft overshoot.
class _SuccessMark extends StatelessWidget {
  const _SuccessMark();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: m.celebration,
      curve: Curves.elasticOut,
      builder: (_, double v, Widget? child) =>
          Transform.scale(scale: v, child: child),
      child: Container(
        width: SvSpace.s64 + SvSpace.s8,
        height: SvSpace.s64 + SvSpace.s8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.successAa),
        child: Icon(Icons.check_rounded, size: 40, color: c.white),
      ),
    );
  }
}

class _StatusMark extends StatelessWidget {
  const _StatusMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      width: SvSpace.s64,
      height: SvSpace.s64,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.iconTile),
      child: Icon(Icons.info_outline_rounded, size: 32, color: color),
    );
  }
}
