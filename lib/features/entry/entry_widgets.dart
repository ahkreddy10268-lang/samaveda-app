import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// Back button, large title, scrolling content and a bottom action that
/// stays above the keyboard. Used by every form and explainer screen.
class EntryScaffold extends StatelessWidget {
  const EntryScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.bottom,
    this.showBack = true,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bottom;
  final bool showBack;

  /// Shown above the title (state screens use an icon disc).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      appBar: showBack ? const SvAppBar(title: '') : null,
      body: SafeArea(
        top: !showBack,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  SvSpace.screen,
                  SvSpace.s8,
                  SvSpace.screen,
                  SvSpace.s24,
                ),
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(height: SvSpace.s20),
                  ],
                  SvScreenTitle(title, subtitle: subtitle),
                  const SizedBox(height: SvSpace.s16),
                  ...children,
                ],
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SvSpace.screen,
                  SvSpace.s8,
                  SvSpace.screen,
                  SvSpace.s16,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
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
