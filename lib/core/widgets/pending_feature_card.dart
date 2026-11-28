import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// A designed feature that is not open yet (design decision D3): gold
/// outline icon, Cormorant title, what it will do, and what it waits for.
/// It has no button, so nothing on it pretends to work.
class PendingFeatureCard extends StatelessWidget {
  const PendingFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.waitingFor,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Plain-language reason it is unavailable, e.g. "Opens when …".
  final String? waitingFor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? waiting = waitingFor;
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpace.l),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTokens.of(context).ctaBackground
                    .withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: scheme.primary),
            ),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(title, style: text.titleMedium),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    message,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (waiting != null) ...<Widget>[
                    const SizedBox(height: AppSpace.s),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: AppTokens.of(context).navIconInactive,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: Text(
                            waiting,
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
