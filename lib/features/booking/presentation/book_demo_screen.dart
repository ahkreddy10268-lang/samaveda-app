import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../branches/data/branch_stitch.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/demo_request_repository.dart';
import '../domain/demo_request.dart';
import 'booking_details_screen.dart';
import 'widgets/booking_stitch.dart';

/// Step 1 — Your Learning Preferences (Google Stitch G35, and G35b for
/// online learners): the offering, who it is for, in person or online,
/// then a branch timing or the days and part of the day the learner is
/// free. Every choice is a preference; the academy confirms.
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

  static const String title = 'Request a Free Demo';
  static const String continueLabel = 'Continue to Your Details';

  /// Stitch G35 offering lines.
  static const Map<String, String> offeringLines = <String, String>{
    'vocal': 'Explore voice, melody and musical expression.',
    'violin': 'Discover the violin through musical practice.',
    'keyboard': 'Explore keyboard playing and musical foundations.',
  };

  @override
  State<DemoRequestScreen> createState() => _DemoRequestScreenState();
}

/// One weekly timing at a branch: day code, day name, time, courses.
typedef _Slot = ({String day, String dayName, String time, String detail});

class _DemoRequestScreenState extends State<DemoRequestScreen> {
  late Course? _course = widget.courseId == null
      ? null
      : CourseCatalog.byId(widget.courseId!);
  BookingFor? _for;
  LearningMode _mode = LearningMode.inPerson;
  late String? _branch = BranchStitchContent.of(widget.branchId ?? '')?.id;
  _Slot? _slot;
  bool _india = true;
  String? _country;
  String? _zone;
  final Set<String> _days = <String>{};
  PreferredTime? _time;

  /// Details typed in step 2, restored when the guest comes back here.
  DemoRequest? _draft;

  bool get _online => _mode == LearningMode.online;

  /// The branch's weekly timings for the chosen offering.
  List<_Slot> get _slots {
    final BranchStitch? b = BranchStitchContent.of(_branch ?? '');
    if (b == null) return const <_Slot>[];
    final String? name = _course?.name;
    const List<String> all = <String>['Vocal', 'Violin', 'Keyboard'];
    return <_Slot>[
      for (final (String day, List<(String, String)> times) in b.schedule)
        for (final (String time, String detail) in times)
          if (name == null ||
              detail.contains(name) ||
              !all.any(detail.contains))
            (
              day: day.substring(0, 3).toLowerCase(),
              dayName: '${day[0]}${day.substring(1).toLowerCase()}',
              time: time,
              detail: detail,
            ),
    ];
  }

  String? get _missing {
    if (_course == null) return 'Choose what you would like to learn.';
    if (_for == null) return 'Choose who the demo is for.';
    if (!_online) {
      if (_branch == null) return 'Choose a preferred branch.';
      if (_slot == null) return 'Choose a preferred class timing.';
      return null;
    }
    if (!_india && (_country == null || _zone == null)) {
      return 'Choose your country and time zone.';
    }
    if (_days.isEmpty) return 'Choose the days you are usually free.';
    if (_time == null) return 'Choose a part of the day.';
    return null;
  }

  DemoRequest get _choices {
    final _Slot? slot = _slot;
    return DemoRequest(
      courseId: _course!.id,
      mode: _mode,
      bookingFor: _for!,
      contactName: '',
      mobile: '',
      branchId: _online ? null : _branch,
      country: _online ? (_india ? 'IN' : _country) : null,
      timeZone: _online ? (_india ? 'IST' : _zone) : null,
      preferredDays: _online
          ? <String>[
              for (final (String code, _) in weekdays)
                if (_days.contains(code)) code,
            ]
          : <String>[?slot?.day],
      preferredSlot: _online ? null : slot?.time,
      preferredTime: _online ? _time : null,
    );
  }

  void _continue() {
    SvHaptics.light();
    unawaited(Sound.cue(SoundCue.step1));
    Navigator.of(context).push(
      guestRoute<void>(
        builder: (_) => BookingDetailsScreen(
          choices: _choices,
          repository: widget.repository,
          draft: _draft,
          onDraft: (DemoRequest d) => _draft = d,
        ),
      ),
    );
  }

