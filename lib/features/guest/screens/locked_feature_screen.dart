import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/pending.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';

/// Members-only areas a guest can see but not open.
enum LockedFeature {
  learning(
    icon: Icons.menu_book_outlined,
    title: 'Learning Begins After Enrollment',
    message:
        'Lessons, Practice and feedback open to enrolled students after '
        'sign-in.',
    figmaFeatures: Pending(
      kReleaseMode
          ? <(String, String)>[]
          : <(String, String)>[
              (
                'Weekly Video Lessons',
                'Lineage-pure ragas recorded by teachers',
              ),
              (
                'Assignments & Feedback',
                'Submit recordings for customized critique',
              ),
              (
                'Swara Practice Tools',
                'Interactive digital shruti tanpura helpers',
              ),
              (
                'Concert Perform Tracker',
                'Stage metrics, Sabha points & progress log',
              ),
            ],
    ),
  ),
  schedule(
    icon: Icons.event_note_outlined,
    title: 'Your Schedule Awaits',
    message:
        'Class schedules and batches become available to enrolled students '
        'after sign-in.',
    figmaFeatures: Pending(
      kReleaseMode
          ? <(String, String)>[]
          : <(String, String)>[
              (
                'Flexible Timings Available',
                'We offer several weekly slots across morning, afternoon, and '
                    'evening batches to fit working professionals and students alike.',
              ),
            ],
    ),
  );

  const LockedFeature({
    required this.icon,
    required this.title,
    required this.message,
    required this.figmaFeatures,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Figma's feature promises; unverified, review builds only.
  final Pending<List<(String, String)>> figmaFeatures;
}

/// Guest restriction screen (Figma `screen-locked-learning`,
/// `screen-locked-schedule`). Guests cannot access Learning or Scheduling;
/// this explains why and offers the demo class and course discovery.
class LockedFeatureScreen extends StatelessWidget {
  const LockedFeatureScreen({
    super.key,
    required this.feature,
    required this.onBookDemo,
    required this.onExploreCourses,
  });

  final LockedFeature feature;
  final VoidCallback onBookDemo;
  final VoidCallback onExploreCourses;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    final Pending<List<(String, String)>> features = feature.figmaFeatures;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: DetailScaffold(
            ctaLabel: 'Book a Free Demo Class',
            onCta: onBookDemo,
            slivers: <Widget>[
              SliverPadding(
                // Symmetric so the centred title and message stay centred;
                // the back button keeps its 8 pt Figma inset.
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.l,
                  AppSpace.s,
                  AppSpace.l,
                  AppSpace.xxl,
                ),
                sliver: SliverList.list(
                  children: <Widget>[
                    Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: Transform.translate(
                        offset: const Offset(-AppSpace.s, 0),
                        child: BackSquareButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          background: scheme.surfaceContainer,
                          iconColor: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.l),
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Icon(feature.icon, size: 36, color: scheme.primary),
                            Positioned(
                              right: 12,
                              bottom: 12,
                              child: Icon(
                                Icons.lock,
                                size: 16,
                                color: scheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.l),
                    Semantics(
                      header: true,
                      child: Text(
                        feature.title,
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          color: scheme.primary,
                          fontSize: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s),
                    Text(
                      feature.message,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (DraftContent.visible(
                      context,
                      verified: features.verified,
                    )) ...<Widget>[
                      const SizedBox(height: AppSpace.xl),
                      DraftContent(
                        verified: features.verified,
                        child: Column(
                          children: <Widget>[
                            for (final (String t, String d) in features.value)
                              Container(
                                margin: const EdgeInsets.only(
                                  bottom: AppSpace.s,
                                ),
                                padding: const EdgeInsets.all(AppSpace.l),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.star_border,
                                      color: tokens.iconOnBrand,
                                    ),
                                    const SizedBox(width: AppSpace.m),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(t, style: text.titleMedium),
                                          Text(d, style: text.bodySmall),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.xl),
                    Center(
                      child: TextButton(
                        onPressed: onExploreCourses,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.primary,
                          minimumSize: const Size(48, 48),
                          textStyle: text.labelLarge?.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        child: const Text('Explore our courses'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
