import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import '../../../design_system/design_system.dart';

/// Components of Figma "AcademyOS — Student Experience v1.0 • Product
/// Blueprint" (frame `12475:15281`), measured from the frames themselves:
/// ivory canvas, sand and white-with-hairline cards, maroon, gold,
/// Cormorant Bold headings, Manrope body, Lucide icons (D64).
abstract final class Bp {
  static const Color canvas = AppPalette.ivory50; // #FFFDF7
  static const Color sand = AppPalette.sand100; // #F5F0E8
  static const Color border = Color(0xFFEBE6DF);
  static const Color maroon = AppPalette.maroon500; // #5C1A1B
  static const Color gold = AppPalette.gold500; // #B8860B
  static const Color goldInk = AppPalette.gold700; // #8B6508
  static const Color ink = AppPalette.neutral900; // #2D2D2D
  static const Color muted = AppPalette.neutral600; // #6B6360
  static const Color chevron = AppPalette.neutral500; // #8A8480
  static const Color navFill = Color(0xFFFFFCF7);
  static const Color success = Color(0xFF27AE60);
  static const Color successFill = Color(0xFFE8F5E9);
  static const Color danger = Color(0xFFB71C1C);
  static const Color dangerFill = Color(0x1AEB5757);
  static const Color holiday = Color(0xFFEB5757);
  static const Color late = Color(0xFFE27D18);
  static const Color lateFill = Color(0xFFFDF2E9);
  static const Color tipFill = Color(0xFFFAF5EF);
  static const Color tipBorder = Color(0xFFE6DFD5);
  static const Color white = AppPalette.white;

  static TextStyle serif(double size, {Color color = maroon}) => TextStyle(
    fontFamily: AppFonts.heading,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.2,
    color: color,
  );

  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double? spacing,
  }) => TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: weight,
    fontSize: size,
    height: 1.35,
    color: color,
    letterSpacing: spacing,
  );

  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semi = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static BoxDecoration whiteCard([double r = 16]) => BoxDecoration(
    color: white,
    borderRadius: BorderRadius.circular(r),
    border: Border.all(color: border),
  );

  static BoxDecoration sandCard([double r = 16]) =>
      BoxDecoration(color: sand, borderRadius: BorderRadius.circular(r));

  static const SystemUiOverlayStyle bars = SystemUiOverlayStyle(
    statusBarColor: canvas,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: navFill,
    systemNavigationBarIconBrightness: Brightness.dark,
  );
}

/// `PageHeader` (56 high: chevron-left back button, Cormorant Bold 28
/// title) over `ContentScroll` (16 padding, 20 gap).
class BpPage extends StatelessWidget {
  const BpPage({
    super.key,
    required this.title,
    required this.children,
    this.back = true,
    this.trailing,
    this.gap = 20,
    this.bottom,
    this.titleSize = 28,
  });

  final String title;
  final List<Widget> children;
  final bool back;
  final Widget? trailing;
  final double gap;
  final double titleSize;

  /// Pinned under the scroll (e.g. a reply bar).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final Widget? end = trailing;
    final Widget? pinned = bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Bp.bars,
      child: Material(
        color: Bp.canvas,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              SizedBox(
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
                  child: Row(
                    children: <Widget>[
                      if (back) ...<Widget>[
                        BpBackButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: SvSpace.s12),
                      ],
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Bp.serif(titleSize),
                          ),
                        ),
                      ),
                      ?end,
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.s16,
                    SvSpace.s16,
                    SvSpace.s16,
                    SvSpace.s24,
                  ),
                  children: <Widget>[
                    for (int i = 0; i < children.length; i++) ...<Widget>[
                      if (i > 0) SizedBox(height: gap),
                      children[i],
                    ],
                  ],
                ),
              ),
              ?pinned,
            ],
          ),
        ),
      ),
    );
  }
}

/// `BackButton` (32×48, chevron-left 16, maroon), with a 48 dp tap area.
class BpBackButton extends StatelessWidget {
  const BpBackButton({super.key, required this.onPressed, this.color});

  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SvSpace.s32,
    height: 48,
    child: IconButton(
      tooltip: 'Back',
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(LucideIcons.chevronLeft, size: 20, color: color ?? Bp.maroon),
    ),
  );
}

/// Section title (Cormorant Bold 18 maroon) with an optional gold action.
class BpSectionTitle extends StatelessWidget {
  const BpSectionTitle(
    this.text, {
    super.key,
    this.action,
    this.onAction,
    this.size = 18,
  });

  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double size;

