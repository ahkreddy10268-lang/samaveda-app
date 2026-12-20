import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../design_system/design_system.dart';
import '../booking/presentation/widgets/booking_stitch.dart' show BookingNotice;

/// Sums minutes per calendar day (time of day dropped).
Map<DateTime, int> minutesPerDay(Iterable<(DateTime, int)> entries) {
  final Map<DateTime, int> m = <DateTime, int>{};
  for (final (DateTime t, int min) in entries) {
    final DateTime d = DateTime(t.year, t.month, t.day);
    m[d] = (m[d] ?? 0) + min;
  }
  return m;
}

/// Days in a row with practice, ending today, or yesterday when today has
/// none yet (the streak isn't broken until the day is over).
int riyazStreak(Set<DateTime> days, DateTime now) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  DateTime d = days.contains(today)
      ? today
      : today.subtract(const Duration(days: 1));
  int n = 0;
  while (days.contains(d)) {
    n++;
    d = d.subtract(const Duration(days: 1));
  }
  return n;
}

/// Riyaz garden (engagement feature approved 2026-12-19): one plant for each
/// of the last seven days, growing with that day's minutes, and the streak.
/// [celebrateFor] names the learner whose phone shows the one-time 7-day
/// celebration; parents pass null and only see the streak.
class RiyazGarden extends StatefulWidget {
  const RiyazGarden({
    super.key,
    required this.minutesByDay,
    required this.now,
    this.celebrateFor,
    this.who = 'You',
  });

  /// Minutes per calendar day (time of day ignored).
  final Map<DateTime, int> minutesByDay;
  final DateTime now;
  final String? celebrateFor;

  /// "You" for the learner, the child's first name for a parent.
  final String who;

  @override
  State<RiyazGarden> createState() => _RiyazGardenState();
}

class _RiyazGardenState extends State<RiyazGarden> {
  bool _celebrate = false;

  static const List<String> _letters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  Set<DateTime> get _days => <DateTime>{
    for (final MapEntry<DateTime, int> e in widget.minutesByDay.entries)
      if (e.value > 0) DateTime(e.key.year, e.key.month, e.key.day),
  };

  int get _streak => riyazStreak(_days, widget.now);

  @override
  void initState() {
    super.initState();
    _maybeCelebrate();
  }

  /// Once per streak: the key holds the day the 7-day streak began.
  Future<void> _maybeCelebrate() async {
    final String? who = widget.celebrateFor;
    final int s = _streak;
    if (who == null || s < 7) return;
    final DateTime t = DateTime(
      widget.now.year,
      widget.now.month,
      widget.now.day,
    );
    final DateTime end = _days.contains(t)
        ? t
        : t.subtract(const Duration(days: 1));
    final DateTime start = end.subtract(Duration(days: s - 1));
    final String key =
        'engagement.streak7.$who.${start.year}-${start.month}-${start.day}';
    final SharedPreferences p = await SharedPreferences.getInstance();
    if (p.getBool(key) ?? false) return;
    await p.setBool(key, true);
    SvHaptics.success();
    if (mounted) setState(() => _celebrate = true);
  }

  int _minutes(DateTime d) {
    int m = 0;
    widget.minutesByDay.forEach((DateTime k, int v) {
      if (k.year == d.year && k.month == d.month && k.day == d.day) m += v;
    });
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final DateTime today = DateTime(
      widget.now.year,
      widget.now.month,
      widget.now.day,
    );
    final List<DateTime> week = <DateTime>[
      for (int i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final int s = _streak;
    return SvBlushCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Riyaz Garden', style: SvType.label.copyWith(color: c.gold700)),
          const SizedBox(height: SvSpace.s4),
          Text(
            s == 0
                ? (widget.who == 'You'
                      ? 'Practise today to plant your first seed.'
                      : 'No practice streak right now.')
                : '${widget.who == 'You' ? 'Your' : '${widget.who}’s'} '
                      'streak: $s ${s == 1 ? 'day' : 'days'}',
            style: SvType.h3.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s12),
          Semantics(
            label:
                'Last 7 days: ${week.map((DateTime d) => '${_minutes(d)} min').join(', ')}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DateTime d in week)
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _Plant(minutes: _minutes(d)),
                        const SizedBox(height: SvSpace.s4),
                        Text(
                          _letters[d.weekday - 1],
                          style: SvType.caption.copyWith(
                            color: d == today ? c.gold700 : c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(
            'A seed for a day off, a sprout under 15 minutes, a bud under '
            '30, a flower for 30 minutes or more.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          if (_celebrate) ...<Widget>[
            const SizedBox(height: SvSpace.s12),
            const BookingNotice(
              icon: Icons.celebration_outlined,
              title: 'Seven days of riyaz!',
              message:
                  'A full week in a row. Your garden is in bloom. Keep the '
                  'habit going.',
            ),
          ],
        ],
      ),
    );
  }
}

class _Plant extends StatelessWidget {
  const _Plant({required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final (IconData icon, double size, Color colour) = minutes <= 0
        ? (Icons.circle_outlined, SvSpace.s12, c.divider)
        : minutes < 15
        ? (Icons.spa_outlined, SvSpace.s20, c.successAa)
        : minutes < 30
        ? (Icons.local_florist_outlined, SvSpace.s24, c.successAa)
        : (Icons.local_florist, SvSpace.s32, c.primary);
    return SizedBox(
      height: SvSpace.s32,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Icon(icon, size: size, color: colour),
      ),
    );
  }
}
