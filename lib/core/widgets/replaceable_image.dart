import 'package:material_ui/material_ui.dart';

import '../content/media_ref.dart';
import '../theme/app_tokens.dart';

/// An image slot that can be filled later without touching layout.
///
/// Shows [media] when the active [ContentPolicy] allows it; otherwise (or if
/// the asset fails to load) a flat placeholder in [placeholderColor]. The
/// slot never changes size, so swapping in approved assets is a data change.
class ReplaceableImage extends StatelessWidget {
  const ReplaceableImage({
    super.key,
    required this.media,
    this.fit = BoxFit.cover,
    this.placeholderColor,
  });

  final MediaRef? media;
  final BoxFit fit;
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    final MediaRef? source = media;
    final Widget placeholder = ColoredBox(
      key: const ValueKey<String>('image-placeholder'),
      color: placeholderColor ?? AppTokens.of(context).imageSlot,
      child: const SizedBox.expand(),
    );
    if (source == null || !ContentPolicyScope.of(context).allows(source)) {
      return placeholder;
    }
    final bool decorative = source.semanticLabel.isEmpty;
    return Image.asset(
      source.assetPath,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: decorative ? null : source.semanticLabel,
      excludeFromSemantics: decorative,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