  void _set(VoidCallback change) {
    SvHaptics.select();
    setState(change);
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final String? missing = _missing;
    final List<(String, String)> summary = <(String, String)>[
      ('Learning offering', _course?.name ?? 'Not selected'),
      ('Who is learning', _for?.label ?? 'Not selected'),
      if (_online) ...<(String, String)>[
        ('Mode', 'Online'),
        (
          'Joining from',
          _india
              ? 'India (IST)'
              : <String>[
                      for (final (String code, String name) in bookingCountries)
                        if (code == _country) name,
                    ].firstOrNull ??
                    'Not selected',
        ),
        (
          'Preferred days',
          _days.isEmpty
              ? 'Not selected'
              : <String>[
                  for (final (String code, String label) in weekdays)
                    if (_days.contains(code)) label,
                ].join(', '),
        ),
        ('Preferred time', _time?.label ?? 'Not selected'),
      ] else ...<(String, String)>[
        (
          'Preferred branch',
          BranchStitchContent.of(_branch ?? '')?.name ?? 'Not selected',
        ),
        ('Selected day', _slot?.dayName ?? 'Not selected'),
        ('Selected time', _slot?.time ?? 'Not selected'),
      ],
    ];
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      step: 1,
      stepLabel: 'Your Learning Preferences',
      title: DemoRequestScreen.title,
      subtitle: _online
          ? "Choose what you'd like to explore and when you're free to join "
                'online.'
          : "Choose what you'd like to explore and where you'd prefer to "
                'begin.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (missing != null)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: Text(
                missing,
                textAlign: TextAlign.center,
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ),
          SvPill(
            label: DemoRequestScreen.continueLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: missing == null ? _continue : null,
          ),
          SvTextAction(
            label: 'Call the Academy (${AcademyChannels.phone})',
            onPressed: () => callAcademy(context),
          ),
        ],
      ),
      children: <Widget>[
        const BookingHeading('What Would You Like to Learn?'),
        for (final Course course in CourseCatalog.courses)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s8),
            child: BookingOptionCard(
              title: course.name,
              body: DemoRequestScreen.offeringLines[course.id] ?? '',
              selected: _course?.id == course.id,
              onTap: () => _set(() {
                _course = course;
                // A timing for another offering may no longer apply.
                if (!_slots.contains(_slot)) _slot = null;
              }),
            ),
          ),
        const BookingHeading('Who Is the Demo For?'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final BookingFor f in BookingFor.values)
              SvChoice(
                label: f.label,
                selected: _for == f,
                onTap: () => _set(() => _for = f),
              ),
          ],
        ),
        const BookingHeading('How Would You Like to Learn?'),
        for (final LearningMode mode in LearningMode.values)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s8),
            child: BookingOptionCard(
              title: mode.label,
              icon: mode == LearningMode.online
                  ? Icons.videocam_outlined
                  : Icons.location_on_outlined,
              selected: _mode == mode,
              onTap: () => _set(() => _mode = mode),
            ),
          ),
        AnimatedSize(
          duration: m.medium,
          curve: SvMotion.emphasized,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: m.normal,
            child: _online
                ? _OnlineSection(
                    key: const ValueKey<String>('online'),
                    india: _india,
                    country: _country,
                    zone: _zone,
                    days: _days,
                    time: _time,
                    onIndia: (bool v) => _set(() => _india = v),
                    onCountry: (String v) => _set(() => _country = v),
                    onZone: (String v) => _set(() => _zone = v),
                    onDay: (String d) => _set(
                      () => _days.contains(d) ? _days.remove(d) : _days.add(d),
                    ),
                    onTime: (PreferredTime t) => _set(() => _time = t),
                  )
                : _BranchSection(
                    key: const ValueKey<String>('branch'),
                    branch: _branch,
                    slots: _slots,
                    slot: _slot,
                    onBranch: (String id) => _set(() {
                      _branch = id;
                      _slot = null;
                    }),
                    onSlot: (_Slot s) => _set(() => _slot = s),
                  ),
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        BookingCard(
          title: 'Your Selection Summary',
          child: BookingRows(summary),
        ),
        const SizedBox(height: SvSpace.s16),
        BookingNotice(
          message: _online
              ? 'Online demos are held on a video call. The academy will '
                    'confirm a time that works in both time zones.'
              : 'Your selected timing is a preference for the demo request. '
                    'The academy will review your request and contact you. '
                    'Your visit is not confirmed until the academy responds.',
          icon: _online ? Icons.videocam_outlined : Icons.info_outline_rounded,
        ),
      ],
    );
  }
}

class _BranchSection extends StatelessWidget {
  const _BranchSection({
    super.key,
    required this.branch,
    required this.slots,
    required this.slot,
    required this.onBranch,
    required this.onSlot,
  });

