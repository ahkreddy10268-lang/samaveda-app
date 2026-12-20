import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/draft_content.dart';

import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/section_header.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../data/last_request_store.dart';
import 'whatsapp_sheet.dart';
import 'widgets/booking_ui.dart';

/// Your Booking (Figma `screen-booking-manage`), for a request this device
/// sent. Shows what exists: the server reference, the choices and their
/// status ("received", not "confirmed"). No guru, session length or tips:
/// none is assigned or approved. Reschedule and cancel are not supported by
/// the backend, so the page says how to change a request instead of showing
/// buttons that do nothing.
class YourRequestScreen extends StatelessWidget {
  const YourRequestScreen({super.key, required this.request});

  final SentRequest request;

  static const String title = 'Your Booking';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final SentRequest r = request;
    final String? branchId = r.branchId;
    final Branch? branch = branchId == null
        ? null
        : BranchCatalog.byId(branchId);
    final String area = '${branch?.name ?? branchId}, Hyderabad';
    final String? designAddress =
        (branch?.fullAddress ?? branch?.shortAddress)?.value;
    return DetailPage(
      title: title,
      subtitle: 'Free demo class request',
      children: <Widget>[
        const SizedBox(height: AppSpace.l),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.l,
            vertical: AppSpace.m,
          ),
          decoration: BoxDecoration(
            color: AppTokens.of(context).ctaBackground.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.mark_email_read_outlined, color: scheme.primary),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Text(
                  'Request received · not yet confirmed',
                  style: text.labelLarge?.copyWith(color: scheme.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.l),
        BookingDetailsCard(
          title: 'Request Details',
          rows: <(String, String)>[
            ('Reference', r.reference),
            (
              'Course',
              '${CourseCatalog.byId(r.courseId)?.name ?? r.courseId} · '
                  'Free demo class',
            ),
            ('Branch', branch?.name ?? branchId ?? 'Online'),
            if (r.preference case final String p) ('Preferred', p),
            ('Sent', dayLabel(r.sentAt)),
          ],
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'What happens next'),
        const SizedBox(height: AppSpace.s),
        for (final String step in <String>[
          'The academy reviews your request.',
          'They contact you on the mobile number you gave to confirm the '
              'date, time and where you will learn.',
          'Quote your reference, ${r.reference}, whenever you speak to them.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpace.s),
                Expanded(child: Text(step, style: text.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.xl),
        if (branchId != null) ...<Widget>[
          const SectionHeader(title: 'Location'),
          const SizedBox(height: AppSpace.s),
          if (designAddress != null) ...<Widget>[
            Text(designAddress, style: text.bodyMedium),
            if (!DraftContent.visible(context)) ...<Widget>[
              const SizedBox(height: AppSpace.xs),
              const HomeTag('Address awaiting academy confirmation'),
            ],
            const SizedBox(height: AppSpace.m),
          ],
          OutlinedButton.icon(
            onPressed: () => ExternalLinks.open(
              context,
              ExternalLinks.mapsSearch(area),
              failure: "Couldn't open Maps on this device.",
            ),
            icon: const Icon(Icons.map_outlined, size: 18),
            label: Text('Open ${branch?.name ?? 'branch'} in Maps'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: scheme.primary,
              side: BorderSide(color: scheme.primary),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Change or cancel'),
        const SizedBox(height: AppSpace.s),
        Text(
          "Rescheduling and cancelling in the app aren't available yet. "
          'When the academy contacts you, tell them what you would like to '
          'change and quote your reference.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpace.xxl),
        FilledButton.icon(
          onPressed: () => WhatsAppShare.show(context, r),
          icon: const Icon(Icons.chat_outlined),
          label: const Text('Share on WhatsApp'),
          style: FilledButton.styleFrom(
            backgroundColor: WhatsAppShare.green,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
      ],
    );
  }
}
