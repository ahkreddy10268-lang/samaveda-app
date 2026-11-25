import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'pill_button.dart';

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

/// Figma `empty-state-container` pattern: 100 pt sand tile with a maroon
/// icon, Cormorant title, grey message, optional outlined action.
class BrandEmptyState extends StatelessWidget {
  const BrandEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: AppSpace.x4l,
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 44, color: scheme.primary),
          ),
          const SizedBox(height: 28),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(
              color: scheme.primary,
              fontSize: 24,
              height: null,
            ),
          ),
          const SizedBox(height: AppSpace.m),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (label != null) ...<Widget>[
            const SizedBox(height: 28),
            PillButton.outlined(label: label, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
