import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'section_header.dart';

/// Shared building blocks for the five role Home screens (Figma page
/// "SaMaVeDa — Five Role Home Redesign" and the Guest-page Home frames). Each Home composes them in its own
/// order; the parts are shared so the roles read as one product.

/// Greeting at the top of a role Home: Cormorant title, one quiet line.
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? sub = subtitle;
    final Widget? end = trailing;
    final Widget heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.displaySmall?.copyWith(
              color: scheme.primary,
              height: null,
            ),
          ),
        ),
        if (sub != null) ...<Widget>[
          const SizedBox(height: AppSpace.xs),
          Text(
            sub,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
    if (end == null) return heading;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: heading),
        const SizedBox(width: AppSpace.m),
        end,
      ],
    );
  }
}

/// The maroon hero card (Figma "SaMaVeDa — … Home" frames, D15): gradient,
/// optional gold eyebrow, Cormorant title, the Home's one key message, and
/// a gold action.
class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({
    super.key,
    required this.title,
    required this.message,
    this.eyebrow,
    this.action,
    this.footer,
  });

  final String title;
  final String message;

  /// Short gold line above the title, e.g. "Family connection".
  final String? eyebrow;

  /// Usually a [HeroActionButton]; null when there is nothing to do yet.
  final Widget? action;

  /// Extra content under the message, such as [HomeTag]s.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Widget? act = action;
    final Widget? foot = footer;
    final String? over = eyebrow;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xxl),
      decoration: BoxDecoration(
        gradient: AppFills.hero,
        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        boxShadow: AppFills.heroShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (over != null) ...<Widget>[
            Text(
              over,
              style: text.labelSmall?.copyWith(
                color: AppFills.heroEyebrow,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: AppSpace.m),
          ] else ...<Widget>[
            Container(width: 32, height: 3, color: AppFills.heroEyebrow),
            const SizedBox(height: AppSpace.m),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.displaySmall?.copyWith(
                color: Colors.white,
                fontSize: 28,
                height: 32 / 28,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            message,
            style: text.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          if (foot != null) ...<Widget>[
            const SizedBox(height: AppSpace.m),
            foot,
          ],
          if (act != null) ...<Widget>[const SizedBox(height: AppSpace.l), act],
        ],
      ),
    );
  }
}

/// Gold button inside a [HomeHeroCard] (Figma "Open Family Hub →").
class HeroActionButton extends StatelessWidget {
  const HeroActionButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = AppTokens.of(context);
    return FilledButton.icon(
      onPressed: onPressed,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: tokens.ctaBackground,
        foregroundColor: tokens.ctaForeground,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Full-width blush button for a card's secondary action (Figma
/// "View Branch Schedule", "Explore Vocal Syllabi →").
class HomeTonalButton extends StatelessWidget {
  const HomeTonalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final IconData? i = icon;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: scheme.surfaceContainerHigh,
        foregroundColor: scheme.primary,
        minimumSize: const Size.fromHeight(48),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (i != null) ...<Widget>[
            Icon(i, size: 18),
            const SizedBox(width: AppSpace.s),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          const SizedBox(width: AppSpace.xs),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }
}

/// Square icon tile (Figma feature and shortcut icons): maroon with white,
/// or [tonal] blush with maroon.
class HomeIconTile extends StatelessWidget {
  const HomeIconTile(this.icon, {super.key, this.tonal = false});

  final IconData icon;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tonal ? scheme.surfaceContainerHigh : scheme.primary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(icon, size: 20, color: tonal ? scheme.primary : Colors.white),
    );
  }
}

/// Blush card used for every content block on a Home.
class HomeCard extends StatelessWidget {
  const HomeCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget body = Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: child,
    );
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg + 4),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// A titled Home section: [SectionHeader] then its content.
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.children,
    this.action,
    this.eyebrow,
  });

  final String title;
  final Widget? action;
  final String? eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.x3l),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(title: title, action: action, eyebrow: eyebrow),
        const SizedBox(height: AppSpace.m),
        ...children,
      ],
    ),
  );
}

/// Gold line under a layout-only block (design decision D14): the shape is
/// real, the [bracketed] values are not.
class LayoutPreviewNote extends StatelessWidget {
  const LayoutPreviewNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: AppTokens.of(context).link,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Figma `bp/Chip` (D17): white with a hairline, text always readable.
/// [onDark] draws the outline version used inside a [HomeHeroCard].
class HomeTag extends StatelessWidget {
  const HomeTag(this.label, {super.key, this.onDark = false});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.m,
        vertical: AppSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.12)
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: onDark ? Colors.white : scheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Confirmed Musical Growth dimensions. No scale or frequency is approved
/// (design decision D5), so only the names are shown.
const List<String> musicalGrowthDimensions = <String>[
  'Shruti',
  'Laya',
  'Technique',
  'Expression',
  'Confidence',
  'Overall Growth',
];

/// The six Musical Growth dimensions with "No observations yet" — the honest
/// state until teachers record observations.
class MusicalGrowthCard extends StatelessWidget {
  const MusicalGrowthCard({super.key, required this.intro});

  final String intro;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            intro,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpace.s),
          for (int i = 0; i < musicalGrowthDimensions.length; i++)
            Semantics(
              label: '${musicalGrowthDimensions[i]}: no observations yet',
              excludeSemantics: true,
              child: Container(
                margin: const EdgeInsets.only(top: AppSpace.s),
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.l,
                  vertical: AppSpace.m,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                // Wraps to two lines at large text sizes instead of clipping.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.m,
                  runSpacing: AppSpace.xs,
                  children: <Widget>[
                    Text(
                      musicalGrowthDimensions[i],
                      style: text.titleSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const HomeTag('No observations yet'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A scrolling Home body with screen margins, capped at the content width
/// on tablets.
class HomeScroll extends StatelessWidget {
  const HomeScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.l,
      AppSpace.l,
      AppSpace.l,
      AppSpace.x4l,
    ),
    children: <Widget>[
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ],
  );
}
