import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';

import '../../../core/theme/app_tokens.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../data/demo_request_repository.dart';
import '../data/last_request_store.dart';
import '../domain/demo_request.dart';
import 'booking_result_screen.dart';
import 'widgets/booking_ui.dart';

/// Step 3 — Review (Figma `screen-booking-review`, node 12652:22267).
///
/// Important Notes keeps only the Figma note that is true ("No commitment
/// required"); the 30-minute length and guru-assessment notes are not
/// approved. The Terms & Privacy checkbox waits for the legal text.
/// "Confirm Booking" becomes "Send Request": no slot is being booked.
/// While no backend is connected the page says so before sending.
class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({
    super.key,
    required this.request,
    required this.repository,
  });

  final DemoRequest request;
  final DemoRequestRepository repository;

  static const String title = 'Review Your Booking';
  static const String sendLabel = 'Send Request';
  static const String previewTitle = 'Preview only';

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  bool _sending = false;

  Future<void> _send() async {
    if (_sending) return;
    setState(() => _sending = true);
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
    final Route<void> route = guestRoute<void>(
      builder: (_) =>
          BookingResultScreen(request: widget.request, result: result),
    );
    if (result is DemoRequestSubmitted) {
      // A sent request is final: Back must not return to the form.
      nav.pushAndRemoveUntil(route, (Route<dynamic> r) => r.isFirst);
    } else {
      nav.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return BookingPage(
      step: 4,
      title: BookingReviewScreen.title,
      subtitle: 'Check your details before sending.',
      ctaLabel: BookingReviewScreen.sendLabel,
      onCta: _send,
      busy: _sending,
      children: <Widget>[
        const SizedBox(height: AppSpace.xxl),
        BookingDetailsCard(
          title: 'Booking Details',
          rows: requestRows(widget.request),
        ),
        const SizedBox(height: AppSpace.l),
        const BookingNotice(
          icon: Icons.info_outline,
          title: 'Important Notes',
          message:
              'This is a request for a free demo class. No commitment '
              'required — explore at your pace. The academy confirms the '
              'date and time with you.',
        ),
        const SizedBox(height: AppSpace.l),
        if (!widget.repository.isLive)
          const BookingNotice(
            icon: Icons.info_outline,
            title: BookingReviewScreen.previewTitle,
            message:
                "Online booking isn't connected yet, so this request will "
                'not be sent.',
          ),
        const SizedBox(height: AppSpace.s),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              foregroundColor: scheme.primary,
              minimumSize: const Size(48, 48),
              textStyle: text.labelLarge?.copyWith(
                decoration: TextDecoration.underline,
              ),
            ),
            child: const Text('Change Details'),
          ),
        ),
        Center(
          child: TextButton(
            // Back past Details to the course, branch and schedule step;
            // contact details are kept for the next pass.
            onPressed: () {
              final NavigatorState nav = Navigator.of(context);
              nav.pop();
              nav.pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: scheme.primary,
              minimumSize: const Size(48, 48),
              textStyle: text.labelLarge?.copyWith(
                decoration: TextDecoration.underline,
              ),
            ),
            child: const Text('Change Course or Schedule'),
          ),
        ),
      ],
    );
  }
}

/// Label/value rows describing [r], shared by review and result.
List<(String, String)> requestRows(DemoRequest r) => <(String, String)>[
  (
    'Selected Course',
    '${CourseCatalog.byId(r.courseId)?.name} · Free demo class',
  ),
  ('Preferred Campus', '${BranchCatalog.byId(r.branchId)?.name}'),
  if (r.preferredDate case final DateTime d)
    ('Preferred date', dayLabel(d))
  else
    ('Schedule', 'The academy will confirm'),
  if (r.preferredTime case final PreferredTime t) ('Preferred time', t.label),
  if (r.bookingFor == BookingFor.myChild) ...<(String, String)>[
    ('Learner', r.learnerFirstName ?? ''),
    ('Parent / guardian', r.contactName),
  ] else
    ('Name', r.contactName),
  ('Mobile', '+91 ${r.mobile.substring(0, 5)} ${r.mobile.substring(5)}'),
];
