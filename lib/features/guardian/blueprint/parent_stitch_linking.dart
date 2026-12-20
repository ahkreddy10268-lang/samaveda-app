import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../student/blueprint/bp_kit.dart';
import 'parent_data.dart';
import 'pp_shell.dart';

/// Google Stitch parent batch D: how child linking works, child
/// successfully linked, and enrol another learner. Linking itself is done
/// by the academy; nothing here links, enrols or sends anything.

/// Numbered steps (the content is a real sequence).
class ParentSteps extends StatelessWidget {
  const ParentSteps(this.steps, {super.key});

  /// (title, body); body may be empty.
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s12),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        steps[i].$1,
                        style: SvType.bodyBold.copyWith(color: c.textPrimary),
                      ),
                      if (steps[i].$2.isNotEmpty)
                        Text(
                          steps[i].$2,
                          style: SvType.body.copyWith(color: c.textSecondaryAa),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

Widget _eyebrow(BuildContext context, String s) =>
    Text(s, style: SvType.label.copyWith(color: SvColors.of(context).gold700));

Widget _muted(BuildContext context, String s) => Text(
  s,
  style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
);

/// Stitch parent-how-child-linking-works.
class ParentLinkingGuide extends StatelessWidget {
  const ParentLinkingGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    return BpPage(
      title: 'How Child Linking Works',
      gap: 16,
      children: <Widget>[
        _eyebrow(context, 'Parent Guide'),
        _muted(
          context,
          "We'll help connect your parent account with your child's SaMaVeDa "
          'learning journey.',
        ),
        const ParentSteps(<(String, String)>[
          (
            'Connect with the Academy',
            'Contact the SaMaVeDa team or your learning branch to let them '
                'know that you are the parent or guardian.',
          ),
          (
            'Verification',
            'The academy verifies the parent or guardian relationship and the '
                'relevant student information.',
          ),
          (
            'Your Family Is Connected',
            "After successful academy verification and linking, your child's "
                'profile appears in your Family Overview. Adding another child '
                'never removes or replaces your existing linked children.',
          ),
        ]),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Why does the academy link profiles?',
                style: SvType.bodyBold.copyWith(
                  color: SvColors.of(context).textPrimary,
                ),
              ),
              _muted(
                context,
                "This helps ensure that each child's learning information is "
                'connected to the correct parent or guardian account.',
              ),
            ],
          ),
        ),
        SvPill(
          label: 'Contact the Academy',
          icon: Icons.call_outlined,
          onPressed: () => callAcademy(context),
        ),
        SvPill(
          label: 'Back to Family',
          style: SvPillStyle.outlined,
          onPressed: () => ppGo(context, ParentShell.family),
        ),
        if (scope.data.synthetic && scope.current != null)
          SvTextAction(
            label: 'Preview: once your child is linked',
            onPressed: () => ppOpen(context, const ParentChildLinked()),
          ),
      ],
    );
  }
}

/// Stitch parent-child-successfully-linked, for the selected child.
class ParentChildLinked extends StatelessWidget {
  const ParentChildLinked({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final SvColors c = SvColors.of(context);
    final ParentChild child = scope.current!;
    return BpPage(
      title: 'Connected',
      gap: 16,
      children: <Widget>[
        if (scope.data.synthetic)
          Text(
            'TEST RECORDS ONLY · Illustrative family link preview.',
            style: SvType.overline.copyWith(color: c.textSecondaryAa),
          ),
        Center(child: SvIconTile(Icons.family_restroom_outlined, gold: true)),
        Semantics(
          header: true,
          child: Text(
            'Your Family Is Connected!',
            textAlign: TextAlign.center,
            style: SvType.h2.copyWith(color: c.textPrimary),
          ),
        ),
        Text(
          "Your child's SaMaVeDa journey is now part of your Parent Portal.",
          textAlign: TextAlign.center,
          style: SvType.body.copyWith(color: c.textSecondaryAa),
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _eyebrow(context, 'Linked Student Profile'),
              Text(child.name, style: SvType.h3.copyWith(color: c.textPrimary)),
              _muted(context, '${child.course} · ${child.branch}'),
            ],
          ),
        ),
        Text(
          "What's Next?",
          style: SvType.bodyBold.copyWith(color: c.textPrimary),
        ),
        for (final String s in const <String>[
          "View your child's profile.",
          'Check confirmed class information when available.',
          "Explore your child's learning journey.",
          'Stay connected with academy announcements.',
        ])
          _muted(context, '• $s'),
        SvPill(
          label: 'Go to Family Dashboard',
          onPressed: () => ppGo(context, ParentShell.family),
        ),
        SvPill(
          label: 'View Child Profile',
          style: SvPillStyle.outlined,
          onPressed: () => ppGo(context, ParentShell.profile),
        ),
      ],
    );
  }
}

