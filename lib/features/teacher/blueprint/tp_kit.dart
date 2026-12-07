import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: BpBackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, back ? 4 : 24, 16, 24),
                children: children,
              ),
            ),
            if (pinned != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
    style: Bp.sans(11, weight: Bp.bold, color: Bp.goldInk, spacing: 1.2),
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
                const SizedBox(height: 4),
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
              child: Text(title, style: Bp.serif(24)),
            ),
          ),
          if (a != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(minimumSize: const Size(48, 40)),
              child: Text(
                a,
                style: Bp.sans(
                  13,
                  weight: Bp.bold,
                  color: Bp.goldInk,
                  spacing: 1,
                ),
              ),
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
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: Bp.sans(12, weight: Bp.semi, color: color),
    ),
  );
}

/// Figma teacher empty state (`screen-empty-no-classes`,
/// `screen-empty-no-students`): 180 sand tile with a line icon, Cormorant
/// 30 title, message, maroon primary and outlined secondary.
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
  Widget build(BuildContext context) {
    final String? p = primary;
    final String? s = secondary;
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 180,
              height: 180,
              decoration: Bp.sandCard(40),
              child: Icon(icon, size: 56, color: Bp.maroon),
            ),
          ),
          const SizedBox(height: 32),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Bp.serif(30),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Bp.sans(15, color: Bp.muted),
          ),
          if (p != null) ...<Widget>[
            const SizedBox(height: 32),
            BpButton(p, onPressed: onPrimary),
          ],
          if (s != null) ...<Widget>[
            const SizedBox(height: 12),
            BpButton(s, outlined: true, onPressed: onSecondary),
          ],
        ],
      ),
    );
  }
}

/// Figma teacher success state (`screen-success-attendance`): green tile
/// with a check, title, message, sand details card, maroon primary.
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const SizedBox(height: 56),
      Center(
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Bp.successFill,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(LucideIcons.check, size: 40, color: Bp.success),
        ),
      ),
      const SizedBox(height: 28),
      Semantics(
        liveRegion: true,
        header: true,
        child: Text(title, textAlign: TextAlign.center, style: Bp.serif(32)),
      ),
      const SizedBox(height: 8),
      Text(
        message,
        textAlign: TextAlign.center,
        style: Bp.sans(15, color: Bp.muted),
      ),
      const SizedBox(height: 28),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Bp.sand,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Bp.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TpEyebrow(eyebrow),
            const SizedBox(height: 8),
            Text(heading, style: Bp.serif(22)),
            for (final String l in lines) ...<Widget>[
              const SizedBox(height: 6),
              Text(l, style: Bp.sans(14, color: Bp.muted)),
            ],
          ],
        ),
      ),
      const SizedBox(height: 28),
      BpButton(primary, onPressed: onPrimary),
    ],
  );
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
                        padding: const EdgeInsets.all(4),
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
