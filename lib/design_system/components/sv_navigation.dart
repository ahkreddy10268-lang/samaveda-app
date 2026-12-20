import 'package:material_ui/material_ui.dart';

import '../icons/sv_icons.dart';
import '../tokens/sv_colors.dart';
import '../tokens/sv_haptics.dart';
import '../tokens/sv_layout.dart';
import '../tokens/sv_motion.dart';
import '../tokens/sv_type.dart';
import 'sv_buttons.dart';

/// bp/AppBar — 56 high on background. Back button (44, surface, radius 12)
/// shows only when the route can pop. Title in sectionTitle/primary.
class SvAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SvAppBar({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.onBack,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Defaults to popping the route.
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool canPop =
        onBack != null || (ModalRoute.of(context)?.canPop ?? false);
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SvSpace.s8),
            child: Row(
              children: <Widget>[
                if (canPop) ...<Widget>[
                  Semantics(
                    button: true,
                    label: 'Back',
                    excludeSemantics: true,
                    child: Material(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(SvRadius.lg),
                        onTap: onBack ?? () => Navigator.of(context).maybePop(),
                        child: SizedBox.square(
                          dimension: SvTarget.min,
                          child: Center(
                            child: SvIconView(
                              SvIcon.back,
                              size: 22,
                              color: c.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                ] else
                  const SizedBox(width: SvSpace.s8),
                Expanded(
                  child: title.isEmpty
                      ? const SizedBox.shrink()
                      : Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SvType.sectionTitle.copyWith(
                              color: c.primary,
                            ),
                          ),
                        ),
                ),
                if (actionLabel != null)
                  SvTextAction(label: actionLabel!, onPressed: onAction),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Large screen title used under the app bar (Cormorant 30, primary).
class SvScreenTitle extends StatelessWidget {
  const SvScreenTitle(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: SvType.h1.copyWith(color: c.textPrimary)),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Text(
            subtitle!,
            style: SvType.body.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ],
    );
  }
}

/// One tab destination.
@immutable
class SvNavDestination {
  const SvNavDestination(this.label, this.icon);
  final String label;
  final SvIcon icon;
}

/// Tab sets for each role (handoff, "Navigation").
abstract final class SvTabs {
  static const List<SvNavDestination> parent = <SvNavDestination>[
    SvNavDestination('Family', SvIcon.family),
    SvNavDestination('Hub', SvIcon.message),
    SvNavDestination('Discover', SvIcon.compass),
    SvNavDestination('Account', SvIcon.user),
  ];
  static const List<SvNavDestination> student = <SvNavDestination>[
    SvNavDestination('Home', SvIcon.home),
    SvNavDestination('Learning', SvIcon.book),
    SvNavDestination('Practice', SvIcon.music),
    SvNavDestination('Growth', SvIcon.growth),
    SvNavDestination('Me', SvIcon.user),
  ];
  static const List<SvNavDestination> teacher = <SvNavDestination>[
    SvNavDestination('Today', SvIcon.home),
    SvNavDestination('Calendar', SvIcon.calendar),
    SvNavDestination('Students', SvIcon.users),
    SvNavDestination('Families', SvIcon.message),
    SvNavDestination('More', SvIcon.more),
  ];
  static const List<SvNavDestination> admin = <SvNavDestination>[
    SvNavDestination('Home', SvIcon.grid),
    SvNavDestination('Admissions', SvIcon.attendance),
    SvNavDestination('People', SvIcon.users),
    SvNavDestination('Fees', SvIcon.rupee),
    SvNavDestination('More', SvIcon.more),
  ];
}

/// bp/NavItem — 56 high, icon 22 over an 11 px bold label.
class SvNavItem extends StatelessWidget {
  const SvNavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.index,
    required this.count,
  });

  final SvNavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: '${destination.label}, tab ${index + 1} of $count',
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Center(
            heightFactor: 1,
            // Stitch: the active tab sits in a maroon pill.
            child: AnimatedContainer(
              duration: m.normal,
              curve: SvMotion.emphasized,
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? c.brandFill
                    : c.brandFill.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(SvRadius.full),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  AnimatedScale(
                    scale: selected ? 1 : 0.92,
                    duration: m.normal,
                    curve: SvMotion.emphasized,
                    child: SvIconView(
                      destination.icon,
                      size: 20,
                      color: selected ? c.onBrand : c.iconInactive,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: SvType.navLabel.copyWith(
                      color: selected ? c.onBrand : c.textSecondaryAa,
                    ),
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

/// One floating-nav tab: label plus an icon drawn in the given colour.
typedef SvNavTab = ({String label, Widget Function(Color color) icon});

/// Stitch floating bottom nav: ivory pill with sand border and soft shadow;
/// the active tab sits in a maroon pill. Every role shell uses this.
class SvFloatingNav extends StatelessWidget {
  const SvFloatingNav({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<SvNavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: SvSpace.s12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
        padding: const EdgeInsets.all(SvSpace.s4),
        decoration: BoxDecoration(
          color: c.white,
          borderRadius: BorderRadius.circular(SvRadius.full),
          border: Border.all(color: c.divider),
          boxShadow: SvShadow.elevated,
        ),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < tabs.length; i++)
              Expanded(
                // InkWell gives the node tap and focus; the visuals are
                // excluded so the tab reads as one label.
                child: Semantics(
                  container: true,
                  button: true,
                  selected: i == currentIndex,
                  label: '${tabs[i].label}, tab ${i + 1} of ${tabs.length}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(SvRadius.full),
                    onTap: () => _tap(i),
                    child: ExcludeSemantics(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: Center(
                          heightFactor: 1,
                          child: AnimatedContainer(
                            duration: m.normal,
                            curve: SvMotion.emphasized,
                            padding: const EdgeInsets.symmetric(
                              horizontal: SvSpace.s8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: i == currentIndex
                                  ? c.brandFill
                                  : c.brandFill.withValues(alpha: 0),
                              borderRadius: BorderRadius.circular(
                                SvRadius.full,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                tabs[i].icon(
                                  i == currentIndex
                                      ? c.onBrand
                                      : c.iconInactive,
                                ),
                                const SizedBox(height: 2),
                                // Long labels shrink, never clip.
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    tabs[i].label,
                                    maxLines: 1,
                                    style: SvType.navLabel.copyWith(
                                      color: i == currentIndex
                                          ? c.onBrand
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
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _tap(int i) {
    if (i != currentIndex) SvHaptics.select();
    onSelect(i);
  }
}

/// Bottom tab bar for [SvNavDestination]s (Stitch floating nav).
class SvBottomNav extends StatelessWidget {
  const SvBottomNav({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<SvNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SvFloatingNav(
    tabs: <SvNavTab>[
      for (final SvNavDestination d in destinations)
        (
          label: d.label,
          icon: (Color col) => SvIconView(d.icon, size: 20, color: col),
        ),
    ],
    currentIndex: currentIndex,
    onSelect: onSelect,
  );
}

/// bp/Segmented — 44 high surface track, selected segment brand-fill.
/// The selection slides between segments (200 ms).
class SvSegmented extends StatelessWidget {
  const SvSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  }) : assert(options.length >= 2 && options.length <= 3);

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  void _pick(int i) {
    if (i != selected) SvHaptics.select();
    onChanged(i);
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final int n = options.length;
    return Container(
      constraints: const BoxConstraints(minHeight: SvTarget.min),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.full),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedAlign(
              duration: m.normal,
              curve: SvMotion.emphasized,
              alignment: Alignment(n == 1 ? 0 : -1 + 2 * selected / (n - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / n,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.brandFill,
                    borderRadius: BorderRadius.circular(SvRadius.full),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              for (int i = 0; i < n; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    inMutuallyExclusiveGroup: true,
                    label: options[i],
                    excludeSemantics: true,
                    onTap: () => _pick(i),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(SvRadius.full),
                      onTap: () => _pick(i),
                      // Each segment is a full 48 dp target.
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: SvTarget.min,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: SvSpace.s12,
                          horizontal: SvSpace.s8,
                        ),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: m.normal,
                            style: SvType.bodyBold.copyWith(
                              height: 20 / 14,
                              color: i == selected ? c.onBrand : c.primary,
                            ),
                            child: Text(
                              options[i],
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// bp/SectionHeader — sectionTitle in primary, optional gold action.
class SvSectionHeader extends StatelessWidget {
  const SvSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: SvType.h2.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          if (actionLabel != null)
            SvTextAction(
              label: actionLabel!,
              onPressed: onAction,
              style: SvType.action,
              semanticLabel: '$actionLabel, $title',
            ),
        ],
      ),
    );
  }
}