  final String? branch;
  final List<_Slot> slots;
  final _Slot? slot;
  final ValueChanged<String> onBranch;
  final ValueChanged<_Slot> onSlot;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const BookingHeading(
          'Choose Your Preferred Branch',
          subtitle:
              'Select a location to see its supplied weekly class '
              'timings.',
        ),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final BranchStitch b in BranchStitchContent.all)
              SvChoice(
                label: b.name,
                icon: Icons.location_on_outlined,
                selected: branch == b.id,
                onTap: () => onBranch(b.id),
              ),
          ],
        ),
        const BookingHeading(
          'Choose a Preferred Class Timing',
          subtitle:
              'Select from the weekly timings supplied for your chosen '
              'branch.',
        ),
        if (branch == null)
          Text(
            'Select a preferred branch above to view its supplied weekly '
            'timings.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          )
        else
          for (final _Slot s in slots)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: SvSlotOption(
                time: '${s.dayName} · ${s.time}',
                meta: s.detail,
                selected: slot == s,
                onTap: () => onSlot(s),
              ),
            ),
      ],
    );
  }
}

class _OnlineSection extends StatelessWidget {
  const _OnlineSection({
    super.key,
    required this.india,
    required this.country,
    required this.zone,
    required this.days,
    required this.time,
    required this.onIndia,
    required this.onCountry,
    required this.onZone,
    required this.onDay,
    required this.onTime,
  });

  final bool india;
  final String? country;
  final String? zone;
  final Set<String> days;
  final PreferredTime? time;
  final ValueChanged<bool> onIndia;
  final ValueChanged<String> onCountry;
  final ValueChanged<String> onZone;
  final ValueChanged<String> onDay;
  final ValueChanged<PreferredTime> onTime;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? z = zone;
    final PreferredTime? t = time;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Online learning is available for India and international '
          'learners. You do not select a physical branch — the academy will '
          'confirm the arrangement and share the class invitation link.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        const BookingHeading(
          'Where Are You Joining From?',
          subtitle:
              'Helps the academy coordinate a suitable online session '
              'time.',
        ),
        SvSegmented(
          options: const <String>['India (IST)', 'International'],
          selected: india ? 0 : 1,
          onChanged: (int i) => onIndia(i == 0),
        ),
        if (!india) ...<Widget>[
          const BookingHeading('Your Country & Time Zone'),
          SvSelectField<String>(
            label: 'Country',
            hint: 'Choose your country',
            options: bookingCountries,
            value: country,
            onChanged: onCountry,
          ),
          const SizedBox(height: SvSpace.s12),
          SvSelectField<String>(
            label: 'Time Zone',
            hint: 'Choose your time zone',
            options: <(String, String)>[
              for (final (String code, String label, _) in bookingTimeZones)
                (code, label),
            ],
            value: zone,
            onChanged: onZone,
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Class times below are shown in your time zone. The academy '
            'teaches from India (IST).',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
        const BookingHeading('When Are You Usually Free?'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final (String code, String label) in weekdays)
              SvChoice(
                label: label,
                selected: days.contains(code),
                onTap: () => onDay(code),
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s12),
        for (final PreferredTime p in PreferredTime.values)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s8),
            child: SvSlotOption(
              time: p.label,
              meta: p.hours,
              selected: time == p,
              onTap: () => onTime(p),
            ),
          ),
        if (!india && z != null && t != null)
          Text(istHint(t, z), style: SvType.caption.copyWith(color: c.gold700)),
      ],
    );
  }
}

/// A selectable card: title, optional line and icon, a check when chosen.
/// Squishes on press; the check pops in.
class BookingOptionCard extends StatelessWidget {
  const BookingOptionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.body,
    this.icon,
  });

  final String title;
  final String? body;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final IconData? i = icon;
    final String? b = body;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: b == null ? title : '$title. $b',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: selected ? c.iconTile : c.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.xl),
            side: BorderSide(
              color: selected ? c.accent : c.divider,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SvTarget.min),
              child: Padding(
                padding: const EdgeInsets.all(SvSpace.s16),
                child: Row(
                  children: <Widget>[
                    if (i != null) ...<Widget>[
                      Icon(i, size: 20, color: c.primary),
                      const SizedBox(width: SvSpace.s12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: SvType.title.copyWith(color: c.textPrimary),
                          ),
                          if (b != null && b.isNotEmpty) ...<Widget>[
                            const SizedBox(height: SvSpace.s4),
                            Text(
                              b,
                              style: SvType.caption.copyWith(
                                color: c.textSecondaryAa,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: SvSpace.s8),
                    AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: m.normal,
                      curve: Curves.easeOutBack,
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 22,
                        color: c.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
