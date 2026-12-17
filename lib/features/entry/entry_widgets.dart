import 'package:material_ui/material_ui.dart';

import '../../core/platform/external_links.dart';
import '../../design_system/design_system.dart';

/// Stitch entry layout: back circle + wordmark (+ role tag), large title,
/// scrolling content, a bottom action above the keyboard and a quiet footer.
class EntryScaffold extends StatelessWidget {
  const EntryScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.bottom,
    this.showBack = true,
    this.leading,
    this.tag,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bottom;
  final bool showBack;

  /// Shown above the title (state screens use an icon disc).
  final Widget? leading;

  /// Role chip at the top right ("PARENT", "FACULTY").
  final String? tag;

  /// Help links pinned under everything.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[c.background, c.surface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              EntryHeader(showBack: showBack, tag: tag),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.s20,
                    SvSpace.s8,
                    SvSpace.s20,
                    SvSpace.s24,
                  ),
                  children: <Widget>[
                    if (leading != null) ...<Widget>[
                      leading!,
                      const SizedBox(height: SvSpace.s20),
                    ],
                    SvScreenTitle(title, subtitle: subtitle),
                    const SizedBox(height: SvSpace.s20),
                    ...children,
                  ],
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.s20,
                    SvSpace.s8,
                    SvSpace.s20,
                    SvSpace.s16,
                  ),
                  child: bottom,
                ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: SvSpace.s8),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch entry header: ivory back circle, "SaMaVeDa", optional role chip.
class EntryHeader extends StatelessWidget {
  const EntryHeader({super.key, this.showBack = true, this.tag});

  final bool showBack;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? t = tag;
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SvSpace.s12),
        child: Row(
          children: <Widget>[
            if (showBack && Navigator.of(context).canPop()) ...<Widget>[
              Semantics(
                button: true,
                label: 'Back',
                excludeSemantics: true,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: IconButton.styleFrom(
                    backgroundColor: c.white,
                    side: BorderSide(color: c.divider),
                  ),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: c.primary,
                  ),
                ),
              ),
              const SizedBox(width: SvSpace.s8),
            ] else
              const SizedBox(width: SvSpace.s8),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  'SaMaVeDa',
                  style: SvType.h3.copyWith(color: c.primary, letterSpacing: 1),
                ),
              ),
            ),
            if (t != null)
              Container(
                margin: const EdgeInsets.only(right: SvSpace.s8),
                padding: const EdgeInsets.symmetric(
                  horizontal: SvSpace.s12,
                  vertical: SvSpace.s4,
                ),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(SvRadius.full),
                ),
                child: Text(
                  t.toUpperCase(),
                  style: SvType.overline.copyWith(
                    color: c.accent,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Stitch help line: "Need help? 9866513521" dials the academy.
(String, VoidCallback) entryHelpLink(BuildContext context) => (
  'Need help? 9866513521',
  () => ExternalLinks.open(
    context,
    ExternalLinks.phone('9866513521'),
    failure: 'No phone app found. Call 9866513521.',
  ),
);

/// Stitch footer: "Need help? 9866513521" and one more link, dot-separated.
class EntryFooter extends StatelessWidget {
  const EntryFooter({super.key, required this.links});

  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SvSpace.s4,
      children: <Widget>[
        for (int i = 0; i < links.length; i++) ...<Widget>[
          if (i > 0)
            ExcludeSemantics(
              child: Text('•', style: SvType.label.copyWith(color: c.divider)),
            ),
          SvTextAction(
            label: links[i].$1,
            style: SvType.label.copyWith(color: c.primary),
            onPressed: links[i].$2,
          ),
        ],
      ],
    );
  }
}

/// Numbered how-it-works steps (activation explainers).
class EntrySteps extends StatelessWidget {
  const EntrySteps(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s12),
            child: Semantics(
              label: 'Step ${i + 1} of ${steps.length}. ${steps[i]}',
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.brandFill,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: SvType.label.copyWith(color: c.onBrand),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: SvSpace.s4),
                      child: Text(
                        steps[i],
                        style: SvType.support.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Quiet note under content (surface, radius 16).
class EntryNote extends StatelessWidget {
  const EntryNote(this.text, {super.key, this.icon = SvIcon.info});

  final String text;
  final SvIcon icon;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SvIconView(icon, size: 18, color: c.textSecondaryAa),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Text(
              text,
              style: SvType.meta.copyWith(color: c.textSecondaryAa),
            ),
          ),
        ],
      ),
    );
  }
}

/// Plain centred text button in the primary colour (e.g. "Book a Free Demo
/// Class" under a filled pill). 44 px tall hit area.
class EntryPlainAction extends StatelessWidget {
  const EntryPlainAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(SvRadius.full),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SvTarget.min,
            minWidth: double.infinity,
          ),
          child: Center(
            child: Text(
              label,
              style: SvType.button.copyWith(color: color ?? c.primary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill used on the brand-fill card: gold fill or on-brand outline.
class EntryOnBrandPill extends StatelessWidget {
  const EntryOnBrandPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: outlined ? Colors.transparent : c.accentOnBrand,
          shape: StadiumBorder(
            side: outlined
                ? BorderSide(
                    color: c.onBrand.withValues(alpha: 0.6),
                    width: 1.5,
                  )
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 52,
                minWidth: double.infinity,
              ),
              child: Center(
                child: Text(
                  label,
                  // brandFill on gold keeps ≥ 4.5:1 in both themes (primary does not in Dark).
                  style: SvType.button.copyWith(
                    color: outlined ? c.onBrand : c.brandFill,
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

/// Space between stacked rows.
const Widget entryGap = SizedBox(height: SvSpace.s12);
