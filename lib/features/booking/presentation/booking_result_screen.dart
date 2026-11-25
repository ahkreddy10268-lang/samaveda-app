import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pill_button.dart';
import '../domain/demo_request.dart';
import 'booking_review_screen.dart';
import 'widgets/booking_ui.dart';

/// Outcome of sending (Figma `screen-booking-success` layout).
///
/// Only [DemoRequestSubmitted] reads as sent ("Request Received", with the
/// backend's reference). Not connected and failed results say plainly that
/// nothing was sent. Figma's "Booking Confirmed", guru name, WhatsApp
/// credentials and arrival advice are left out: no slot is booked and none
/// of that is verified.
class BookingResultScreen extends StatelessWidget {
  const BookingResultScreen({
    super.key,
    required this.request,
    required this.result,
  });

  final DemoRequest request;
  final SubmissionResult result;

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
            'Academy.',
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
                  title: 'Request Details',
                  rows: <(String, String)>[
                    if (result case DemoRequestSubmitted(:final reference))
                      ('Reference', reference),
                    ...requestRows(request),
                  ],
                ),
                const SizedBox(height: AppSpace.xxl),
                if (sent)
                  PillButton.filled(
                    label: 'Done',
                    onPressed: () => _home(context),
                  )
                else ...<Widget>[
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
