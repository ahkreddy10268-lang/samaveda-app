import 'package:material_ui/material_ui.dart';

import '../icons/sv_icons.dart';
import '../tokens/sv_colors.dart';
import '../tokens/sv_haptics.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';
import 'sv_buttons.dart';

/// Tappable surface tile shared by the row components.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.child,
    required this.radius,
    this.onTap,
    this.color,
    this.border,
    this.semanticLabel,
  });

  final Widget child;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final BorderSide? border;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    // Stitch card: ivory fill, sand border, charcoal/5 shadow.
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ?? BorderSide(color: c.divider),
    );
    Widget tile = Material(
      color: color ?? c.white,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: child,
          ),
        ),
      ),
    );
    tile = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: SvShadow.card,
      ),
      child: tile,
    );
    if (onTap != null) tile = SvPressScale(enabled: true, child: tile);
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: tile,
    );
  }
}

class _TwoLines extends StatelessWidget {
  const _TwoLines({
    required this.title,
    required this.titleStyle,
    this.subtitle,
    this.subtitleStyle,
  });

  final String title;
  final TextStyle titleStyle;
  final String? subtitle;
  final TextStyle? subtitleStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(title, style: titleStyle),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(subtitle!, style: subtitleStyle),
        ],
      ],
    );
  }
}

/// bp/InitialsDisc — 48 brand-fill circle, accent letter.
class SvInitialsDisc extends StatelessWidget {
  const SvInitialsDisc(this.letter, {super.key, this.size = 48});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.brandFill, shape: BoxShape.circle),
        child: Text(
          letter.characters.isEmpty
              ? ''
              : letter.characters.first.toUpperCase(),
          style: SvType.sectionTitle.copyWith(
            color: c.accentOnBrand,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// bp/NavRow — surface, radius 16, 40 brand-fill disc with a 20 icon,
/// rowTitle + meta, chevron. Min 70 high.
class SvNavRow extends StatelessWidget {
  const SvNavRow({
    super.key,
    required this.title,
    this.icon = SvIcon.chevron,
    required this.onTap,
    this.subtitle,
    this.iconData,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final SvIcon icon;

  /// A Lucide or Material glyph instead of [icon], same 20 px accent.
  final IconData? iconData;
  final VoidCallback? onTap;

  /// Replaces the chevron (a menu, a count, a second action).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return _Tile(
      radius: SvRadius.xl,
      onTap: onTap,
      semanticLabel: subtitle == null ? title : '$title. $subtitle',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.iconTile,
                borderRadius: BorderRadius.circular(SvRadius.md),
              ),
              child: iconData == null
                  ? SvIconView(icon, size: 20, color: c.accent)
                  : Icon(iconData, size: 20, color: c.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _TwoLines(
                title: title,
                titleStyle: SvType.title.copyWith(color: c.textPrimary),
                subtitle: subtitle,
                subtitleStyle: SvType.meta.copyWith(color: c.textSecondaryAa),
              ),
            ),
            const SizedBox(width: 14),
            trailing ??
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: c.divider),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: c.textSecondaryAa,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// bp/PersonRow — surface, radius 20, InitialsDisc, personName + meta,
/// chevron. Names in the design file are sample data ("Testchild").
class SvPersonRow extends StatelessWidget {
  const SvPersonRow({
    super.key,
    required this.name,
    required this.meta,
    required this.onTap,
  });

  final String name;
  final String meta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return _Tile(
      radius: 20,
      onTap: onTap,
      semanticLabel: '$name. $meta',
      child: Row(
        children: <Widget>[
          SvInitialsDisc(name),
          const SizedBox(width: 14),
          Expanded(
            child: _TwoLines(
              title: name,
              titleStyle: SvType.personName.copyWith(color: c.primary),
              subtitle: meta,
              subtitleStyle: SvType.meta.copyWith(color: c.textSecondaryAa),
            ),
          ),
          if (onTap != null) ...<Widget>[
            const SizedBox(width: 14),
            SvIconView(SvIcon.chevron, size: 20, color: c.iconInactive),
          ],
        ],
      ),
    );
  }
}

/// bp/InfoRow — label left, value right, 12 vertical padding. Use only for
/// short values; [SvNote] takes anything longer than about 20 characters.
class SvInfoRow extends StatelessWidget {
  const SvInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    // Long values, or large text, stack so they wrap instead of overflowing.
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    if (value.length * scale > 20) return SvNote(label: label, value: value);
    final TextStyle valueStyle = SvType.bodyBold.copyWith(
      height: 19 / 14,
      color: c.textPrimary,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double width = (TextPainter(
          text: TextSpan(text: value, style: valueStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout()).width;
        // Narrow screens: stack rather than overflow or crush the label.
        if (width + SvSpace.s12 + 80 > box.maxWidth) {
          return SvNote(label: label, value: value);
        }
        return _row(c, valueStyle);
      },
    );
  }

  Widget _row(SvColors c, TextStyle valueStyle) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SvSpace.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: SvType.infoLabel.copyWith(color: c.textSecondaryAa),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Text(value, style: valueStyle),
          ],
        ),
      ),
    );
  }
}

