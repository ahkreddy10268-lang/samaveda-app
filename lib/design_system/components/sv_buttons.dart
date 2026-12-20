import 'package:material_ui/material_ui.dart';

import '../tokens/sv_colors.dart';
import '../tokens/sv_haptics.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';

/// Scales its child to `pressScale` (0.97) while pressed: 100 ms in, back
/// on release. Confirms the touch landed. No effect under Reduce Motion.
class SvPressScale extends StatefulWidget {
  const SvPressScale({super.key, required this.child, required this.enabled});

  final Widget child;
  final bool enabled;

  @override
  State<SvPressScale> createState() => _SvPressScaleState();
}

class _SvPressScaleState extends State<SvPressScale> {
  bool _down = false;

  void _set(bool v) {
    if (widget.enabled && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final SvMotion m = SvMotion.of(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? m.pressScale : 1,
        duration: m.fast,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// [ghost]: Stitch secondary on maroon — clear fill, ivory outline.
enum SvPillStyle { filled, outlined, gold, ghost }

/// bp/Pill — the app's button. 52 high, full radius, 24 side padding.
/// [expand] stretches to the parent width (320 in the Figma frames).
class SvPill extends StatelessWidget {
  const SvPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = SvPillStyle.filled,
    this.expand = true,
    this.height = 52,
    this.destructive = false,
    this.busy = false,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final SvPillStyle style;
  final bool expand;
  final double height;

  /// Destructive tone in error-aa: filled (dialog action, white-role text),
  /// or with [SvPillStyle.outlined] an error-aa outline and label.
  final bool destructive;

  /// Optional 18 px leading icon, in the label colour.
  final IconData? icon;

  /// Optional 18 px trailing icon (Stitch "Next →").
  final IconData? trailingIcon;

  /// Shows a progress indicator and ignores taps while a request runs.
  final bool busy;

  Widget _label(Color color) {
    final Widget text = Text(
      label,
      textAlign: TextAlign.center,
      style: SvType.button.copyWith(color: color),
    );
    final IconData? i = icon;
    final IconData? t = trailingIcon;
    if (i == null && t == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (i != null) ...<Widget>[
          Icon(i, size: 18, color: color),
          const SizedBox(width: SvSpace.s8),
        ],
        Flexible(child: text),
        if (t != null) ...<Widget>[
          const SizedBox(width: SvSpace.s8),
          Icon(t, size: 18, color: color),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool enabled = onPressed != null && !busy;
    // Submit and confirm (filled, gold) answer with a light haptic; quiet
    // secondary (outlined) actions do not (motion guide §8).
    final VoidCallback? tap = enabled
        ? () {
            if (style != SvPillStyle.outlined) SvHaptics.light();
            onPressed!();
          }
        : null;
    final (Color bg, Color fg, BorderSide side) = switch (style) {
      SvPillStyle.outlined when destructive => (
        Colors.transparent,
        c.errorAa,
        BorderSide(color: c.errorAa, width: 1.5),
      ),
      _ when destructive => (c.errorAa, c.white, BorderSide.none),
      SvPillStyle.filled => (c.brandFill, c.onBrand, BorderSide.none),
      // Stitch gold CTA: antique gold, maroon label.
      SvPillStyle.gold => (c.accentOnBrand, c.heroFill, BorderSide.none),
      SvPillStyle.ghost => (
        Colors.transparent,
        c.onBrand,
        BorderSide(color: c.onBrand.withValues(alpha: 0.6)),
      ),
      // Stitch secondary: ivory fill, sand border, maroon label.
      SvPillStyle.outlined => (
        c.white,
        c.primary,
        BorderSide(color: c.divider),
      ),
    };
    final Widget button = Material(
      color: enabled || busy ? bg : c.surface,
      shape: StadiumBorder(
        side: enabled || busy
            ? side
            : BorderSide(color: c.neutral300, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: expand ? double.infinity : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SvSpace.s24),
            child: Center(
              widthFactor: expand ? null : 1,
              child: busy
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  : _label(enabled ? fg : c.textSecondaryAa),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      excludeSemantics: true,
      label: busy ? '$label, in progress' : label,
      onTap: tap,
      child: SvPressScale(enabled: enabled, child: button),
    );
  }
}

/// Text action (AppBar action, SectionHeader "View all"): gold-700 text
/// with a 44 px hit area.
class SvTextAction extends StatelessWidget {
  const SvTextAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      // Its own node, so it is never merged into a nearby heading.
      container: true,
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(SvRadius.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SvTarget.min,
            minWidth: SvTarget.min,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SvSpace.s8),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                // Disabled reads as secondary text, not as an action.
                style: (style ?? SvType.button).copyWith(
                  color: onPressed == null
                      ? c.textSecondaryAa
                      : style?.color ?? c.gold700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small pill: a selectable choice (brand fill when [selected]) or a
/// secondary control. 48 high; selection is announced, not colour only.
class SvChoice extends StatelessWidget {
  const SvChoice({
    super.key,
    required this.label,
    this.selected,
    this.icon,
    required this.onTap,
  });

  final String label;
  final bool? selected;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool on = selected ?? false;
    final Color fg = on
        ? c.onBrand
        : onTap == null
        ? c.textSecondary
        : c.primary;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: on ? c.brandFill : c.surface,
        shape: StadiumBorder(
          side: BorderSide(color: on ? c.brandFill : c.divider),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: SvSpace.s48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: SvSpace.s4),
                  ],
                  Flexible(
                    child: Text(label, style: SvType.label.copyWith(color: fg)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
