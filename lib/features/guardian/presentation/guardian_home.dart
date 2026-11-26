import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../admin/data/academy_records.dart';
import '../../admin/data/academy_repository.dart';
import '../../branches/data/branch_catalog.dart';
import '../../courses/data/course_catalog.dart';
import '../../identity/domain/session.dart';

/// Signed-in guardian: the children the academy has linked to this
/// account (read straight from Firestore; rules allow only linked
/// children). The full Parent experience is its own batch.
class GuardianHome extends StatelessWidget {
  const GuardianHome({
    super.key,
    required this.session,
    required this.repository,
    required this.onSignOut,
  });

  final ActiveSession session;
  final AcademyRepository repository;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: BrandPage(
            title: 'My Family',
            subtitle: session.label,
            children: <Widget>[
              const SizedBox(height: AppSpace.xxl),
              const SectionHeader(title: 'Your children'),
              StreamBuilder<List<StudentRecord>>(
                stream: repository.childrenOf(session.guardianId ?? '_'),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<StudentRecord>> snap,
                    ) {
                      if (snap.hasError) {
                        return const BrandEmptyState(
                          icon: Icons.cloud_off_outlined,
                          title: "Couldn't load your family",
                          message: 'Check your connection and try again.',
                        );
                      }
                      final List<StudentRecord>? kids = snap.data;
                      if (kids == null) {
                        return const Padding(
                          padding: EdgeInsets.all(AppSpace.xxl),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (kids.isEmpty) {
                        return const BrandEmptyState(
                          icon: Icons.child_care_outlined,
                          title: 'No children linked yet',
                          message:
                              'The academy links your children to your account '
                              'at admission.',
                        );
                      }
                      return Column(
                        children: <Widget>[
                          for (final StudentRecord k in kids)
                            _ChildCard(student: k),
                        ],
                      );
                    },
              ),
              const SizedBox(height: AppSpace.xxl),
              _InfoCard(
                icon: Icons.forum_outlined,
                title: 'Family Engagement Hub',
                message:
                    'Updates and messages from teachers will appear here when '
                    'it opens.',
              ),
              const SizedBox(height: AppSpace.m),
              _InfoCard(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy & consent',
                message:
                    "The academy's privacy notice and consent form will appear "
                    'here before any of your family\'s information is '
                    'collected.',
              ),
              const SizedBox(height: AppSpace.xxl),
              PillButton.outlined(label: 'Sign out', onPressed: onSignOut),
              const SizedBox(height: AppSpace.s),
              Text(
                'Signed in as a parent or guardian.',
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.student});

  final StudentRecord student;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String courses = <String>[
      for (final String c in student.courseIds) ?CourseCatalog.byId(c)?.name,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.m),
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.l),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: scheme.primary,
                child: Text(
                  student.firstName.isEmpty ? '?' : student.firstName[0],
                  style: text.titleMedium?.copyWith(
                    color: AppTokens.of(context).iconOnBrand,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      student.fullName,
                      style: text.titleMedium?.copyWith(fontSize: 18),
                    ),
                    Text(
                      '${BranchCatalog.byId(student.branchId)?.title ?? student.branchId}'
                      '${courses.isEmpty ? '' : ' · $courses'}',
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
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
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
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.surfaceContainer, width: 1.5),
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
    );
  }
}
