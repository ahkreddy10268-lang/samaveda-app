import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';

import '../../../core/theme/app_tokens.dart';
import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/demo_request_repository.dart';
import '../domain/demo_request.dart';
import 'booking_details_screen.dart';
import 'widgets/booking_ui.dart';

/// Step 1 — Book Your Demo (Figma `screen-demo-booking`, node 12652:22023).
///
/// Course and branch come from the confirmed catalogues (pre-selected when
/// opened from a course or branch page). Date and time are a preference
/// (next 14 days; morning, afternoon or evening), not availability: the
/// academy confirms the actual slot, and the page says so.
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
  DateTime? _date;
  PreferredTime? _time;

  /// Contact details from the Details step, kept if the guest comes back
  /// here from Review to change the course, branch or schedule.
  DemoRequest? _draft;

  /// The next 14 days, starting tomorrow.
  late final List<DateTime> _days = () {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return <DateTime>[
      for (int i = 1; i <= 14; i++) today.add(Duration(days: i)),
    ];
  }();

  bool get _ready =>
      _course != null && _branch != null && _date != null && _time != null;

  void _continue() {
    unawaited(Sound.cue(SoundCue.step1));
    Navigator.of(context).push(
      guestRoute<void>(
        builder: (_) => BookingDetailsScreen(
          course: _course!,
          branch: _branch!,
          preferredDate: _date,
          preferredTime: _time,
          repository: widget.repository,
          draft: _draft,
          onDraft: (DemoRequest d) => _draft = d,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return BookingPage(
      // Figma stepper: each of Course, Branch, Schedule ticks once chosen.
      step: _course == null
          ? 0
          : _branch == null
          ? 1
          : 2,
      title: DemoRequestScreen.title,
      subtitle: 'Take your first step on the traditional path.',
      ctaLabel: 'Continue Booking',
      onCta: _ready ? _continue : null,
      children: <Widget>[
        const BookingSection('1. Select Your Discipline'),
        for (final Course c in CourseCatalog.courses)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s),
            child: _CourseOption(
              course: c,
              selected: _course?.id == c.id,
              onTap: () => setState(() => _course = c),
            ),
          ),
        const BookingSection('2. Preferred Campus'),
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
        _DateField(
          date: _date,
          onTap: () async {
            final DateTime? d = await showDatePicker(
              context: context,
              initialDate: _date ?? _days.first,
              firstDate: _days.first,
              lastDate: _days.last,
              helpText: 'Preferred date',
            );
            if (d != null) setState(() => _date = d);
          },
        ),
        const SizedBox(height: AppSpace.m),
        Row(
          children: <Widget>[
            for (final PreferredTime t in PreferredTime.values) ...<Widget>[
              if (t != PreferredTime.values.first)
                const SizedBox(width: AppSpace.s),
              Expanded(
                child: _TimeChip(
                  label: t.label,
                  selected: _time == t,
                  onTap: () => setState(() => _time = t),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.m),
        const BookingNotice(
          icon: Icons.info_outline,
          title: 'A preference, not a booked slot',
          message:
              'The academy confirms the actual date and time with you after '
              'it receives your request.',
        ),
        const SizedBox(height: AppSpace.l),
        Center(
          child: Text(
            'No commitment required. Explore at your pace.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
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

/// Figma date field: sand, full date, gold calendar icon; opens a picker
/// limited to the next 14 days.
class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime? date;
  final VoidCallback onTap;

  static const String hint = 'Choose a preferred date';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime? d = date;
    return Semantics(
      button: true,
      label: d == null ? hint : 'Preferred date, ${dayLabel(d)}',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.l,
              vertical: AppSpace.l,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    d == null ? hint : longDayLabel(d),
                    style: text.bodyLarge?.copyWith(
                      color: d == null
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.calendar_month_outlined, color: scheme.secondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
