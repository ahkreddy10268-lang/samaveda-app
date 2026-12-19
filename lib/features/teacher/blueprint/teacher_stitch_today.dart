import 'package:material_ui/material_ui.dart';

import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/data/branch_stitch.dart';
import '../../student/blueprint/bp_kit.dart';
import 'teacher_stitch_students.dart';
import 'tp_shell.dart';

/// Google Stitch teacher batch A on the owner's preview data: Today with
/// classes and the branch/online filter, the mixed-week Calendar, Class
/// Details (in person and online) and Smart Attendance. Real teachers keep
/// the real-records screens; nothing here saves or sends anything.

/// Where a class happens.
enum TpPlace { gachibowli, kondapur, online }

extension TpPlaceLabel on TpPlace {
  String get label => switch (this) {
    TpPlace.gachibowli => 'Gachibowli',
    TpPlace.kondapur => 'Kondapur',
    TpPlace.online => 'Online',
  };

  IconData get icon => this == TpPlace.online
      ? Icons.videocam_outlined
      : Icons.location_on_outlined;
}

/// One sample class.
class TpClass {
  const TpClass({
    required this.day,
    required this.time,
    required this.title,
    required this.place,
    required this.students,
    this.room,
    this.status,
    this.replacement = false,
  });

  /// 0 = Monday … 6 = Sunday of the sample week (9–15 Dec 2026).
  final int day;
  final String time;
  final String title;
  final TpPlace place;
  final List<(String, String)> students;
  final String? room;

  /// Today's status line ("Done · attendance marked", "Next", "Later").
  final String? status;
  final bool replacement;

  bool get online => place == TpPlace.online;
}

const List<(String, String)> _batchA = <(String, String)>[
  ('Riya Sharma (Sample)', '2 h 10 min ✓'),
  ('Arjun K (Sample)', '40 min'),
  ('Meera P (Sample)', 'no practice logged'),
  ('Devika N (Sample)', '1 h 15 min'),
  ('Karthik V (Sample)', '55 min'),
  ('Tanvi S (Sample)', '1 h 30 min'),
];

const List<(String, String)> _onlineBatch = <(String, String)>[
  ('Nithya R (Sample)', 'Dubai · 8:30 AM their time · Joined'),
  ('Kabir M (Sample)', 'Joined'),
  ('Neha S (Sample)', 'Not yet'),
  ('Rohan P (Sample)', 'Joined'),
];

const List<(String, String)> _elementary = <(String, String)>[
  ('Aditi S (Sample)', '50 min'),
  ('Rahul V (Sample)', '30 min'),
  ('Sana M (Sample)', '1 h'),
  ('Vikram T (Sample)', 'no practice logged'),
  ('Ira K (Sample)', '45 min'),
];

/// Today is Tuesday (day 1) in the sample week.
const int tpToday = 1;

const List<TpClass> tpWeek = <TpClass>[
  TpClass(
    day: 0,
    time: '4:30 PM',
    title: 'Violin Foundation A (Sample)',
    place: TpPlace.gachibowli,
    room: 'Room 2',
    students: _batchA,
  ),
  TpClass(
    day: 1,
    time: '10:00 AM',
    title: 'Violin Beginner (Sample)',
    place: TpPlace.online,
    students: _onlineBatch,
    status: 'Done · attendance marked',
  ),
  TpClass(
    day: 1,
    time: '4:30 PM',
    title: 'Violin Foundation A (Sample)',
    place: TpPlace.gachibowli,
    room: 'Room 2',
    students: _batchA,
    status: 'Next',
  ),
  TpClass(
    day: 1,
    time: '6:30 PM',
    title: 'Violin Elementary (Sample)',
    place: TpPlace.kondapur,
    students: _elementary,
    status: 'Later · Leave by 6:00 PM',
  ),
  TpClass(
    day: 2,
    time: '4:30 PM',
    title: 'Violin Foundation A (Sample)',
    place: TpPlace.gachibowli,
    room: 'Room 2',
    students: _batchA,
  ),
  TpClass(
    day: 3,
    time: '10:00 AM',
    title: 'Violin Beginner (Sample)',
    place: TpPlace.online,
    students: _onlineBatch,
  ),
  TpClass(
    day: 5,
    time: '10:00 AM',
    title: 'Violin Foundation A (Sample)',
    place: TpPlace.gachibowli,
    room: 'Room 2',
    students: _batchA,
  ),
  TpClass(
    day: 5,
    time: '11:30 AM',
    title: 'Recital Rehearsal (Sample)',
    place: TpPlace.gachibowli,
    room: 'Hall',
    students: _batchA,
    replacement: true,
  ),
  TpClass(
    day: 6,
    time: '5:00 PM',
    title: 'Violin Elementary (Sample)',
    place: TpPlace.kondapur,
    students: _elementary,
  ),
];

