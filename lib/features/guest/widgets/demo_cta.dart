import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/pill_button.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';

/// Book Your Demo (Figma `screen-demo-booking`, node 12652:22023).
///
/// Course and branch come from the confirmed catalogues. There is no booking
/// backend yet, so: no dates or time slots are shown (none are invented),
/// and "Continue Booking" says plainly that no request was sent instead of
/// pretending a booking succeeded.
class DemoRequestScreen extends StatefulWidget {
  const DemoRequestScreen({super.key, this.courseId, this.branchId});

  /// Pre-selections when opened from a course or branch page.
  final String? courseId;
  final String? branchId;

  static const String title = 'Book Your Demo';
  static const String notSentTitle = 'Online booking opens soon';

  @override
  State<DemoRequestScreen> createState() => _DemoRequestScreenState();
}

class _DemoRequestScreenState extends State<DemoRequestScreen> {
  late Course? _course = widget.courseId == null
      ? null
      : CourseCatalog.byId(widget.courseId!);
  late Branch? _branch = widget.branchId == null
      ? null
      : BranchCatalog.byId(widget.branchId!);

  bool get _ready => _course != null && _branch != null;

  Future<void> _continue() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (BuildContext context) =>
        _NotSentSheet(course: _course!, branch: _branch!),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    Widget step(String label) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxl, bottom: AppSpace.m),
      child: Semantics(
        header: true,
        child: Text(label, style: text.titleLarge?.copyWith(fontSize: 20)),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars,
      child: Scaffold(
        body: SafeArea(
          child: DetailScaffold(
            ctaLabel: 'Continue Booking',
            onCta: _ready ? _continue : null,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                DemoRequestScreen.title,
                                style: text.displaySmall?.copyWith(
                                  color: scheme.primary,
                                  height: null,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              'Take your first step on the traditional path.',
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            step('1. Select Your Course'),
                            for (final Course c in CourseCatalog.courses)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpace.s,
                                ),
                                child: _CourseOption(
                                  course: c,
                                  selected: _course?.id == c.id,
                                  onTap: () => setState(() => _course = c),
                                ),
                              ),
                            step('2. Preferred Branch'),
                            Wrap(
                              spacing: AppSpace.s,
                              runSpacing: AppSpace.s,
                              children: <Widget>[
                                for (final Branch b in BranchCatalog.branches)
                                  ChoiceChip(
                                    label: Text(b.name),
                                    selected: _branch?.id == b.id,
                                    onSelected: (_) =>
                                        setState(() => _branch = b),
                                    showCheckmark: false,
                                    shape: const StadiumBorder(),
                                    side: BorderSide.none,
                                    backgroundColor: scheme.surfaceContainer,
                                    selectedColor: scheme.primary,
                                    labelStyle: text.labelMedium?.copyWith(
                                      color: _branch?.id == b.id
                                          ? scheme.onPrimary
                                          : scheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                            step('3. Date & Time'),
                            const _ScheduleSoon(),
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

/// Figma discipline card: radio, Cormorant name, gold "FREE DEMO CLASS".
class _CourseOption extends StatelessWidget {
  const _CourseOption({
    required this.course,
    required this.selected,
    required this.onTap,
  });

  final Course course;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppTokens tokens = AppTokens.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: '${course.name}, free demo class',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: selected ? scheme.primary : tokens.cardBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.l,
              vertical: AppSpace.l,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpace.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(course.name, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'FREE DEMO CLASS',
                        style: text.labelSmall?.copyWith(
                          color: tokens.link,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Honest stand-in for Figma's date picker and time slots.
class _ScheduleSoon extends StatelessWidget {
  const _ScheduleSoon();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.event_outlined, color: scheme.secondary),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Scheduling opens soon', style: text.titleMedium),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Available demo dates and times will appear here once '
                  'online scheduling is live.',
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

/// Shown on Continue Booking: makes clear nothing was submitted.
class _NotSentSheet extends StatelessWidget {
  const _NotSentSheet({required this.course, required this.branch});

  final Course course;
  final Branch branch;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(child: Text(value, style: text.titleMedium)),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xxl,
          0,
          AppSpace.xxl,
          AppSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                DemoRequestScreen.notSentTitle,
                style: text.displaySmall?.copyWith(
                  color: scheme.primary,
                  fontSize: 24,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              "Online demo booking isn't live yet, so no request has been "
              'sent.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: AppSpace.l),
            row('Course', course.name),
            row('Branch', branch.name),
            const SizedBox(height: AppSpace.l),
            PillButton.filled(
              label: 'Done',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