/// Stacked note: caption label over a body-bold value. Replaces InfoRow for
/// long values so they wrap instead of breaking into a letter stack.
class SvNote extends StatelessWidget {
  const SvNote({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SvSpace.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s4),
            Text(value, style: SvType.bodyBold.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}

/// bp/GrowthRow — name left, status right, divider below.
class SvGrowthRow extends StatelessWidget {
  const SvGrowthRow({
    super.key,
    required this.title,
    required this.status,
    this.onTap,
  });

  final String title;
  final String status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: onTap != null,
      label: '$title. $status',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: SvSpace.s12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.divider)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: SvType.rowTitle.copyWith(color: c.primary),
                ),
              ),
              const SizedBox(width: SvSpace.s12),
              Flexible(
                child: Text(
                  status,
                  textAlign: TextAlign.end,
                  style: SvType.label.copyWith(color: c.textSecondaryAa),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switch drawn to the Figma bp/Switch: 52 × 32, radius 16, 24 knob.
/// On: brand-fill track, on-brand knob. Off: white-role track, inactive
/// outline and knob. The knob slides 200 ms.
class SvSwitch extends StatelessWidget {
  const SvSwitch({super.key, required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return AnimatedContainer(
      duration: m.normal,
      curve: SvMotion.emphasized,
      width: 52,
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: value ? c.brandFill : c.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? c.brandFill : c.iconInactive,
          width: 1.5,
        ),
      ),
      child: AnimatedAlign(
        duration: m.normal,
        curve: SvMotion.emphasized,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: value ? c.onBrand : c.iconInactive,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// bp/ToggleRow — surface, radius 12, caption title + helper, switch.
/// The whole row toggles; it reads as a switch to screen readers.
class SvToggleRow extends StatelessWidget {
  const SvToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.helper,
  });

  final String title;
  final String? helper;
  final bool value;
  final ValueChanged<bool>? onChanged;

  void _toggle() {
    SvHaptics.select();
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: helper == null ? title : '$title. $helper',
      excludeSemantics: true,
      onTap: onChanged == null ? null : _toggle,
      child: _Tile(
        radius: SvRadius.lg,
        onTap: onChanged == null ? null : _toggle,
        child: Row(
          children: <Widget>[
            Expanded(
              child: _TwoLines(
                title: title,
                titleStyle: SvType.caption.copyWith(color: c.textPrimary),
                subtitle: helper,
                subtitleStyle: SvType.caption.copyWith(
                  color: c.textSecondaryAa,
                ),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            SvSwitch(value: value),
          ],
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.on, required this.onColor});

  final bool on;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return AnimatedContainer(
      duration: m.normal,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: on ? onColor : c.white,
        shape: BoxShape.circle,
        border: on ? null : Border.all(color: c.iconInactive, width: 1.5),
      ),
      child: AnimatedScale(
        scale: on ? 1 : 0,
        duration: m.normal,
        curve: SvMotion.emphasized,
        child: Center(
          child: SvIconView(SvIcon.check, size: 16, color: c.onBrand),
        ),
      ),
    );
  }
}

/// bp/SlotOption — a time slot in a single-choice list. Selected: white-role
/// fill, 2 px primary border, brand-fill check.
class SvSlotOption extends StatelessWidget {
  const SvSlotOption({
    super.key,
    required this.time,
    this.meta,
    required this.selected,
    required this.onTap,
  });

  final String time;
  final String? meta;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: _Tile(
        radius: SvRadius.lg,
        onTap: onTap == null
            ? null
            : () {
                if (!selected) SvHaptics.select();
                onTap!();
              },
        color: selected ? c.white : c.surface,
        border: selected ? BorderSide(color: c.primary, width: 2) : null,
        semanticLabel: meta == null ? time : '$time. $meta',
        child: Row(
          children: <Widget>[
            _Indicator(on: selected, onColor: c.brandFill),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _TwoLines(
                title: time,
                titleStyle: SvType.caption.copyWith(color: c.textPrimary),
                subtitle: meta,
                subtitleStyle: SvType.caption.copyWith(
                  color: c.textSecondaryAa,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// bp/ChecklistItem — setup task. Done: success-aa check (pops in 200 ms).
class SvChecklistItem extends StatelessWidget {
  const SvChecklistItem({
    super.key,
    required this.title,
    required this.done,
    this.helper,
    this.onTap,
  });

  final String title;
  final String? helper;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      checked: done,
      child: _Tile(
        radius: SvRadius.lg,
        onTap: onTap,
        semanticLabel:
            '${done ? 'Done' : 'To do'}: $title${helper == null ? '' : '. $helper'}',
        child: Row(
          children: <Widget>[
            _Indicator(on: done, onColor: c.successAa),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: _TwoLines(
                title: title,
                titleStyle: SvType.caption.copyWith(color: c.textPrimary),
                subtitle: helper,
                subtitleStyle: SvType.caption.copyWith(
                  color: c.textSecondaryAa,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
