import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../branches/data/branch_stitch.dart';
import '../data/demo_request_repository.dart';
import '../data/last_request_store.dart';
import '../domain/demo_request.dart';
import 'booking_result_screen.dart';
import 'widgets/booking_stitch.dart';

/// Step 3 — Review Your Demo Request (Google Stitch G37). Every section has
/// Edit; Send shows progress and cannot be sent twice. While no backend is
/// connected the page says so before sending.
class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({
    super.key,
    required this.request,
    required this.repository,
  });

  final DemoRequest request;
  final DemoRequestRepository repository;

  static const String title = 'Review Your Demo Request';
  static const String sendLabel = 'Send Demo Request';
  static const String previewTitle = 'Preview only';

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  bool _sending = false;

  Future<void> _send() async {
    if (_sending) return;
    setState(() => _sending = true);
    SvHaptics.medium();
    unawaited(Sound.cue(SoundCue.step3));
    SubmissionResult result;
    try {
      result = await widget.repository.submit(widget.request);
    } catch (_) {
      result = const DemoRequestFailed();
    }
    if (result case DemoRequestSubmitted(:final String reference)) {
      unawaited(Sound.cue(SoundCue.requestSent));
      // Convenience copy for My Journey; never delays the confirmation.
      unawaited(
        LastRequestStore.save(
          SentRequest.of(widget.request, reference, DateTime.now()),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _sending = false);
    final NavigatorState nav = Navigator.of(context);
    final Route<bool> route = guestRoute<bool>(
      builder: (_) =>
          BookingResultScreen(request: widget.request, result: result),
    );
    if (result is DemoRequestSubmitted) {
      // A sent request is final: Back must not return to the form.
      unawaited(nav.pushAndRemoveUntil(route, (Route<dynamic> r) => r.isFirst));
      return;
    }
    // "Try Again" on the result page pops with true and sends again.
    if (await nav.push(route) == true && mounted) await _send();
  }

  /// Back to step 1, keeping the details for the next pass.
  void _editChoices() {
    final NavigatorState nav = Navigator.of(context);
    nav.pop();
    nav.pop();
  }

  void _editDetails() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final DemoRequest r = widget.request;
    final String? address = BranchStitchContent.of(r.branchId ?? '')?.address;
    final List<(String, String)> choices = choiceRows(r);
    return BookingStitchPage(
      onBack: _editDetails,
      step: 3,
      stepLabel: 'Review Request',
      title: BookingReviewScreen.title,
      subtitle:
          'Please check your details before sending your request to '
          'SaMaVeDa.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: BookingReviewScreen.sendLabel,
            trailingIcon: Icons.send_rounded,
            busy: _sending,
            onPressed: _send,
          ),
          SvTextAction(label: 'Back to Edit Details', onPressed: _editDetails),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'Learning Preferences',
          onEdit: _editChoices,
          child: BookingRows(<(String, String)>[
            ...choices.take(3),
            if (address != null) ('Branch Address', address),
            ...choices.skip(3),
          ]),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Learner Details',
          onEdit: _editDetails,
          child: BookingRows(<(String, String)>[
            (
              r.bookingFor == BookingFor.myself
                  ? 'Full Name'
                  : "Learner's Full Name",
              r.learnerName,
            ),
            if (r.learnerAge case final int age) ("Learner's Age", '$age'),
            if (r.bookingFor == BookingFor.myChild)
              ('Parent / Guardian Name', r.contactName)
            else if (r.bookingFor == BookingFor.someoneElse)
              ('Your Name', r.contactName),
            if (r.experience case final Experience e) ('Experience', e.label),
          ]),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Contact Information',
          onEdit: _editDetails,
          child: BookingRows(<(String, String)>[
            ('Mobile Number', mobileLabel(r)),
            ('Email Address', r.email ?? 'Not given'),
          ]),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Additional Message',
          onEdit: _editDetails,
          child: Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              r.message ?? 'No message added.',
              style: SvType.body.copyWith(
                color: r.message == null ? c.textSecondaryAa : c.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingNotice(
          title: 'What Happens Next?',
          message:
              'Once your request is submitted, the academy will review your '
              'preferences and contact you about the next steps. Your '
              'preferred day and time are not a confirmed appointment. The '
              'academy must respond before your visit is confirmed.',
        ),
        if (!widget.repository.isLive) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          const BookingNotice(
            title: BookingReviewScreen.previewTitle,
            icon: Icons.cloud_off_outlined,
            warning: true,
            message:
                "Online booking isn't connected in this version of the app, "
                'so this request will not be sent.',
          ),
        ],
      ],
    );
  }
}