/// The branch/online filter shared by Today and Calendar (null = all).
final ValueNotifier<TpPlace?> tpPlaceFilter = ValueNotifier<TpPlace?>(null);

String? _address(TpPlace p) => BranchStitchContent.all
    .where((BranchStitch b) => b.name == p.label)
    .firstOrNull
    ?.address;

Widget _muted(BuildContext context, String s) => Text(
  s,
  style: SvType.body.copyWith(color: SvColors.of(context).textSecondaryAa),
);

Widget _bold(BuildContext context, String s) => Text(
  s,
  style: SvType.bodyBold.copyWith(color: SvColors.of(context).textPrimary),
);

/// "All branches ▾" / the chosen place; opens the filter sheet.
class TpPlaceButton extends StatelessWidget {
  const TpPlaceButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<TpPlace?>(
    valueListenable: tpPlaceFilter,
    builder: (BuildContext context, TpPlace? p, _) => SvTextAction(
      label: '${p?.label ?? 'All places'} ▾',
      semanticLabel: 'Filter classes by place',
      onPressed: () => showTpPlaceFilter(context),
    ),
  );
}

/// Stitch t-branchfilter: pick which places' classes to show.
Future<void> showTpPlaceFilter(BuildContext context) async {
  final List<TpClass> today = <TpClass>[
    for (final TpClass c in tpWeek)
      if (c.day == tpToday) c,
  ];
  TpPlace? pick = tpPlaceFilter.value;
  final bool? apply = await showBpSheet<bool>(
    context,
    title: 'Show classes from',
    children: (BuildContext sheet) => <Widget>[
      StatefulBuilder(
        builder: (BuildContext ctx, StateSetter set) => Column(
          children: <Widget>[
            for (final TpPlace? p in <TpPlace?>[null, ...TpPlace.values])
              SvNavRow(
                iconData: pick == p
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                title: p == null
                    ? 'All places · ${today.length} classes'
                    : '${p.label} · '
                          '${today.where((TpClass c) => c.place == p).length}',
                subtitle: p == null
                    ? null
                    : p == TpPlace.online
                    ? 'Video'
                    : 'In person',
                onTap: () => set(() => pick = p),
              ),
          ],
        ),
      ),
      const SizedBox(height: SvSpace.s8),
      _muted(
        sheet,
        'You teach at 2 branches and online. Your Calendar uses the same '
        'filter.',
      ),
      const SizedBox(height: SvSpace.s12),
      SvPill(label: 'Apply', onPressed: () => Navigator.of(sheet).pop(true)),
    ],
  );
  if (apply ?? false) tpPlaceFilter.value = pick;
}

// ---------------------------------------------------------------- today

/// Stitch t-todayactive (sample data).
class TeacherTodayStitch extends StatelessWidget {
  const TeacherTodayStitch({super.key});

