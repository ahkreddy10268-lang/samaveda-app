import 'package:material_ui/material_ui.dart';

import '../tokens/sv_colors.dart';
import 'sv_buttons.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_type.dart';
import 'sv_motion_widgets.dart';

/// Five Role Home kit (Figma page `12713:1542`, D99): the pieces every role
/// home shares — greeting, blush card, icon tile, update row, shortcut grid.

/// "Namaste, {name}" in serif maroon with a one-line subtitle.
class SvGreeting extends StatelessWidget {
  const SvGreeting({super.key, this.name, required this.subtitle});

  /// First name; null greets without one.
  final String? name;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? n = name?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            n == null || n.isEmpty ? 'Namaste' : 'Namaste, $n',
            style: SvType.h1.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(
          subtitle,
          style: SvType.support.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}

/// Blush rounded card (surface, radius 12). Tappable when [onTap] is set.
class SvBlushCard extends StatelessWidget {
  const SvBlushCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(SvSpace.s16),
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Read in place of the children when the card is tappable.
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    // Stitch card: ivory, sand border, charcoal/5 shadow, radius 20.
    final BorderRadius r = BorderRadius.circular(SvRadius.xl);
    final Widget card = DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: SvShadow.card),
      child: Material(
        color: c.white,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: c.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SvPressScale(enabled: true, child: card),
    );
  }
}

/// Small rounded icon tile (divider fill, maroon glyph).
class SvIconTile extends StatelessWidget {
  const SvIconTile(this.icon, {super.key, this.gold = false});

  final IconData icon;

  /// Gold container (Figma #FFDF98 family) instead of the neutral tile.
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: gold ? c.gold300 : c.iconTile,
        borderRadius: BorderRadius.circular(SvRadius.md),
      ),
      child: Icon(icon, size: 20, color: gold ? c.textPrimary : c.accent),
    );
  }
}

/// Blush row: icon tile, serif title, meta line, chevron.
class SvUpdateRow extends StatelessWidget {
  const SvUpdateRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.gold = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s12),
      child: SvBlushCard(
        onTap: onTap,
        semanticLabel: '$title. $subtitle',
        child: Row(
          children: <Widget>[
            SvIconTile(icon, gold: gold),
            const SizedBox(width: SvSpace.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: SvType.title.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    subtitle,
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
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

/// One Quick Shortcuts tile.
typedef SvShortcut = ({IconData icon, String label, VoidCallback onTap});

/// Two-column grid of shortcut tiles (icon tile over a label).
class SvShortcutGrid extends StatelessWidget {
  const SvShortcutGrid({super.key, required this.items});

  final List<SvShortcut> items;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: SvSpace.s12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int j = i; j < i + 2; j++) ...<Widget>[
                  if (j > i) const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: j < items.length
                        ? SvBlushCard(
                            onTap: items[j].onTap,
                            semanticLabel: items[j].label,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                SvIconTile(items[j].icon),
                                const SizedBox(height: SvSpace.s12),
                                Text(
                                  items[j].label,
                                  style: SvType.title.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

/// Brand bar: maroon logo tile, "SaMaVeDa", gold role line, avatar button.
class SvHomeBar extends StatelessWidget {
  const SvHomeBar({
    super.key,
    required this.roleLabel,
    required this.initial,
    required this.onAvatar,
  });

  final String roleLabel;

  /// Letter on the avatar disc.
  final String initial;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String letter = initial.trim().isEmpty
        ? ''
        : initial.trim().characters.first.toUpperCase();
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SvLogo(height: SvLogo.compact),
              const SizedBox(height: SvSpace.s4),
              Text(
                roleLabel.toUpperCase(),
                style: SvType.overline.copyWith(
                  color: c.accent,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Account',
          excludeSemantics: true,
          child: InkResponse(
            onTap: onAvatar,
            radius: 24,
            child: SizedBox(
              width: SvTarget.min,
              height: SvTarget.min,
              child: Center(
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.brandFill,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    letter,
                    style: SvType.bodyBold.copyWith(color: c.accentOnBrand),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A role home page: brand bar, then [children], scrolling. Built in one
/// pass (not lazily) so a section's live query is listened to once.
class SvHomePage extends StatelessWidget {
  const SvHomePage({super.key, required this.bar, required this.children});

  final SvHomeBar bar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        SvSpace.screen,
        SvSpace.s8,
        SvSpace.screen,
        SvSpace.s48,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SvEntrance(index: 0, child: bar),
          const SizedBox(height: SvSpace.s20),
          for (int i = 0; i < children.length; i++)
            SvEntrance(index: i + 1, child: children[i]),
        ],
      ),
    ),
  );
}

/// The academy logo (Stitch `brand-logo`), read as the academy's name.
class SvLogo extends StatelessWidget {
  const SvLogo({super.key, this.height = header});

  /// Stitch `brand-logo-header` (h-8).
  static const double header = 32;

  /// Stitch `brand-logo-compact` on role homes (h-6).
  static const double compact = 24;

  /// Stitch splash `brand-logo` (h-20).
  static const double splash = 80;

  static const String asset = 'assets/stitch/logo.png';

  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'SaMaVeDa Music Academy',
    image: true,
    excludeSemantics: true,
    child: Image.asset(asset, height: height, fit: BoxFit.contain),
  );
}
