import 'package:material_ui/material_ui.dart';

import '../content/media_ref.dart';
import '../theme/app_tokens.dart';

/// Content gated on verification.
///
/// [verified]: [child] renders as normal content in every build.
/// Unverified: only content-review builds render it, inside a red frame
/// labelled "DRAFT · NOT VERIFIED"; client and store builds render nothing.
class DraftContent extends StatelessWidget {
  const DraftContent({super.key, required this.child, this.verified = false});

  /// True when [policy] would render unverified content at all.
  static bool visible(BuildContext context, {bool verified = false}) =>
      verified || ContentPolicyScope.of(context).showPendingCopy;

  final bool verified;

  static const String label = 'Draft · not verified';

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (verified) return child;
    if (!ContentPolicyScope.of(context).showPendingCopy) {
      return const SizedBox.shrink();
    }
    final Color mark = Theme.of(context).colorScheme.error;
    return Semantics(
      container: true,
      label: 'Draft content, not verified by the academy',
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: mark),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: mark,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.sm - 1),
                    bottomRight: Radius.circular(AppRadius.sm),
                  ),
                ),
                child: Text(
                  label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onError,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(AppSpace.s), child: child),
          ],
        ),
      ),
    );
  }
}
