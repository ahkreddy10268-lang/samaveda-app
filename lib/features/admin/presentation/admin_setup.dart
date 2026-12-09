import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/pending_feature_card.dart';
import 'admin_common.dart';

/// Blueprint v2 A13 "Academy setup" (`12706:3588`): the five open academy
/// decisions. Teaching structure opens A14.
class AcademySetupScreen extends StatelessWidget {
  const AcademySetupScreen({super.key});

  static const String _needed = 'Decision needed from the academy';

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Academy setup',
    subtitle: 'Decisions the academy still needs to make',
    children: <Widget>[
      const PendingFeatureCard(
        icon: Icons.tune_outlined,
        title: 'Firebase project and billing',
        message: 'Needed before anything goes live.',
        waitingFor: _needed,
      ),
      const SizedBox(height: SvSpace.s12),
      const PendingFeatureCard(
        icon: Icons.shield_outlined,
        title: 'Privacy, consent and retention',
        message: "Needed before real families' details are stored.",
        waitingFor: _needed,
      ),
      const SizedBox(height: SvSpace.s12),
      const PendingFeatureCard(
        icon: Icons.mail_outline,
        title: 'Staff email and admin two-step sign-in',
        message: 'Needed to invite real staff.',
        waitingFor: _needed,
      ),
      const SizedBox(height: SvSpace.s12),
      const PendingFeatureCard(
        icon: Icons.person_outline,
        title: 'Student sign-in age',
        message: 'Needed before students get accounts.',
        waitingFor: _needed,
      ),
      const SizedBox(height: SvSpace.s12),
      Semantics(
        button: true,
        hint: 'Opens teaching setup',
        child: InkWell(
          borderRadius: BorderRadius.circular(SvRadius.xl),
          onTap: () => openPage(context, const TeachingSetupScreen()),
          child: const PendingFeatureCard(
            icon: Icons.groups_outlined,
            title: 'Teaching structure',
            message: 'Needed for classes, schedules and attendance.',
            waitingFor: _needed,
          ),
        ),
      ),
    ],
  );
}

/// Blueprint v2 A14 "Teaching setup" (`12706:3670`): layout only until
/// academy decision 5. Rows are previews, not actions.
class TeachingSetupScreen extends StatelessWidget {
  const TeachingSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    Widget row(IconData icon, String title, String placeholder) => Padding(
      padding: const EdgeInsets.only(top: SvSpace.s12),
      child: Container(
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              backgroundColor: scheme.primary,
              child: Icon(icon, color: scheme.onPrimary, size: 20),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: text.titleMedium),
                  Text(
                    placeholder,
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
    return DetailPage(
      title: 'Teaching setup',
      children: <Widget>[
        const LayoutPreviewNote(
          'Layout preview: [bracketed] labels are placeholders.',
        ),
        const SizedBox(height: SvSpace.s12),
        const PendingFeatureCard(
          icon: Icons.hourglass_empty_outlined,
          title: 'Not open yet',
          message:
              'Assign teachers to courses and branches, create classes and '
              'add students to them.',
          waitingFor: 'Academy decision 5: teaching structure.',
        ),
        Semantics(
          label:
              'Layout preview of teachers, classes and schedules. Nothing '
              'is set up yet.',
          excludeSemantics: true,
          child: Column(
            children: <Widget>[
              row(
                Icons.groups_outlined,
                'Teachers',
                '[n] teachers · courses and branches',
              ),
              row(
                Icons.calendar_month_outlined,
                'Classes',
                '[n] classes · teacher, branch, students',
              ),
              row(
                Icons.schedule_outlined,
                'Schedules',
                '[Who publishes class times]',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