/// Stitch parent-enrol-another-child. Admission requests are not in the
/// app yet (step 6), so Continue says so instead of pretending to start one.
class ParentEnrolAnother extends StatefulWidget {
  const ParentEnrolAnother({super.key});

  @override
  State<ParentEnrolAnother> createState() => _ParentEnrolAnotherState();
}

class _ParentEnrolAnotherState extends State<ParentEnrolAnother> {
  int? _who;

  Future<void> _continue() async {
    final bool call = await showSvDialog(
      context,
      title: 'Admissions open in the app soon',
      message:
          'Starting an admission from the app is not available yet. The '
          'academy can enrol ${_who == 1 ? 'you' : 'your child'} by phone '
          'today.',
      actionLabel: 'Contact the Academy',
      cancelLabel: 'Close',
    );
    if (call && mounted) await callAcademy(context);
  }

  @override
  Widget build(BuildContext context) {
    final ParentData data = ParentScope.of(context).data;
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Enrol Another Learner',
      gap: 16,
      children: <Widget>[
        _eyebrow(context, 'Parent Space'),
        _muted(
          context,
          'Start an admission for another child, or for yourself.',
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Your details are ready',
                style: SvType.bodyBold.copyWith(color: c.textPrimary),
              ),
              SvInfoRow(
                label: 'Parent name',
                value: data.parentName ?? 'From your academy record',
              ),
              SvInfoRow(
                label: 'Account',
                value: data.account ?? 'Your registered mobile',
              ),
              _muted(context, "We'll fill these in for you."),
            ],
          ),
        ),
        Text(
          'Who will be learning?',
          style: SvType.h3.copyWith(color: c.textPrimary),
        ),
        for (final (int i, String title, String body)
            in const <(int, String, String)>[
              (0, 'A new child', 'Add their name and age on the next step.'),
              (
                1,
                'Myself',
                "Learn alongside your family. Your classes will appear as 'Me' in "
                    'your family view.',
              ),
            ])
          Semantics(
            selected: _who == i,
            button: true,
            child: BpCard(
              borderColor: _who == i ? c.primary : null,
              onTap: () {
                SvHaptics.select();
                setState(() => _who = i);
              },
              child: Row(
                children: <Widget>[
                  Icon(
                    _who == i
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: c.primary,
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: SvType.bodyBold.copyWith(color: c.textPrimary),
                        ),
                        _muted(context, body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Text(
          'What happens next',
          style: SvType.bodyBold.copyWith(color: c.textPrimary),
        ),
        const ParentSteps(<(String, String)>[
          (
            "Choose the course and how you'd like to learn (online or at a "
                'branch)',
            '',
          ),
          ('The academy reviews your request', ''),
          (
            'After your first payment is verified, the new learner appears in '
                'your family view',
            '',
          ),
        ]),
        SvPill(
          label: 'Continue to Admission',
          onPressed: _who == null ? null : _continue,
        ),
      ],
    );
  }
}