  // Folded into the design system (Phase 1 batch 3): bp/SectionHeader.
  @override
  Widget build(BuildContext context) =>
      SvSectionHeader(title: text, actionLabel: action, onAction: onAction);
}

/// White card with hairline (`DetailsCard`, `EnrollmentCard`).
class BpCard extends StatelessWidget {
  const BpCard({
    super.key,
    required this.child,
    this.sand = false,
    this.padding = 16,
    this.radius = 16,
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final bool sand;
  final double padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final BorderRadius r = BorderRadius.circular(radius);
    final Color? edge = borderColor ?? (sand ? null : Bp.border);
    return Material(
      color: sand ? Bp.sand : Bp.white,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: edge == null ? BorderSide.none : BorderSide(color: edge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );
  }
}

/// A titled card: Cormorant title then rows with [gap] between them.
class BpTitledCard extends StatelessWidget {
  const BpTitledCard({
    super.key,
    required this.title,
    required this.children,
    this.sand = false,
    this.trailing,
    this.titleSize = 18,
    this.gap = 12,
  });

  final String title;
  final List<Widget> children;
  final bool sand;
  final Widget? trailing;
  final double titleSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final Widget? end = trailing;
    return BpCard(
      sand: sand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: Bp.serif(titleSize)),
                ),
              ),
              ?end,
            ],
          ),
          for (final Widget c in children) ...<Widget>[
            SizedBox(height: gap),
            c,
          ],
        ],
      ),
    );
  }
}

/// Label left (muted), value right (semibold) — the blueprint's grid rows.
class BpKeyValue extends StatelessWidget {
  const BpKeyValue(
    this.label,
    this.value, {
    super.key,
    this.size = 12,
    this.valueColor = Bp.ink,
    this.valueWeight = Bp.semi,
  });

  final String label;
  final String value;
  final double size;
  final Color valueColor;
  final FontWeight valueWeight;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      // Both sides may wrap, so large text never overflows; spare space
      // stays between them so the value keeps to the right edge.
      Flexible(
        child: Text(label, style: Bp.sans(size, color: Bp.muted)),
      ),
      const SizedBox(width: SvSpace.s12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: Bp.sans(size, weight: valueWeight, color: valueColor),
        ),
      ),
    ],
  );
}

