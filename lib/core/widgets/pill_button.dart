import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// Full-width 52 pt pill: the design system's [SvPill] (bp/PrimaryButton).
class PillButton extends StatelessWidget {
  const PillButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
  }) : style = SvPillStyle.filled;

  const PillButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
  }) : style = SvPillStyle.outlined;

  /// The guest demo CTA ("Book a Free Demo Class"): always the gold pill,
  /// wherever it appears (design decision D27).
  const PillButton.cta({
    super.key,
    required this.label,
    required this.onPressed,
  }) : style = SvPillStyle.gold;

  final String label;
  final VoidCallback? onPressed;
  final SvPillStyle style;

  @override
  Widget build(BuildContext context) =>
      SvPill(label: label, onPressed: onPressed, style: style);
}
