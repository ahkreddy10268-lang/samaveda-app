import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../student/blueprint/bp_kit.dart';

/// Pieces of the Figma "Teacher Experience" frames (D79) built on the
/// shared AcademyOS kit ([Bp]).

/// Tab or detail page: ivory canvas, 16 side padding, optional back button
/// (pushed pages) and an optional pinned bottom bar.
class TpPage extends StatelessWidget {
  const TpPage({
    super.key,
    required this.children,
    this.back = false,
    this.bottom,
    this.fab,
  });

  final List<Widget> children;
  final bool back;
  final Widget? bottom;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    final Widget? pinned = bottom;
    return Scaffold(
      backgroundColor: Bp.canvas,
      floatingActionButton: fab,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            if (back)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: SvSpace.s4,
                    top: SvSpace.s4,
                  ),
                  child: BpBackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  SvSpace.s16,
                  back ? SvSpace.s4 : SvSpace.s24,
                  SvSpace.s16,
                  SvSpace.s24,
                ),
                children: children,
              ),
            ),
            if (pinned != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SvSpace.s16,
                  SvSpace.s8,
                  SvSpace.s16,
                  SvSpace.s16,
                ),
                child: pinned,
              ),
          ],
        ),
      ),
    );
  }
}

/// Gold tracked eyebrow ("GURU COMPANION", "RIYAZ EVALUATION").
class TpEyebrow extends StatelessWidget {
  const TpEyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: SvType.overline.copyWith(color: SvColors.of(context).gold700),
  );
}

/// Page title block: optional eyebrow, Cormorant 34 title, muted subtitle.
class TpHeader extends StatelessWidget {
  const TpHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.size = 34,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String? e = eyebrow;
    final String? s = subtitle;
    final Widget? t = trailing;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (e != null) ...<Widget>[
                TpEyebrow(e),
                const SizedBox(height: 6),
              ],
              Semantics(
                header: true,
                child: Text(title, style: Bp.serif(size)),
              ),
              if (s != null) ...<Widget>[
                const SizedBox(height: SvSpace.s4),
                Text(s, style: Bp.sans(14, color: Bp.muted)),
              ],
            ],
          ),
        ),
        ?t,
      ],
    );
  }
}

/// Section heading with an optional gold action ("VIEW ALL").
class TpSection extends StatelessWidget {
  const TpSection(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final String? a = action;
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: SvType.sectionTitle.copyWith(
                  color: SvColors.of(context).primary,
                ),
              ),
            ),
          ),
          if (a != null)
            SvTextAction(
              label: a,
              onPressed: onAction,
              style: SvType.action,
              semanticLabel: '$a, $title',
            ),
        ],
      ),
    );
  }
}

/// White status pill ("Completed", "Upcoming", "Ready").
class TpPill extends StatelessWidget {
  const TpPill(
    this.label, {
    super.key,
    this.color = Bp.muted,
    this.fill = Bp.white,
  });

  final String label;
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(SvRadius.md),
    ),
    child: Text(label, style: SvType.label.copyWith(color: color)),
  );
}

/// Full-screen empty state: [SvEmptyState] with a Lucide icon, a primary
/// and an optional outlined secondary action.
class TpEmpty extends StatelessWidget {
  const TpEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.primary,
    this.onPrimary,
    this.secondary,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? primary;
  final VoidCallback? onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: SvSpace.s48),
    child: SvEmptyState(
      iconData: icon,
      title: title,
      message: message,
      actionLabel: primary,
      onAction: onPrimary,
      secondaryLabel: secondary,
      onSecondary: onSecondary,
    ),
  );
}

/// Success state: [SvEmptyState] with a check (announced), a details card
/// on Sv tokens and the primary button.
class TpSuccess extends StatelessWidget {
  const TpSuccess({
    super.key,
    required this.title,
    required this.message,
    required this.eyebrow,
    required this.heading,
    required this.lines,
    required this.primary,
    required this.onPrimary,
  });

  final String title;
  final String message;
  final String eyebrow;
  final String heading;
  final List<String> lines;
  final String primary;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: SvSpace.s48),
        Semantics(
          liveRegion: true,
          child: SvEmptyState(
            icon: SvIcon.check,
            title: title,
            message: message,
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        Container(
          padding: const EdgeInsets.all(SvSpace.s16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SvRadius.xl),
            border: Border.all(color: c.surface, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TpEyebrow(eyebrow),
              const SizedBox(height: SvSpace.s8),
              Text(heading, style: SvType.rowTitle.copyWith(color: c.primary)),
              for (final String l in lines) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  l,
                  style: SvType.support.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        BpButton(primary, onPressed: onPrimary),
      ],
    );
  }
}

/// Five-star row; [onRate] makes each star a button.
class TpStars extends StatelessWidget {
  const TpStars(this.value, {super.key, this.onRate, this.label});

  final int value;
  final ValueChanged<int>? onRate;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<int>? rate = onRate;
    return Semantics(
      label: '${label ?? 'Rating'}: $value of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 1; i <= 5; i++)
            rate == null
                ? Icon(
                    LucideIcons.star,
                    size: 16,
                    color: i <= value ? Bp.goldInk : Bp.chevron,
                  )
                : Semantics(
                    button: true,
                    label: '${label ?? 'Rating'} $i star${i == 1 ? '' : 's'}',
                    excludeSemantics: true,
                    child: InkResponse(
                      radius: 22,
                      onTap: () => rate(i),
                      child: Padding(
                        padding: const EdgeInsets.all(SvSpace.s4),
                        child: Icon(
                          LucideIcons.star,
                          size: 20,
                          color: i <= value ? Bp.goldInk : Bp.chevron,
                        ),
                      ),
                    ),
                  ),
        ],
      ),
    );
  }
}

/// Thin progress bar (submissions, skill matrix, practice health).
class TpBar extends StatelessWidget {
  const TpBar(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: 5,
      color: Bp.maroon,
      backgroundColor: Bp.border,
    ),
  );
}
