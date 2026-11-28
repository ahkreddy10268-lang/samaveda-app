import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../content/media_ref.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import 'replaceable_image.dart';

/// Logo slot + official name (the supplied logo, when present, replaces both).
///
/// Until the final logo is supplied ([logo] is null) the slot shows the Figma
/// placeholder mark. The slot is a fixed 28 pt square, so the real logo drops
/// in without layout changes. The name is never upper-cased: the mixed case
/// of "SaMaVeDa" is part of the name.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    required this.name,
    required this.color,
    this.logo,
  });

  /// Width / height of `saamaveda_logo.png`.
  static const double logoAspect = 1319 / 513;

  static const String placeholderMark = 'assets/brand/logo_placeholder.svg';

  final String name;
  final Color color;
  final MediaRef? logo;

  @override
  Widget build(BuildContext context) {
    final MediaRef? mark = logo;
    if (mark == null) {
      // Figma layout: placeholder mark and name in one row.
      return Semantics(
        label: name,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: AppSize.logoMark,
              child: SvgPicture.asset(
                placeholderMark,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: AppSpace.s),
            Flexible(
              child: Text(
                name,
                style: AppTypography.wordmark.copyWith(color: color),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
    // The supplied logo is the whole lockup: it already carries the name, so
    // no text is drawn. The official name stays as its screen-reader label.
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: AppSize.logoWide * logoAspect,
        height: AppSize.logoWide,
        child: ReplaceableImage(media: mark, fit: BoxFit.contain),
      ),
    );
  }
}
