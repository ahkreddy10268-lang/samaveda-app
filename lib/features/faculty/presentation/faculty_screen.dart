import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../guest/data/figma_drafts.dart';
import '../../guest/screens/figma_draft_views.dart';

/// Our gurus (inventory GU03, Figma `12703:1906`). No faculty profile,
/// photograph or qualification is approved yet (D13), so this is an
/// intentional unavailable state, never sample teachers. Profiles drop in
/// here once the academy approves them.
class FacultyScreen extends StatelessWidget {
  const FacultyScreen({
    super.key,
    required this.onBack,
    required this.onBookDemo,
    required this.onExploreCourses,
    this.onFindBranch,
  });

  static const String title = 'Our teachers';

  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final VoidCallback onExploreCourses;

  /// Opens the branch list; hidden when not wired.
  final VoidCallback? onFindBranch;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    // Content-review builds: the Figma faculty frame as a Draft.
    final bool draft = FigmaDraftViews.on(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s,
        AppSpace.s,
        AppSpace.l,
        AppSpace.x4l,
      ),
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: BackSquareButton(
            tooltip: 'Back',
            onPressed: onBack,
            background: scheme.surfaceContainer,
            iconColor: scheme.primary,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: AppSpace.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  draft ? FigmaDrafts.facultyTitle : title,
                  style: text.displaySmall?.copyWith(color: scheme.primary),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                draft
                    ? FigmaDrafts.facultySubtitle
                    : 'The teachers of Vocal, Violin and Keyboard',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (draft) ...<Widget>[
                const SizedBox(height: AppSpace.xl),
                const FacultyDraftList(),
              ] else ...<Widget>[
                BrandEmptyState(
                  icon: Icons.school_outlined,
                  title: 'Faculty profiles are coming',
                  message:
                      'The academy will introduce its teachers here once their '
                      'profiles and photographs are approved. Until then, a '
                      'free demo class is the best way to experience how the '
                      'academy teaches.',
                  actionLabel: 'Book a Free Demo Class',
                  demoAction: true,
                  onAction: onBookDemo,
                  secondaryLabel: 'Explore the courses',
                  onSecondary: onExploreCourses,
                ),
                const SizedBox(height: AppSpace.xxl),
                Semantics(
                  header: true,
                  child: Text('What they teach', style: text.titleLarge),
                ),
                const SizedBox(height: AppSpace.m),
                HomeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'The academy teaches three courses.',
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpace.m),
                      const Wrap(
                        spacing: AppSpace.s,
                        runSpacing: AppSpace.s,
                        children: <Widget>[
                          HomeTag('Vocal'),
                          HomeTag('Violin'),
                          HomeTag('Keyboard'),
                        ],
                      ),
                      if (onFindBranch
                          case final VoidCallback find) ...<Widget>[
                        const SizedBox(height: AppSpace.l),
                        NavRow(
                          icon: Icons.location_on_outlined,
                          title: 'Find a branch',
                          subtitle: 'Five branches across Hyderabad',
                          onTap: find,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
