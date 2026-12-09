import 'package:material_ui/material_ui.dart';

import '../icons/sv_icons.dart';
import '../tokens/sv_colors.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';
import 'sv_buttons.dart';

/// bp/HeroCard — the one next step. D99 (Five Role Home): hero maroon,
/// radius 12, padding 20, gold eyebrow, serif title, body, gold action pill.
class SvHeroCard extends StatelessWidget {
  const SvHeroCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SvSpace.s20),
      decoration: BoxDecoration(
        color: c.heroFill,
        borderRadius: BorderRadius.circular(SvRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(eyebrow, style: SvType.label.copyWith(color: c.accentOnBrand)),
          const SizedBox(height: SvSpace.s8),
          Semantics(
            header: true,
            child: Text(
              title,
              style: SvType.cardTitle.copyWith(color: c.onBrand),
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(body, style: SvType.support.copyWith(color: c.onBrand)),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: SvSpace.s16),
            _OnBrandPill(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

class _OnBrandPill extends StatelessWidget {
  const _OnBrandPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: SvPressScale(
        enabled: onPressed != null,
        child: Material(
          color: c.gold300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.md),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: SvTarget.min,
                minWidth: 150,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SvSpace.s20),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: SvType.button.copyWith(color: c.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// bp/PendingCard — a feature that is not open yet: what it will do and
/// when it opens. Surface outline, radius 16, info icon.
class SvPendingCard extends StatelessWidget {
  const SvPendingCard({
    super.key,
    required this.feature,
    required this.purpose,
    required this.opensWhen,
  });

  final String feature;
  final String purpose;
  final String opensWhen;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SvRadius.xl),
          border: Border.all(color: c.surface, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SvIconView(SvIcon.info, color: c.primary),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    feature,
                    style: SvType.rowTitle.copyWith(color: c.primary),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    purpose,
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Padding(
                    padding: const EdgeInsets.only(top: SvSpace.s4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: SvIconView(
                            SvIcon.clock,
                            size: 14,
                            color: c.textSecondaryAa,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            opensWhen,
                            style: SvType.label.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// bp/EmptyState — surface, radius 24, icon, title, explanation, action.
/// Also the error state (alert icon + "Try again") and offline state.
class SvEmptyState extends StatelessWidget {
  const SvEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = SvIcon.info,
    this.iconData,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final SvIcon icon;

  /// A Material or Lucide icon, used instead of [icon] when set.
  final IconData? iconData;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Optional second, outlined action under the first.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
      ),
      child: Column(
        children: <Widget>[
          if (iconData case final IconData d)
            Icon(d, size: 36, color: c.primary)
          else
            SvIconView(icon, size: 36, color: c.primary),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: SvType.sectionTitle.copyWith(color: c.primary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: SvType.support.copyWith(color: c.textSecondaryAa),
          ),
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: 10),
            SvPill(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
              height: 48,
            ),
          ],
          if (secondaryLabel != null) ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            SvPill(
              label: secondaryLabel!,
              onPressed: onSecondary,
              style: SvPillStyle.outlined,
              expand: false,
              height: 48,
            ),
          ],
        ],
      ),
    );
  }
}

/// bp/StatTile — surface, radius 16, large number over a label.
class SvStatTile extends StatelessWidget {
  const SvStatTile({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(value, style: SvType.statLarge.copyWith(color: c.primary)),
            const SizedBox(height: 2),
            Text(
              label,
              style: SvType.meta.copyWith(
                height: 16 / 12,
                color: c.textSecondaryAa,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// bp/Skeleton — placeholder blocks in the shape of the content (surface,
/// radius 24). A slow opacity pulse says "loading"; static under Reduce
/// Motion. Announced once as "Loading".
class SvSkeleton extends StatefulWidget {
  const SvSkeleton({super.key, this.blocks = 3, this.blockHeight = 84});

  final int blocks;
  final double blockHeight;

  @override
  State<SvSkeleton> createState() => _SvSkeletonState();
}

class _SvSkeletonState extends State<SvSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SvMotion.of(context).reduced) {
      _pulse.stop();
      _pulse.value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      label: 'Loading',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween<double>(
            begin: 1,
            end: 0.55,
          ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < widget.blocks; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: SvSpace.s12),
                Container(
                  height: widget.blockHeight,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(SvRadius.x2l),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
