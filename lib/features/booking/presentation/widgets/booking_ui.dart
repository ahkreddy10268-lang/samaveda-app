import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/detail_scaffold.dart';

/// Booking steps shown in the progress row.
const List<String> bookingSteps = <String>['Class', 'Details', 'Review'];

/// One booking step: back button, Cormorant title, subtitle, progress row,
/// scrolling [children] above a sticky primary CTA.
class BookingPage extends StatelessWidget {
  const BookingPage({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
    required this.children,
    this.busy = false,
  });

  final int step;
  final String title;
  final String subtitle;
  final String ctaLabel;

  /// Null disables the CTA.
  final VoidCallback? onCta;
  final List<Widget> children;

  /// Shows progress on the CTA and blocks a second tap.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: DetailScaffold(
            ctaLabel: busy ? 'Sending…' : ctaLabel,
            onCta: busy ? null : onCta,
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.s,
                  AppSpace.s,
                  AppSpace.l,
                  AppSpace.xxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      BackSquareButton(
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                        background: scheme.surfaceContainer,
                        iconColor: scheme.primary,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpace.s),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpace.l),
                            BookingProgress(current: step),
                            ...children,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma stepper: done = maroon disc with gold check, current = gold disc
/// with its number, upcoming = sand disc; labels beside, short rules
/// between. Wraps on narrow screens or large text.
class BookingProgress extends StatelessWidget {
  const BookingProgress({super.key, required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      label:
          'Step ${current + 1} of ${bookingSteps.length}: '
          '${bookingSteps[current]}',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpace.m,
        runSpacing: AppSpace.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (int i = 0; i < bookingSteps.length; i++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < current
                        ? scheme.primary
                        : i == current
                        ? tokens.ctaBackground
                        : scheme.surfaceContainer,
                  ),
                  child: i < current
                      ? Icon(Icons.check, size: 14, color: tokens.iconOnBrand)
                      : Text(
                          '${i + 1}',
                          style: text.labelMedium?.copyWith(
                            color: i == current
                                ? tokens.ctaForeground
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                ),
                const SizedBox(width: AppSpace.s),
                Text(
                  bookingSteps[i],
                  style: text.labelMedium?.copyWith(
                    color: i == current
                        ? tokens.link
                        : i < current
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Numbered step heading ("1. Select Your Course").
class BookingSection extends StatelessWidget {
  const BookingSection(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.xxl, bottom: AppSpace.m),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
    ),
  );
}

/// Figma "Booking Details" card: sand, 1 pt gold border, 20 pt radius,
/// label/value rows.
class BookingDetailsCard extends StatelessWidget {
  const BookingDetailsCard({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.secondary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: text.titleLarge?.copyWith(fontSize: 18)),
          ),
          for (final (String label, String value) in rows)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.m),
              child: MergeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.m,
                  children: <Widget>[
                    Text(
                      label,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      value,
                      style: text.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Calm notice (sand, icon, title, body), e.g. "Scheduling opens soon".
class BookingNotice extends StatelessWidget {
  const BookingNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.l),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: scheme.secondary),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    message,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