  @override
  Widget build(BuildContext context) {
    final TeacherScope scope = TeacherScope.of(context);
    final SvColors c = SvColors.of(context);
    return ValueListenableBuilder<TpPlace?>(
      valueListenable: tpPlaceFilter,
      builder: (BuildContext context, TpPlace? place, _) {
        final List<TpClass> today = <TpClass>[
          for (final TpClass k in tpWeek)
            if (k.day == tpToday && (place == null || k.place == place)) k,
        ];
        final TpClass? next = today
            .where((TpClass k) => k.status == 'Next')
            .firstOrNull;
        return BpPage(
          title: 'Pranam, Sample Guru',
          back: false,
          gap: 16,
          children: <Widget>[
            Text(
              'Violin · Gachibowli, Kondapur & Online',
              style: SvType.label.copyWith(color: c.gold700),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: TpPlaceButton(),
            ),
            if (next != null)
              BpCard(
                sand: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Next class',
                      style: SvType.label.copyWith(color: c.gold700),
                    ),
                    _bold(context, '${next.time} – 5:30 PM · ${next.title}'),
                    _muted(
                      context,
                      '${next.place.label} · ${next.room} · '
                      '${next.students.length} students · In person',
                    ),
                    const SizedBox(height: SvSpace.s12),
                    SvPill(
                      label: 'Start Class',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => tpOpen(
                        context,
                        TeacherAttendanceStitch(session: next),
                      ),
                    ),
                    SvTextAction(
                      label: 'Class Details',
                      onPressed: () =>
                          tpOpen(context, TeacherClassDetail(session: next)),
                    ),
                  ],
                ),
              ),
            const SvSectionHeader(title: "Today's classes"),
            if (today.isEmpty)
              _muted(context, 'No classes at ${place?.label} today.'),
            for (final TpClass k in today)
              SvNavRow(
                iconData: k.place.icon,
                title: '${k.time} · ${k.title}',
                subtitle: '${k.place.label} · ${k.status ?? ''}',
                onTap: () => tpOpen(context, TeacherClassDetail(session: k)),
              ),
            const SvSectionHeader(title: 'Needs you'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: SvSpace.s8,
              crossAxisSpacing: SvSpace.s8,
              childAspectRatio: 1.5,
              children: <Widget>[
                _Need('4', 'Practice reviews', () {
                  tpOpen(context, const TeacherPracticeReviewStitch());
                }),
                _Need('1', 'Attendance to mark', () {
                  final TpClass k = tpWeek.firstWhere(
                    (TpClass x) => x.status == 'Next',
                  );
                  tpOpen(context, TeacherAttendanceStitch(session: k));
                }),
                _Need(
                  '2',
                  'Family messages unread',
                  () => scope.selectTab(TeacherShell.families),
                ),
                _Need(
                  '3',
                  'Observations due',
                  () => scope.selectTab(TeacherShell.students),
                ),
              ],
            ),
            BpCard(
              sand: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Academy notice',
                    style: SvType.label.copyWith(color: c.gold700),
                  ),
                  _bold(
                    context,
                    'Annual recital rehearsal moved to Sun 22 Dec (Sample)',
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Need extends StatelessWidget {
  const _Need(this.count, this.label, this.onTap);
  final String count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: '$count $label',
      excludeSemantics: true,
      child: BpCard(
        onTap: onTap,
        padding: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(count, style: SvType.h2.copyWith(color: c.primary)),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: SvType.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- calendar

/// Stitch t-mixedweek (sample data): week grid coloured by place, a
/// selected-class card with directions, and a day list.
class TeacherCalendarStitch extends StatefulWidget {
  const TeacherCalendarStitch({super.key});

  @override
  State<TeacherCalendarStitch> createState() => _TeacherCalendarStitchState();
}

class _TeacherCalendarStitchState extends State<TeacherCalendarStitch> {
  int _view = 0;
  int _day = tpToday;
  TpClass _selected = tpWeek.firstWhere((TpClass c) => c.time == '6:30 PM');

  static const List<String> _days = <String>[
    'Mon 9',
    'Tue 10',
    'Wed 11',
    'Thu 12',
    'Fri 13',
    'Sat 14',
    'Sun 15',
  ];

  Color _tint(SvColors c, TpClass k) => k.replacement
      ? c.gold700
      : switch (k.place) {
          TpPlace.gachibowli => c.primary,
          TpPlace.kondapur => c.successAa,
          TpPlace.online => c.textSecondaryAa,
        };

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ValueListenableBuilder<TpPlace?>(
      valueListenable: tpPlaceFilter,
      builder: (BuildContext context, TpPlace? place, _) {
        final List<TpClass> week = <TpClass>[
          for (final TpClass k in tpWeek)
            if (place == null || k.place == place) k,
        ];
        int count(TpPlace p) =>
            tpWeek.where((TpClass k) => k.place == p).length;
        return BpPage(
          title: 'Calendar & Schedule',
          back: false,
          gap: 16,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  '9 – 15 Dec 2026',
                  style: SvType.bodyBold.copyWith(color: c.textPrimary),
                ),
                const TpPlaceButton(),
              ],
            ),
            SvSegmented(
              options: const <String>['Week', 'Day'],
              selected: _view,
              onChanged: (int i) => setState(() => _view = i),
            ),
            Wrap(
              spacing: SvSpace.s12,
              runSpacing: SvSpace.s4,
              children: <Widget>[
                for (final (String l, Color col) in <(String, Color)>[
                  ('Gachibowli', c.primary),
                  ('Kondapur', c.successAa),
                  ('Online', c.textSecondaryAa),
                  ('Rehearsal', c.gold700),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.circle, size: 10, color: col),
                      const SizedBox(width: SvSpace.s4),
                      Flexible(
                        child: Text(
                          l,
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (_view == 0)
              for (int d = 0; d < 7; d++)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 64,
                      child: Text(
                        _days[d],
                        style: (d == tpToday ? SvType.bodyBold : SvType.body)
                            .copyWith(color: c.textPrimary),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: SvSpace.s8,
                        runSpacing: SvSpace.s8,
                        children: <Widget>[
                          if (!week.any((TpClass k) => k.day == d))
                            Text(
                              '—',
                              style: SvType.body.copyWith(
                                color: c.textSecondaryAa,
                              ),
                            ),
                          for (final TpClass k in week)
                            if (k.day == d)
                              ChoiceChip(
                                label: Text(k.time),
                                selected: identical(k, _selected),
                                avatar: Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: _tint(c, k),
                                ),
                                onSelected: (_) =>
                                    setState(() => _selected = k),
                              ),
                        ],
                      ),
                    ),
                  ],
                )
            else ...<Widget>[
              BpChips(
                labels: _days,
                selected: _day,
                onSelected: (int i) => setState(() => _day = i),
              ),
              if (!week.any((TpClass k) => k.day == _day))
                _muted(context, 'No classes this day.'),
              for (final TpClass k in week)
                if (k.day == _day)
                  SvNavRow(
                    iconData: k.place.icon,
                    title: '${k.time} · ${k.title}',
                    subtitle:
                        '${k.place.label} · ${k.students.length} students'
                        '${k.replacement ? ' · Replacement class' : ''}',
                    onTap: () =>
                        tpOpen(context, TeacherClassDetail(session: k)),
                  ),
            ],
            if (_view == 0)
              BpCard(
                sand: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Selected class',
                      style: SvType.label.copyWith(color: c.gold700),
                    ),
                    _bold(
                      context,
                      '${_days[_selected.day].split(' ').first} '
                      '${_selected.time} · ${_selected.title}',
                    ),
                    _muted(
                      context,
                      '${_selected.place.label} · '
                      '${_selected.students.length} students',
                    ),
                    const SizedBox(height: SvSpace.s8),
                    SvPill(
                      label: 'Class Details',
                      onPressed: () => tpOpen(
                        context,
                        TeacherClassDetail(session: _selected),
                      ),
                    ),
                    if (_address(_selected.place) case final String a)
                      SvTextAction(
                        label: 'Directions',
                        onPressed: () => ExternalLinks.open(
                          context,
                          ExternalLinks.mapsDirections(a),
                          failure: "Couldn't open maps.",
                        ),
                      ),
                  ],
                ),
              ),
            _muted(
              context,
              '${tpWeek.length} classes · ${count(TpPlace.gachibowli)} '
              'Gachibowli · ${count(TpPlace.kondapur)} Kondapur · '
              '${count(TpPlace.online)} Online · 1 replacement class (Sample)',
            ),
          ],
        );
      },
    );
  }
}

