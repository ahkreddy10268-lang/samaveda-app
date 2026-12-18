import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/data/branch_stitch.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/presentation/courses_screen.dart';

/// Prepare for Your First Visit — Google Stitch G34: what inspires you,
/// branches, timings, a question before visiting, what to expect, a
/// checklist you can tick (kept on this screen only) and the free demo.
class FirstVisitScreen extends StatefulWidget {
  const FirstVisitScreen({
    super.key,
    required this.onBack,
    required this.onCourses,
    required this.onBranches,
    required this.onBookDemo,
  });

  static const String title = 'Prepare for Your First Visit';

  static const List<String> checklist = <String>[
    'Explore the available courses.',
    'Select a preferred branch.',
    'Review the weekly schedule.',
    'Check the branch address.',
    'Contact the academy if clarification is needed.',
    'Submit a demo request if interested.',
    'Wait for academy confirmation before travelling.',
  ];

  final VoidCallback onBack;
  final VoidCallback onCourses;
  final VoidCallback onBranches;
  final VoidCallback onBookDemo;

  @override
  State<FirstVisitScreen> createState() => _FirstVisitScreenState();
}

class _FirstVisitScreenState extends State<FirstVisitScreen> {
  final Set<int> _done = <int>{};

  void _call() => ExternalLinks.open(
    context,
    AcademyChannels.call,
    failure: 'Could not open the phone app. Call ${AcademyChannels.phone}.',
  );

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            BackLogoBar(onBack: widget.onBack),
            const SizedBox(height: SvSpace.s16),
            Semantics(
              header: true,
              child: Text(
                FirstVisitScreen.title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Everything you need to know before exploring music learning at '
              'SaMaVeDa.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            SvEntrance(
              index: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                child: AspectRatio(
                  aspectRatio: 1.8,
                  child: Image.asset(
                    'assets/stitch/first_visit.jpg',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            _Step(
              icon: Icons.menu_book_outlined,
              title: 'Start with What Inspires You',
              body:
                  'Explore Vocal, Violin and Keyboard to understand the musical '
                  'directions available at SaMaVeDa.',
              action: 'Explore Courses',
              onAction: widget.onCourses,
            ),
            const SizedBox(height: SvSpace.s12),
            _Step(
              icon: Icons.location_on_outlined,
              title: 'Find Your Nearest Branch',
              body:
                  'Explore our five academy locations and check the supplied '
                  'weekly class timings.',
              action: 'Explore Branches',
              onAction: widget.onBranches,
              extra: Wrap(
                spacing: SvSpace.s8,
                runSpacing: SvSpace.s8,
                children: <Widget>[
                  for (final BranchStitch b in BranchStitchContent.all)
                    CategoryTag(b.name),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            _Step(
              icon: Icons.schedule_outlined,
              title: 'Plan Around the Class Timings',
              body:
                  'Each branch has its own weekly timetable. Review the branch '
                  'details before choosing a session.',
              action: 'View Branch Timings',
              onAction: widget.onBranches,
            ),
            const SizedBox(height: SvSpace.s12),
            _Step(
              icon: Icons.call_outlined,
              title: 'Have a Question Before Visiting?',
              body:
                  'Contact the academy if you would like to clarify a branch '
                  'address, class timing or demo arrangement.',
              muted: true,
              extra: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: SvSpace.s8,
                children: <Widget>[
                  Text(
                    AcademyChannels.phone,
                    style: SvType.title.copyWith(color: c.textPrimary),
                  ),
                  SvPill(
                    label: 'Call Academy',
                    expand: false,
                    icon: Icons.call_outlined,
                    onPressed: _call,
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'What to Expect'),
            const SizedBox(height: SvSpace.s12),
            for (final (IconData i, String t, String b)
                in <(IconData, String, String)>[
                  (
                    Icons.explore_outlined,
                    'Explore First',
                    'Take time to understand the available learning offerings.',
                  ),
                  (
                    Icons.map_outlined,
                    'Review Your Location',
                    'Check the exact branch address and Google Maps '
                        'destination.',
                  ),
                  (
                    Icons.event_note_outlined,
                    'Discuss Your Preferred Timing',
                    'Review the supplied weekly schedule and contact the '
                        'academy if you need clarification.',
                  ),
                  (
                    Icons.mark_email_read_outlined,
                    'Wait for Academy Confirmation',
                    'Submitting a demo request does not confirm your visit. '
                        'Wait for the academy to respond.',
                  ),
                ])
              Padding(
                padding: const EdgeInsets.only(bottom: SvSpace.s8),
                child: _Expect(icon: i, title: t, body: b),
              ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.white,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                border: Border.all(color: c.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'First Visit Checklist',
                            style: SvType.h2.copyWith(color: c.primary),
                          ),
                        ),
                      ),
                      Text(
                        '${_done.length}/${FirstVisitScreen.checklist.length}',
                        style: SvType.label.copyWith(color: c.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: SvSpace.s8),
                  for (int i = 0; i < FirstVisitScreen.checklist.length; i++)
                    SvChecklistItem(
                      title: FirstVisitScreen.checklist[i],
                      done: _done.contains(i),
                      onTap: () {
                        SvHaptics.select();
                        setState(
                          () => _done.contains(i)
                              ? _done.remove(i)
                              : _done.add(i),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            BeginJourneyCard(
              title: 'Ready to Take Your First Step?',
              body:
                  'Request a free demo and let the academy know which learning '
                  'direction and branch interest you.',
              note:
                  'Your request will be reviewed by the academy. It is not a '
                  'confirmed visit.',
              onRequest: widget.onBookDemo,
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
    this.extra,
    this.muted = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  final Widget? extra;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? a = action;
    final VoidCallback? on = onAction;
    final Widget? x = extra;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: muted ? c.surface : c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: c.accent),
              const SizedBox(width: SvSpace.s8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SvType.h2.copyWith(color: c.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s8),
          Text(body, style: SvType.caption.copyWith(color: c.textSecondaryAa)),
          if (x != null) ...<Widget>[const SizedBox(height: SvSpace.s12), x],
          if (a != null && on != null) ...<Widget>[
            const SizedBox(height: SvSpace.s12),
            SvPill(
              label: a,
              style: SvPillStyle.outlined,
              expand: false,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: on,
            ),
          ],
        ],
      ),
    );
  }
}

class _Expect extends StatelessWidget {
  const _Expect({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s12),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SvIconTile(icon),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: SvType.title.copyWith(color: c.primary)),
                const SizedBox(height: SvSpace.s4),
                Text(
                  body,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