/// `MenuListItem`: white card, 32 icon box (maroon 7 %), label 14 semi,
/// description 12, chevron-right.
class BpMenuItem extends StatelessWidget {
  const BpMenuItem({
    super.key,
    required this.icon,
    required this.label,
    this.description,
    this.onTap,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? description;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;

  // Folded into the design system (Phase 1 batch 3): bp/NavRow, or the
  // destructive outlined pill for danger rows (Delete account).
  @override
  Widget build(BuildContext context) => danger
      ? SvPill(
          label: label,
          onPressed: onTap,
          icon: icon,
          style: SvPillStyle.outlined,
          destructive: true,
        )
      : SvNavRow(
          title: label,
          subtitle: description,
          iconData: icon,
          onTap: onTap,
          trailing: trailing,
        );
}

/// `IconContainer`: 32×32, radius 8, maroon at 7 %, 16 icon.
class BpIconBox extends StatelessWidget {
  const BpIconBox(
    this.icon, {
    super.key,
    this.color = Bp.maroon,
    this.size = 32,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(size / 4),
    ),
    child: Icon(icon, size: size / 2, color: color),
  );
}

/// The app's primary button: [SvPill] (with [color] other than maroon it is
/// the destructive pill, filled or outlined).
class BpButton extends StatelessWidget {
  const BpButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.busy = false,
    this.color = Bp.maroon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final bool busy;
  final Color color;

  @override
  Widget build(BuildContext context) => SvPill(
    label: label,
    onPressed: onPressed,
    busy: busy,
    icon: icon,
    destructive: color != Bp.maroon,
    style: outlined ? SvPillStyle.outlined : SvPillStyle.filled,
  );
}

/// Small pill (`Badge`, status chips): filled or tinted.
class BpBadge extends StatelessWidget {
  const BpBadge(
    this.label, {
    super.key,
    this.fill = Bp.maroon,
    this.color = Bp.white,
    this.radius = 8,
    this.size = 10,
  });

  final String label;
  final Color fill;
  final Color color;
  final double radius;
  final double size;

  static BpBadge status(String label) {
    final String l = label.toLowerCase();
    if (const <String>[
      'paid',
      'present',
      'approved',
      'resolved',
      'active',
      'earned',
      'verified',
      'passed',
      'reviewed',
      'closed',
    ].contains(l)) {
      return BpBadge(label, fill: Bp.successFill, color: Bp.success);
    }
    if (const <String>[
      'overdue',
      'absent',
      'rejected',
      'failed',
      'expired',
      'high',
      'critical',
    ].contains(l)) {
      return BpBadge(label, fill: Bp.dangerFill, color: Bp.danger);
    }
    if (const <String>['late', 'pending', 'medium'].contains(l)) {
      return BpBadge(
        label,
        fill: Bp.lateFill,
        color: Bp.late,
        radius: 32,
        size: 12,
      );
    }
    return BpBadge(label, fill: Bp.sand, color: Bp.goldInk);
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: SvSpace.s8,
      vertical: SvSpace.s4,
    ),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Text(
      label,
      style: Bp.sans(size, weight: Bp.bold, color: color),
    ),
  );
}

/// Filter chips row (All / Present / Absent …): maroon when selected.
class BpChips extends StatelessWidget {
  const BpChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        for (int i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: SvSpace.s8),
            child: Semantics(
              selected: i == selected,
              button: true,
              child: Material(
                color: i == selected ? Bp.maroon : Bp.white,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: i == selected ? Bp.maroon : Bp.border,
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => onSelected(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: SvSpace.s16,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      labels[i],
                      style: Bp.sans(
                        12,
                        weight: Bp.semi,
                        color: i == selected ? Bp.white : Bp.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Search box (white, hairline, radius 12, search icon).
class BpSearchField extends StatelessWidget {
  const BpSearchField({super.key, required this.hint, this.onChanged});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    style: Bp.sans(14),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: Bp.sans(14, color: Bp.chevron),
      prefixIcon: const Icon(LucideIcons.search, size: 18, color: Bp.muted),
      filled: true,
      fillColor: Bp.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        borderSide: const BorderSide(color: Bp.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        borderSide: const BorderSide(color: Bp.maroon),
      ),
    ),
  );
}

/// Labelled read-only field (`ReadOnlyField`: label 12 semi muted, white box
/// with a 16 icon and Medium 14 value).
class BpField extends StatelessWidget {
  const BpField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        label,
        style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s8),
      Container(
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: Bp.whiteCard(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 16, color: Bp.maroon),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Text(value, style: Bp.sans(14, weight: Bp.medium)),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Editable field in the blueprint style (label above, white box).
class BpTextField extends StatelessWidget {
  const BpTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.maxLines = 1,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.required = false,
    this.suffix,
    this.onChanged,
    this.errorText,
    this.helper,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final int maxLines;
  final bool obscure;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final bool required;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final IconData? i = icon;
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(SvRadius.lg),
      borderSide: BorderSide(color: c, width: w),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: label,
            children: <InlineSpan>[
              if (required)
                TextSpan(
                  text: ' *',
                  style: Bp.sans(12, weight: Bp.semi, color: Bp.danger),
                ),
            ],
          ),
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        TextFormField(
          controller: controller,
          maxLines: obscure ? 1 : maxLines,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          style: Bp.sans(14, weight: Bp.medium),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: Bp.sans(14, color: Bp.chevron),
            helperText: helper,
            helperStyle: Bp.sans(12, color: Bp.muted),
            errorText: errorText,
            prefixIcon: i == null ? null : Icon(i, size: 16, color: Bp.maroon),
            suffixIcon: suffix,
            filled: true,
            fillColor: Bp.white,
            contentPadding: const EdgeInsets.all(SvSpace.s16),
            enabledBorder: b(Bp.border),
            focusedBorder: b(Bp.maroon, 1.5),
            errorBorder: b(Bp.danger),
            focusedErrorBorder: b(Bp.danger, 1.5),
          ),
        ),
      ],
    );
  }
}

/// Tappable select box (opens a sheet), styled like [BpTextField].
class BpSelectField extends StatelessWidget {
  const BpSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = LucideIcons.chevronDown,
    this.required = false,
    this.placeholder = false,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;
  final bool required;
  final bool placeholder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text.rich(
        TextSpan(
          text: label,
          children: <InlineSpan>[
            if (required)
              TextSpan(
                text: ' *',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.danger),
              ),
          ],
        ),
        style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s8),
      BpCard(
        radius: 12,
        onTap: onTap,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                value,
                style: Bp.sans(
                  14,
                  weight: Bp.medium,
                  color: placeholder ? Bp.chevron : Bp.ink,
                ),
              ),
            ),
            Icon(icon, size: 16, color: Bp.muted),
          ],
        ),
      ),
    ],
  );
}