// --------------------------------------------------------- class detail

/// Stitch t-classdetail / t-onlineclass (sample data).
class TeacherClassDetail extends StatefulWidget {
  const TeacherClassDetail({super.key, required this.session});
  final TpClass session;

  @override
  State<TeacherClassDetail> createState() => _TeacherClassDetailState();
}

class _TeacherClassDetailState extends State<TeacherClassDetail> {
  final TextEditingController _note = TextEditingController();
  final Set<int> _ready = <int>{};
  bool _done = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TpClass k = widget.session;
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: k.title,
      gap: 16,
      children: <Widget>[
        Text(
          '${k.day == tpToday ? 'Today' : 'This week'} · ${k.time}',
          style: SvType.label.copyWith(color: c.gold700),
        ),
        _muted(
          context,
          k.online
              ? 'Online · 60 min · Video'
              : '${k.place.label} · ${k.room ?? ''} · 60 min · In person '
                    '(Sample)',
        ),
        if (k.online) ...<Widget>[
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _bold(context, 'Meeting link (Sample)'),
                const SizedBox(height: SvSpace.s8),
                const SvPill(
                  label: 'Open Meeting Link',
                  icon: Icons.videocam_outlined,
                  onPressed: null,
                ),
                const SizedBox(height: SvSpace.s4),
                _muted(
                  context,
                  'Opens in your meeting app once the academy sets up class '
                  'links. Students get the same link 15 minutes before class.',
                ),
              ],
            ),
          ),
          const SvSectionHeader(title: 'Before class'),
          for (final (int i, String t) in const <(int, String)>[
            (0, 'Tuning reference shared'),
            (1, 'Camera shows bow arm'),
            (2, 'Quiet room'),
          ])
            CheckboxListTile(
              value: _ready.contains(i),
              title: Text(t),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              onChanged: (bool? v) => setState(
                () => (v ?? false) ? _ready.add(i) : _ready.remove(i),
              ),
            ),
        ] else ...<Widget>[
          Row(
            children: <Widget>[
              const Expanded(child: SvSectionHeader(title: 'Lesson plan')),
              SvTextAction(
                label: 'Edit plan',
                onPressed: () => showSvDialog(
                  context,
                  title: 'Lesson plans',
                  message:
                      'Editing lesson plans opens once the academy publishes '
                      'the syllabus for this batch.',
                  actionLabel: 'OK',
                  cancelLabel: '',
                ),
              ),
            ],
          ),
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _bold(context, 'Lesson 7 · Janta Varisai 3–4 (Sample)'),
                const SizedBox(height: SvSpace.s4),
                for (final String s in const <String>[
                  'Warm-up open strings · 5 min',
                  'Review Sarali Varisai · 10 min',
                  'New: Janta Varisai 3–4 · 30 min',
                  'Practice task for the week · 5 min',
                ])
                  _muted(context, '• $s'),
              ],
            ),
          ),
        ],
        SvSectionHeader(title: 'Students (${k.students.length})'),
        for (final (String name, String meta) in k.students)
          SvNavRow(
            iconData: Icons.person_outline,
            title: name,
            subtitle: k.online ? meta : 'Practice this week · $meta',
            onTap: null,
          ),
        SvPill(
          label: 'Take Attendance',
          onPressed: () => tpOpen(context, TeacherAttendanceStitch(session: k)),
        ),
        SvPill(
          label: 'Give Practice Task',
          style: SvPillStyle.outlined,
          onPressed: () => tpPracticeTask(
            context,
            '${k.title} · ${k.students.length} students',
          ),
        ),
        if (k.online)
          _muted(
            context,
            'Online attendance is marked by you, not automatically.',
          )
        else ...<Widget>[
          const SvSectionHeader(title: 'After class'),
          SvField(
            label: 'Class note for the office (optional)',
            controller: _note,
            maxLines: 3,
          ),
          SvPill(
            label: _done ? 'Marked as done (preview)' : 'Mark class as done',
            style: SvPillStyle.outlined,
            onPressed: _done
                ? null
                : () {
                    SvHaptics.success();
                    setState(() => _done = true);
                    showSvToast(
                      context,
                      'Marked done on this phone only. Nothing was sent to '
                      'the office.',
                    );
                  },
          ),
        ],
      ],
    );
  }
}

