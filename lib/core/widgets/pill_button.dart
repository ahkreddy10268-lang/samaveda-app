import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Full-width 52 pt maroon pill (Figma `primary-btn` / `secondary-btn`,
/// onboarding 3, course detail sticky CTA, "Browse All Courses").
class PillButton extends StatelessWidget {
  const PillButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
  }) : filled = true,
       demo = false;

  const PillButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
  }) : filled = false,
       demo = false;

  /// The guest demo CTA ("Book a Free Demo Class"): always the gold pill,
  /// wherever it appears (design decision D27).
  const PillButton.cta({
    super.key,
    required this.label,
    required this.onPressed,
  }) : filled = true,
       demo = true;

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final bool demo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextStyle? text = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    const Size size = Size.fromHeight(52);
    final OutlinedBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md + 2),
    );
    return filled
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: demo
                  ? AppTokens.of(context).ctaBackground
                  : scheme.primary,
              foregroundColor: demo
                  ? AppTokens.of(context).ctaForeground
                  : scheme.onPrimary,
              minimumSize: size,
              shape: shape,
              textStyle: text,
              elevation: 0,
            ),
            child: Text(label, textAlign: TextAlign.center),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.primary,
              minimumSize: size,
              shape: shape,
              side: BorderSide(color: scheme.primary, width: 1.5),
              textStyle: text,
            ),
            child: Text(label, textAlign: TextAlign.center),
          );
  }
}