/// Switch row (Settings, Notification Preferences).
class BpToggleRow extends StatelessWidget {
  const BpToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
    this.icon,
  });

  final String label;
  final String? description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  // Folded into the design system (Phase 1 batch 3): bp/ToggleRow.
  @override
  Widget build(BuildContext context) => SvToggleRow(
    title: label,
    helper: description,
    value: value,
    onChanged: onChanged,
  );
}

/// Circular avatar with the 2 px gold ring (`AvatarWrap`).
class BpAvatar extends StatelessWidget {
  const BpAvatar({super.key, required this.size, this.asset, this.name});

  final double size;
  final String? asset;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final String? a = asset;
    final String initial = (name ?? '').trim().isEmpty
        ? ''
        : name!.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Bp.gold, width: 2),
        color: Bp.sand,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: a != null
          ? Image.asset(a, fit: BoxFit.cover, width: size, height: size)
          : initial.isEmpty
          ? Icon(LucideIcons.user, size: size / 2.5, color: Bp.maroon)
          : Text(initial, style: Bp.serif(size / 2.4)),
    );
  }
}

/// Centered status screen (Payment Success/Failed, Leave Confirmation,
/// Ticket Submitted …): icon circle, Cormorant title, message, optional
/// detail card, then primary and secondary buttons.
class BpResultView extends StatelessWidget {
  const BpResultView({
    super.key,
    required this.success,
    required this.title,
    required this.message,
    this.details = const <(String, String)>[],
    this.detailsTitle,
    this.primary,
    this.onPrimary,
    this.secondary,
    this.onSecondary,
    this.icon,
  });

  final bool success;
  final String title;
  final String message;
  final String? detailsTitle;
  final List<(String, String)> details;
  final String? primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color tone = success ? Bp.success : Bp.danger;
    final String? p = primary;
    final String? s = secondary;
    final String? dt = detailsTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon ?? (success ? LucideIcons.circleCheck : LucideIcons.circleX),
              size: 40,
              color: tone,
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s20),
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: Bp.serif(24)),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Bp.sans(14, color: Bp.muted),
        ),
        if (details.isNotEmpty) ...<Widget>[
          const SizedBox(height: SvSpace.s24),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (dt != null) ...<Widget>[
                  Text(dt, style: Bp.serif(18)),
                  const SizedBox(height: SvSpace.s12),
                ],
                for (int i = 0; i < details.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: SvSpace.s12),
                  BpKeyValue(details[i].$1, details[i].$2, size: 14),
                ],
              ],
            ),
          ),
        ],
        if (p != null) ...<Widget>[
          const SizedBox(height: SvSpace.s24),
          BpButton(p, onPressed: onPrimary),
        ],
        if (s != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          BpButton(s, onPressed: onSecondary, outlined: true),
        ],
      ],
    );
  }
}

/// Empty state (`EmptyStateContainer`, `CenterArea`): icon circle, title,
/// message, primary button and an optional text link.
class BpEmpty extends StatelessWidget {
  const BpEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.primary,
    this.onPrimary,
    this.link,
    this.onLink,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? primary;
  final VoidCallback? onPrimary;
  final String? link;
  final VoidCallback? onLink;

  // Folded into the design system (Phase 1 batch 3): bp/EmptyState.
  @override
  Widget build(BuildContext context) => SvEmptyState(
    iconData: icon,
    title: title,
    message: message,
    actionLabel: primary,
    onAction: onPrimary,
    secondaryLabel: link,
    onSecondary: onLink,
  );
}

/// Skeleton block (`Dashboard / Loading State`, `States / List Loading`).
class BpSkeleton extends StatelessWidget {
  const BpSkeleton({super.key, this.height = 16, this.width, this.radius = 8});

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Bp.border,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Opens a blueprint `BottomSheet`: white, top radius 24, 36×4 handle,
/// Cormorant 20 title, 16/24/32 padding, 20 gap.
Future<T?> showBpSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> Function(BuildContext sheet) children,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Bp.white,
  barrierColor: Colors.black.withValues(alpha: 0.4),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(SvRadius.x2l)),
  ),
  builder: (BuildContext sheet) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        32 + MediaQuery.viewInsetsOf(sheet).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Bp.border,
                  borderRadius: BorderRadius.circular(SvRadius.sm),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s20),
            Semantics(header: true, child: Text(title, style: Bp.serif(20))),
            const SizedBox(height: SvSpace.s20),
            ...children(sheet),
          ],
        ),
      ),
    ),
  ),
);

