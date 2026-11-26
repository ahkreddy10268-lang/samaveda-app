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
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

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
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? label = actionLabel;
    final String? second = secondaryLabel;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxl),
      child: Container(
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
            Icon(icon, size: 36, color: scheme.secondary),
            const SizedBox(height: AppSpace.l),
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
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxl),
                  shape: const StadiumBorder(),
                  textStyle: text.labelLarge,
                ),
                child: Text(label, textAlign: TextAlign.center),
              ),
            ],
            if (second != null)
              TextButton(
                onPressed: onSecondary,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.primary,
                  minimumSize: const Size(48, 48),
                  textStyle: text.labelLarge?.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
                child: Text(second),
              ),
          ],
        ),
      ),
    );
  }
}