/// Give Practice Task (sample): nothing reaches students.
Future<void> tpPracticeTask(BuildContext context, String who) async {
  final TextEditingController task = TextEditingController();
  final bool? ok = await showBpSheet<bool>(
    context,
    title: 'Give Practice Task',
    children: (BuildContext sheet) => <Widget>[
      _muted(sheet, who),
      const SizedBox(height: SvSpace.s12),
      SvField(label: 'Task', controller: task, maxLines: 3),
      const SizedBox(height: SvSpace.s12),
      SvPill(label: 'Assign', onPressed: () => Navigator.of(sheet).pop(true)),
    ],
  );
  task.dispose();
  if ((ok ?? false) && context.mounted) {
    showSvToast(
      context,
      'Added to this preview only. Students are not notified.',
    );
  }
}

// ----------------------------------------------------------- attendance

/// Stitch t-attendance smart attendance (sample data).
class TeacherAttendanceStitch extends StatefulWidget {
  const TeacherAttendanceStitch({super.key, required this.session});
  final TpClass session;

  @override
  State<TeacherAttendanceStitch> createState() =>
      _TeacherAttendanceStitchState();
}

class _TeacherAttendanceStitchState extends State<TeacherAttendanceStitch> {
  static const List<String> _marks = <String>['Present', 'Late', 'Absent'];
  static const List<String> _reasons = <String>[
    'Sick',
    'Travel',
    'No reason given',
  ];