/// A row inside an action sheet (icon + label).
class BpSheetAction extends StatelessWidget {
  const BpSheetAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(SvRadius.lg),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: <Widget>[
          BpIconBox(icon, color: danger ? Bp.danger : Bp.maroon, size: 36),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Text(
              label,
              style: Bp.sans(
                14,
                weight: Bp.semi,
                color: danger ? Bp.danger : Bp.ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Option card in a selection sheet (`OptionCard`): maroon 2 px border and
/// filled radio when selected.
class BpOptionCard extends StatelessWidget {
  const BpOptionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.tag,
    this.tagFill = Bp.maroon,
    this.tagColor = Bp.white,
  });

  final String title;
  final String? subtitle;
  final String? tag;
  final Color tagFill;
  final Color tagColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String? s = subtitle;
    final String? t = tag;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: Bp.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SvRadius.lg),
          side: BorderSide(
            color: selected ? Bp.maroon : Bp.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(SvRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            title,
                            style: Bp.sans(
                              14,
                              weight: Bp.bold,
                              color: selected ? Bp.maroon : Bp.ink,
                            ),
                          ),
                          if (t != null)
                            BpBadge(
                              t,
                              fill: tagFill,
                              color: tagColor,
                              radius: 4,
                            ),
                        ],
                      ),
                      if (s != null) ...<Widget>[
                        const SizedBox(height: SvSpace.s4),
                        Text(s, style: Bp.sans(12, color: Bp.muted)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? Bp.maroon : null,
                    border: selected
                        ? null
                        : Border.all(color: Bp.chevron, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Bp.white,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Blueprint `DialogCard`: 48 icon circle (maroon 13 %), Cormorant 20
/// title, 14 message, outlined secondary and maroon primary. Returns true
/// when the primary action is chosen.
Future<bool> showBpDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirm,
  String cancel = 'Cancel',
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: Bp.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: SvSpace.s32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SvSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (danger ? Bp.danger : Bp.maroon).withValues(
                      alpha: 0.13,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: danger ? Bp.danger : Bp.maroon,
                  ),
                ),
              ),
              const SizedBox(height: SvSpace.s20),
              Text(title, style: Bp.serif(20)),
              const SizedBox(height: SvSpace.s8),
              Text(message, style: Bp.sans(14, color: Bp.muted)),
              const SizedBox(height: SvSpace.s20),
              Row(
                children: <Widget>[
                  // An empty [cancel] gives a single-button notice.
                  if (cancel.isNotEmpty) ...<Widget>[
                    Expanded(
                      child: BpButton(
                        cancel,
                        outlined: true,
                        onPressed: () => Navigator.pop(ctx, false),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s12),
                  ],
                  Expanded(
                    child: BpButton(
                      confirm,
                      color: danger ? Bp.danger : Bp.maroon,
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ??
    false;

/// Student bottom `nav-bar` (Home · Learning · Practice · Growth · Me, D87): 64 high, #FFFCF7, Manrope 10, maroon when active.
class BpNavBar extends StatelessWidget {
  const BpNavBar({
    super.key,
    required this.index,
    required this.onSelected,
    this.entries = items,
  });

  final int index;
  final ValueChanged<int> onSelected;

  /// Icon and label per tab; the Teacher app passes its own five (D79).
  final List<(IconData, String)> entries;

  static const List<(IconData, String)> items = <(IconData, String)>[
    (LucideIcons.house, 'Home'),
    (LucideIcons.bookOpen, 'Learning'),
    (LucideIcons.mic, 'Practice'),
    (LucideIcons.sprout, 'Growth'),
    (LucideIcons.user, 'Me'),
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: SvSpace.s8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(SvSpace.s8, 6, SvSpace.s8, 0),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < entries.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label:
                        '${entries[i].$2}, tab ${i + 1} of ${entries.length}',
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      onTap: () => onSelected(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              entries[i].$1,
                              size: 22,
                              color: i == index ? c.primary : c.iconInactive,
                            ),
                            const SizedBox(height: SvSpace.s4),
                            // Long labels ("Communication") shrink, never clip.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                entries[i].$2,
                                maxLines: 1,
                                style: SvType.navLabel.copyWith(
                                  color: i == index
                                      ? c.primary
                                      : c.textSecondaryAa,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
