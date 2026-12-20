import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Tab page with the Course Directory header style: Cormorant 28 maroon
/// title, optional grey subtitle, then [children], scrolling.
class BrandPage extends StatelessWidget {
  const BrandPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.header,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Replaces the title and subtitle (Stitch admin headers).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? sub = subtitle;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.l,
        AppSpace.l,
        AppSpace.xxl,
      ),
      children: <Widget>[
        if (header case final Widget h)
          h
        else ...<Widget>[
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
        ...children,
      ],
    );
  }
}

/// Figma empty-state card (final User flow screens › Empty States): sand
/// card, gold line icon, Cormorant title, short message, maroon pill
/// action and an optional secondary text action.
class BrandEmptyState extends StatelessWidget {
  const BrandEmptyState({
    super.key,
    this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.thirdLabel,
    this.onThird,
    this.demoAction = false,
  });

  /// The action is the guest demo CTA: gold pill (D27).
  final bool demoAction;

  /// Shown above the title; the canonical Guest Events and Community
  /// frames have none.
  final IconData? icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// A second link beside [secondaryLabel] (Figma: "See branches" ·
  /// "Community", "See events" · "About us").
  final String? thirdLabel;
  final VoidCallback? onThird;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? label = actionLabel;
    final String? second = secondaryLabel;
    final String? third = thirdLabel;
    final IconData? i = icon;
    Widget link(String l, VoidCallback? go) => TextButton(
      onPressed: go,
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size(48, 48),
        textStyle: third == null
            ? text.labelLarge?.copyWith(decoration: TextDecoration.underline)
            : text.labelLarge,
      ),
      child: Text(l),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxl),
      child: Container(
        // Full width everywhere, so a card never hugs its text while the
        // actions around it span the screen (review V-14).
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.x3l,
          AppSpace.xl,
          AppSpace.xxl,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          children: <Widget>[
            if (i != null) ...<Widget>[
              Icon(i, size: 36, color: scheme.secondary),
              const SizedBox(height: AppSpace.l),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (label != null) ...<Widget>[
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: demoAction
                      ? AppTokens.of(context).ctaBackground
                      : scheme.primary,
                  foregroundColor: demoAction
                      ? AppTokens.of(context).ctaForeground
                      : scheme.onPrimary,
                  // The Guest demo CTA spans the card, as in Figma.
                  minimumSize: Size(demoAction ? double.infinity : 48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxl),
                  shape: const StadiumBorder(),
                  textStyle: text.labelLarge,
                ),
                child: Text(label, textAlign: TextAlign.center),
              ),
            ],
            if (second != null && third != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s),
                child: Row(
                  children: <Widget>[
                    Expanded(child: link(second, onSecondary)),
                    Expanded(child: link(third, onThird)),
                  ],
                ),
              )
            else if (second != null)
              link(second, onSecondary),
          ],
        ),
      ),
    );
  }
}
