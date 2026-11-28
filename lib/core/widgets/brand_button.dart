import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Primary pill CTA (Figma "Book FREE Demo Class" frame).
///
/// 44 pt visual height as designed; the hit area is padded to 48 dp so it
/// meets Android's touch-target guideline without changing the look.
class BrandButton extends StatelessWidget {
  const BrandButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = AppTokens.of(context);
    final TextStyle? labelStyle = Theme.of(context).textTheme.labelLarge;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: tokens.ctaBackground,
        foregroundColor: tokens.ctaForeground,
        minimumSize: const Size(0, AppSize.ctaHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        shape: const StadiumBorder(),
        textStyle: labelStyle,
        tapTargetSize: MaterialTapTargetSize.padded,
        elevation: 0,
      ),
      child: Text(label),
    );
  }
}

/// Text action beside a section title (Figma "View All").
///
/// Displays upper-case as designed; screen readers get [semanticLabel].
class SectionAction extends StatelessWidget {
  const SectionAction({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = AppTokens.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: tokens.link,
        textStyle: Theme.of(context).textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
        minimumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Text(label.toUpperCase(), semanticsLabel: semanticLabel),
    );
  }
}
