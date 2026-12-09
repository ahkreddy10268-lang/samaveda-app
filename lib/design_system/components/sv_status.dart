import 'package:material_ui/material_ui.dart';

import '../icons/sv_icons.dart';
import '../tokens/sv_colors.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_type.dart';

enum SvChipTone { neutral, positive, warning, error, brand }

/// bp/Chip — 30 high, radius 12. Tone colours the text only (white-role
/// fill, divider outline); brand is brand-fill with on-brand text. The
/// label carries the meaning, so colour is never the only signal.
/// When [onTap] is set the hit area grows to 44 px without changing the look.
class SvChip extends StatelessWidget {
  const SvChip({
    super.key,
    required this.label,
    this.tone = SvChipTone.neutral,
    this.onTap,
  });

  final String label;
  final SvChipTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool brand = tone == SvChipTone.brand;
    final Color fg = switch (tone) {
      SvChipTone.neutral => c.textPrimary,
      SvChipTone.positive => c.successAa,
      SvChipTone.warning => c.gold700,
      SvChipTone.error => c.errorAa,
      SvChipTone.brand => c.onBrand,
    };
    final Widget chip = Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: brand ? c.brandFill : c.white,
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: brand ? null : Border.all(color: c.divider),
      ),
      child: Text(label, style: SvType.label.copyWith(color: fg)),
    );
    if (onTap == null) {
      return Semantics(label: label, excludeSemantics: true, child: chip);
    }
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Center(widthFactor: 1, child: chip),
        ),
      ),
    );
  }
}

enum SvDayState { present, informed, absent, makeup, upcoming, none, today }

/// bp/CalendarDay — 44 × 48, radius 12. Day number over a mark. States use
/// tinted fills (8 %; Figma has 12 %, which leaves present and informed
/// below 4.5:1 in Light) plus a glyph; screen readers hear the state as words.
class SvCalendarDay extends StatelessWidget {
  const SvCalendarDay({
    super.key,
    required this.day,
    required this.state,
    this.onTap,
  });

  final int day;
  final SvDayState state;
  final VoidCallback? onTap;

  static const double _tint = 0.08;

  static String describe(SvDayState s) => switch (s) {
    SvDayState.present => 'present',
    SvDayState.informed => 'absent, informed',
    SvDayState.absent => 'absent',
    SvDayState.makeup => 'make-up class',
    SvDayState.upcoming => 'class coming up',
    SvDayState.none => 'no class',
    SvDayState.today => 'today',
  };

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final (Color? fill, Color? stroke, Color fg, String mark) = switch (state) {
      SvDayState.present => (
        c.successAa.withValues(alpha: _tint),
        null,
        c.successAa,
        '✓',
      ),
      SvDayState.informed => (
        c.gold700.withValues(alpha: _tint),
        null,
        c.gold700,
        'i',
      ),
      SvDayState.absent => (
        c.errorAa.withValues(alpha: _tint),
        null,
        c.errorAa,
        '✕',
      ),
      SvDayState.makeup => (null, c.primary, c.primary, 'M'),
      SvDayState.upcoming => (null, c.primary, c.primary, ''),
      SvDayState.none => (null, null, c.textSecondaryAa, ''),
      SvDayState.today => (c.brandFill, null, c.onBrand, ''),
    };
    final TextStyle style = SvType.caption.copyWith(color: fg);
    return Semantics(
      button: onTap != null,
      label: '$day, ${describe(state)}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(SvRadius.lg),
            border: stroke == null
                ? null
                : Border.all(color: stroke, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text('$day', style: style),
              SizedBox(
                height: 18 * MediaQuery.textScalerOf(context).scale(1),
                child: Center(
                  child: switch (state) {
                    SvDayState.present => SvIconView(
                      SvIcon.check,
                      size: 12,
                      color: fg,
                    ),
                    SvDayState.absent => SvIconView(
                      SvIcon.close,
                      size: 12,
                      color: fg,
                    ),
                    _ => Text(mark, style: style),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// bp/MessageBubble — teacher: surface; me: brand-fill with on-brand text.
/// Max 288 wide; meta (time) under the text.
class SvMessageBubble extends StatelessWidget {
  const SvMessageBubble({
    super.key,
    required this.text,
    required this.meta,
    required this.fromMe,
    this.sender,
  });

  final String text;
  final String meta;
  final bool fromMe;

  /// Spoken before the message, e.g. "Your Vocal teacher".
  final String? sender;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color bg = fromMe ? c.brandFill : c.surface;
    final Color fg = fromMe ? c.onBrand : c.textPrimary;
    final Color metaColor = fromMe
        ? c.onBrand.withValues(alpha: 0.85)
        : c.textSecondaryAa;
    const Radius r = Radius.circular(SvRadius.xl);
    return Align(
      alignment: fromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        label: '${sender ?? (fromMe ? 'You' : 'Teacher')}: $text. $meta',
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 288),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.only(
                topLeft: r,
                topRight: r,
                bottomLeft: fromMe ? r : const Radius.circular(SvRadius.sm),
                bottomRight: fromMe ? const Radius.circular(SvRadius.sm) : r,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(text, style: SvType.caption.copyWith(color: fg)),
                const SizedBox(height: SvSpace.s4),
                Text(meta, style: SvType.caption.copyWith(color: metaColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// M06 "Offline — still signed in": surface card, radius 12, 20 px accent
/// offline icon, 13/18 text-primary. Announced when it appears.
/// Figma's line ends "changes will wait", but academy changes go through
/// server functions that don't queue offline, so the app doesn't promise it.
class SvOfflineBanner extends StatelessWidget {
  const SvOfflineBanner({super.key});

  static const String text = 'You’re offline. Showing what you saw last.';

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: SvSpace.s12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(SvRadius.lg),
        ),
        child: Row(
          children: <Widget>[
            SvIconView(SvIcon.offline, size: 20, color: c.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: SvType.infoLabel.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