  late final List<int> _mark = <int>[
    for (int i = 0; i < widget.session.students.length; i++)
      widget.session.students[i].$2 == 'no practice logged' ? 2 : 0,
  ];
  final Map<int, int> _reason = <int, int>{};
  bool _notify = true;
  bool _saved = false;

  int _n(int m) => _mark.where((int x) => x == m).length;

  @override
  Widget build(BuildContext context) {
    final TpClass k = widget.session;
    final SvColors c = SvColors.of(context);
    if (_saved) {
      return BpPage(
        title: 'Attendance',
        gap: 16,
        children: <Widget>[
          BpCard(
            sand: true,
            child: Column(
              children: <Widget>[
                Icon(Icons.check_circle_outline, size: 40, color: c.successAa),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Attendance saved · ${_n(0) + _n(1)} of ${_mark.length} '
                  'present',
                  textAlign: TextAlign.center,
                  style: SvType.h3.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Saved on this phone only (preview). Families were not '
                  'messaged.',
                  textAlign: TextAlign.center,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
          SvPill(
            label: 'Back to Class',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Attendance',
      gap: 12,
      children: <Widget>[
        Text(
          '${k.title} · ${k.place.label}',
          style: SvType.label.copyWith(color: c.gold700),
        ),
        _muted(context, 'Tue 10 Dec 2026 · ${k.time} (Sample)'),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              '${_n(0)} present · ${_n(2)} absent · ${_n(1)} late',
              style: SvType.bodyBold.copyWith(color: c.textPrimary),
            ),
            SvTextAction(
              label: 'Mark all present',
              onPressed: () => setState(() {
                _mark.fillRange(0, _mark.length, 0);
                _reason.clear();
              }),
            ),
          ],
        ),
        for (int i = 0; i < k.students.length; i++)
          BpCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _bold(context, k.students[i].$1),
                const SizedBox(height: SvSpace.s8),
                SvSegmented(
                  options: _marks,
                  selected: _mark[i],
                  onChanged: (int m) {
                    SvHaptics.select();
                    setState(() => _mark[i] = m);
                  },
                ),
                if (_mark[i] == 2) ...<Widget>[
                  const SizedBox(height: SvSpace.s8),
                  Wrap(
                    spacing: SvSpace.s8,
                    runSpacing: SvSpace.s4,
                    children: <Widget>[
                      for (int r = 0; r < _reasons.length; r++)
                        ChoiceChip(
                          label: Text(_reasons[r]),
                          selected: _reason[i] == r,
                          onSelected: (_) => setState(() => _reason[i] = r),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        SvToggleRow(
          title: 'Notify families of absences',
          helper: 'Parents of absent students get a message (not in preview)',
          value: _notify,
          onChanged: (bool v) => setState(() => _notify = v),
        ),
        SvPill(
          label: 'Save Attendance',
          onPressed: () {
            SvHaptics.success();
            setState(() => _saved = true);
          },
        ),
      ],
    );
  }
}
