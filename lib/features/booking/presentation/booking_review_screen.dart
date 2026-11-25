import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../data/demo_request_repository.dart';
import '../domain/demo_request.dart';
import 'booking_result_screen.dart';
import 'widgets/booking_ui.dart';

/// Step 3 — Review (Figma `screen-booking-review`, node 12652:22267).
///
/// Left out of Figma until approved: "Important Notes" (session length,
/// assessment claims) and the Terms & Privacy consent (no documents exist).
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

  static const String title = 'Review Your Request';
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
    SubmissionResult result;
    try {
      result = await widget.repository.submit(widget.request);
    } catch (_) {
      result = const DemoRequestFailed();
    }
    if (!mounted) return;
    setState(() => _sending = false);
    final NavigatorState nav = Navigator.of(context);
    final Route<void> route = MaterialPageRoute<void>(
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
      step: 2,
      title: BookingReviewScreen.title,
      subtitle: 'Check your details before sending.',
      ctaLabel: BookingReviewScreen.sendLabel,
      onCta: _send,
      busy: _sending,
      children: <Widget>[
        const SizedBox(height: AppSpace.xxl),
        BookingDetailsCard(
          title: 'Request Details',
          rows: requestRows(widget.request),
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
      ],
    );
  }
}

/// Label/value rows describing [r], shared by review and result.
List<(String, String)> requestRows(DemoRequest r) => <(String, String)>[
  ('Course', '${CourseCatalog.byId(r.courseId)?.name} · Free demo class'),
  ('Branch', '${BranchCatalog.byId(r.branchId)?.name}'),
  ('Schedule', 'Opens soon'),
  if (r.bookingFor == BookingFor.myChild) ...<(String, String)>[
    ('Learner', r.learnerFirstName ?? ''),
    ('Parent / guardian', r.contactName),
  ] else
    ('Name', r.contactName),
  ('Mobile', '+91 ${r.mobile.substring(0, 5)} ${r.mobile.substring(5)}'),
];
