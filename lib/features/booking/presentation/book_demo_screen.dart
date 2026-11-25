import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/demo_request_repository.dart';
import 'booking_details_screen.dart';
import 'widgets/booking_ui.dart';

/// Step 1 — Book Your Demo (Figma `screen-demo-booking`, node 12652:22023).
///
/// Course and branch come from the confirmed catalogues (pre-selected when
/// opened from a course or branch page). Date and time stay "opens soon":
/// no availability is invented.
class DemoRequestScreen extends StatefulWidget {
  const DemoRequestScreen({
    super.key,
    this.courseId,
    this.branchId,
    this.repository = const UnconnectedDemoRequestRepository(),
  });

  final String? courseId;
  final String? branchId;
  final DemoRequestRepository repository;

  static const String title = 'Book Your Demo';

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

  void _continue() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookingDetailsScreen(
        course: _course!,
        branch: _branch!,
        repository: widget.repository,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return BookingPage(
      step: 0,
      title: DemoRequestScreen.title,
      subtitle: 'Take your first step on the traditional path.',
      ctaLabel: 'Continue',
      onCta: _course != null && _branch != null ? _continue : null,
      children: <Widget>[
        const BookingSection('1. Select Your Course'),
        for (final Course c in CourseCatalog.courses)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s),
            child: _CourseOption(
              course: c,
              selected: _course?.id == c.id,
              onTap: () => setState(() => _course = c),
            ),
          ),
        const BookingSection('2. Preferred Branch'),
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: <Widget>[
            for (final Branch b in BranchCatalog.branches)
              ChoiceChip(
                label: Text(b.name),
                selected: _branch?.id == b.id,
                onSelected: (_) => setState(() => _branch = b),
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
        const BookingSection('3. Date & Time'),
        const BookingNotice(
          icon: Icons.event_outlined,
          title: 'Scheduling opens soon',
          message:
              'Available demo dates and times will appear here once online '
              'scheduling is live.',
        ),
      ],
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
            padding: const EdgeInsets.all(AppSpace.l),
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
