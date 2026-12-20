import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_tokens.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../data/last_request_store.dart';

/// WhatsApp share (Figma `screen-whatsapp-confirmation`). Opens the
/// academy's WhatsApp chat with the message prefilled. Nothing is reported as sent: the app
/// cannot know whether the guest sends it.
abstract final class WhatsAppShare {
  /// WhatsApp brand green darkened so white text passes AA (5.0:1).
  static const Color green = Color(0xFF1A7F4B);

  static String message(SentRequest r) {
    final String course = CourseCatalog.byId(r.courseId)?.name ?? r.courseId;
    final String? branchId = r.branchId;
    final String where = branchId == null
        ? 'online'
        : 'at the ${BranchCatalog.byId(branchId)?.name ?? branchId} branch';
    final String? when = r.preference;
    return 'Hello SaMaVeDa Music Academy. I requested a free $course demo '
        'class $where'
        '${when == null ? '' : ' (preferred: $when)'}. '
        'My booking reference is ${r.reference}.';
  }

  static Uri uri(SentRequest r) => _uri(message(r));

  static Uri _uri(String text) => AcademyChannels.whatsApp(text);

  /// A general enquiry (Figma "Chat on WhatsApp" on My Journey, FAQ and
  /// Contact Us).
  static const String enquiry =
      'Hello SaMaVeDa Music Academy. I would like to know more about your '
      'classes.';

  static Future<void> show(BuildContext context, SentRequest r) =>
      _show(context, message(r));

  static Future<void> showEnquiry(BuildContext context) =>
      _show(context, enquiry);

  static Future<void> _show(BuildContext context, String text) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (BuildContext sheet) => _Sheet(message: text),
      );
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xxl,
          0,
          AppSpace.xxl,
          AppSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: WhatsAppShare.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chat_outlined, color: Colors.white),
              ),
            ),
            const SizedBox(height: AppSpace.m),
            Semantics(
              header: true,
              child: Text(
                'Share on WhatsApp',
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              "WhatsApp opens the academy's chat with this message. Nothing "
              'is sent until you send it there.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpace.l),
            Text(
              'Message preview',
              style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.xs),
            Container(
              padding: const EdgeInsets.all(AppSpace.l),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Text(message, style: text.bodyMedium),
            ),
            const SizedBox(height: AppSpace.l),
            FilledButton(
              onPressed: () async {
                final NavigatorState nav = Navigator.of(context);
                await ExternalLinks.open(
                  context,
                  WhatsAppShare._uri(message),
                  failure: "WhatsApp isn't available on this device.",
                );
                if (nav.mounted) nav.pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: WhatsAppShare.green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md + 2),
                ),
              ),
              child: const Text('Open WhatsApp'),
            ),
            const SizedBox(height: AppSpace.s),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
