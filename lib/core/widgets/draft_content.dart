import 'package:material_ui/material_ui.dart';

import '../content/media_ref.dart';

/// Content gated on verification.
///
/// [verified]: [child] renders as normal content in every build.
/// Unverified: only content-review builds render it, plainly with no badge
/// (owner decision 2026-11-28, D76); client and store builds render nothing.
class DraftContent extends StatelessWidget {
  const DraftContent({super.key, required this.child, this.verified = false});

  /// True when [policy] would render unverified content at all.
  static bool visible(BuildContext context, {bool verified = false}) =>
      verified || ContentPolicyScope.of(context).showPendingCopy;

  final bool verified;

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      visible(context, verified: verified) ? child : const SizedBox.shrink();
}
