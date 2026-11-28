import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/guest_theme.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pill_button.dart';
import '../domain/demo_request.dart';
import '../data/last_request_store.dart';
import 'booking_review_screen.dart';
import 'whatsapp_sheet.dart';
import 'your_request_screen.dart';
import 'widgets/booking_ui.dart';

/// Outcome of sending (Figma `screen-booking-success` layout).
///
/// Only [DemoRequestSubmitted] reads as sent ("Request Received", with the
/// backend's reference). Not connected and failed results say plainly that
/// nothing was sent. Figma's "Booking Confirmed", guru name, WhatsApp
/// credentials and arrival advice are left out: no slot is booked and none
/// of that is verified. After a send it leads to Your Booking and the
/// WhatsApp share sheet.
class BookingResultScreen extends StatelessWidget {
  const BookingResultScreen({
    super.key,
    required this.request,
    required this.result,
  });

  final DemoRequest request;
  final SubmissionResult result;

  /// Set by the Guest tabs: Figma "Explore More Courses" leaves the flow on
  /// the Courses tab. Without it (other entry points) the button is "Done".
  static VoidCallback? exploreCourses;

  static const String receivedTitle = 'Request Received';
  static const String notSentTitle = 'Request Not Sent';
  static const String failedTitle = "We Couldn't Send Your Request";

  /// Leaves the booking flow, returning to the screen it was opened from.
  void _home(BuildContext context) =>
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final bool sent = result is DemoRequestSubmitted;
    final (IconData icon, String title, String message) = switch (result) {
      DemoRequestSubmitted() => (
        Icons.check,
        receivedTitle,
        'Your free demo class request has been sent to SaMaVeDa Music '
            'Academy. This is a request, not a booked class.',
      ),
      DemoRequestNotConnected() => (
        Icons.schedule_send_outlined,
        notSentTitle,
        "Online booking isn't connected yet, so this request was not sent "
            'and nothing was saved.',
      ),
      DemoRequestFailed() => (
        Icons.wifi_off_outlined,
        failedTitle,
        'Nothing was sent. Check your connection and try again.',
      ),
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: PopScope(
        // After a successful send, Back leaves the flow, never to the form.
        canPop: !sent,
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) _home(context);
        },
        child: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.l,
                AppSpace.x4l,
                AppSpace.l,
                AppSpace.xxl,
              ),
              children: <Widget>[
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sent ? scheme.primary : scheme.surfaceContainer,
                    ),
                    child: Icon(
                      icon,
                      size: 32,
                      color: sent ? tokens.iconOnBrand : scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.displaySmall?.copyWith(color: scheme.primary),
                  ),
                ),
                const SizedBox(height: AppSpace.s),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                BookingDetailsCard(
                  title: 'Booking Details',
                  rows: <(String, String)>[
                    if (result case DemoRequestSubmitted(:final reference))
                      ('Reference', reference),
                    ...requestRows(request),
                  ],
                ),
                const SizedBox(height: AppSpace.xxl),
                if (result case DemoRequestSubmitted(
                  :final reference,
                )) ...<Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'What happens next?',
                      style: text.titleLarge?.copyWith(color: scheme.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s),
                  // Figma checklist; true steps only (no guru, credentials
                  // or arrival claims). This is a request, not a booked class.
                  for (final String step in const <String>[
                    '1. The academy calls you on the mobile number you gave.',
                    '2. Together you confirm the date and time of your free '
                        'demo class.',
                    '3. Keep your reference to quote when they call.',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.s),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.check_box,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: AppSpace.s),
                          Expanded(
                            child: Text(
                              step,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpace.xl),
                  PillButton.filled(
                    label: 'View Your Booking',
                    onPressed: () => Navigator.of(context).push(
                      guestRoute<void>(
                        builder: (_) => YourRequestScreen(
                          request: SentRequest.of(
                            request,
                            reference,
                            DateTime.now(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.m),
                  FilledButton.icon(
                    onPressed: () => WhatsAppShare.show(
                      context,
                      SentRequest.of(request, reference, DateTime.now()),
                    ),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text('Chat on WhatsApp'),
                    style: FilledButton.styleFrom(
                      backgroundColor: WhatsAppShare.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: AppSpace.m),
                  PillButton.outlined(
                    label: exploreCourses == null
                        ? 'Done'
                        : 'Explore More Courses',
                    onPressed: () {
                      _home(context);
                      exploreCourses?.call();
                    },
                  ),
                ] else ...<Widget>[
                  PillButton.filled(
                    label: result is DemoRequestFailed
                        ? 'Try Again'
                        : 'Back to Review',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: AppSpace.m),
                  PillButton.outlined(
                    label: 'Done',
                    onPressed: () => _home(context),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
