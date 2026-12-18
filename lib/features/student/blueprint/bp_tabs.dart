import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/sound/sound_port.dart';
import '../../sound/sound_screens.dart';
import '../../family/child_practice.dart';
import '../../family/family_repository.dart';
import 'bp_kit.dart';
import 'bp_shell.dart';
import 'practice_store.dart';

/// A feature that needs academy records the app does not have yet: an
/// honest notice, never a dead tap or a fake screen.
Future<void> bpPending(BuildContext context, String title, String message) =>
    showBpDialog(
      context,
      icon: LucideIcons.clock,
      title: title,
      message: message,
      confirm: 'OK',
      cancel: '',
    );

/// Membership and fees stay closed to students until fees are set up; the
/// archived payment screens are never reachable (D87).
Future<void> bpFeesPending(BuildContext context) => bpPending(
  context,
  'Membership and fees',
  'Your plan and fee status appear here once the academy sets up fees.',
);

/// Figma pending card: icon, title, body and "◷ Opens when …".
class BpPendingCard extends StatelessWidget {
  const BpPendingCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.opens,
  });

  final IconData icon;
  final String title;
  final String body;
  final String opens;

  // bp/PendingCard (Phase 1 batch 3). Figma draws its own info glyph, so
  // [icon] is not shown.
  @override
  Widget build(BuildContext context) =>
      SvPendingCard(feature: title, purpose: body, opensWhen: opens);
}

/// The academy's records for a real student, or null in preview builds and
/// without a backend.
(FamilyRepository, String)? realStudent(BuildContext context) {
  final StudentScope s = StudentScope.of(context);
  final FamilyRepository? f = FamilyScope.of(context);
  final String? id = s.studentId;
  if (f == null || id == null || s.data.synthetic) return null;
  return (f, id);
}

/// Figma `Student / Practice` (`12740:1721`): a timer kept on this phone.
class PracticeTab extends StatefulWidget {
  const PracticeTab({super.key});

  /// The wall clock; tests freeze or move it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  @override
  State<PracticeTab> createState() => _PracticeTabState();
}

class _PracticeTabState extends State<PracticeTab> with WidgetsBindingObserver {
  late final PracticeStore _store = PracticeStore(
    StudentScope.of(context).accountId,
  );
  DateTime? _since;
  List<PracticeSession> _sessions = <PracticeSession>[];
  bool _loaded = false;
  bool _broken = false;
  bool _busy = false;
  Timer? _tick;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    Sound.stopDrone(); // leaving Practice (tab change, sign-out)
    super.dispose();
  }

  // Elapsed comes from the stored start, so just repaint on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && mounted) setState(() {});
    // Locked or another app opened: the drone stops.
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      Sound.stopDrone();
    }
  }

  Future<void> _load() async {
    try {
      final DateTime? since = await _store.runningSince();
      final List<PracticeSession> all = await _store.sessions();
      if (!mounted) return;
      setState(() {
        _since = since;
        _sessions = all;
        _loaded = true;
      });
      _syncTick();
    } catch (_) {
      if (mounted) setState(() => _broken = true);
    }
    await _send();
  }

  /// Sessions waiting to reach the academy (real accounts only).
  int _waiting = 0;

  /// Sends finished sessions the academy hasn't received; stops at the first
  /// failure (usually offline) and tries again on the next open or save.
  Future<void> _send() async {
    final (FamilyRepository, String)? real = mounted
        ? realStudent(context)
        : null;
    if (real == null) return;
    try {
      final List<PracticeSession> todo = await _store.unsynced(
        PracticeTab.clock(),
      );
      int left = todo.length;
      for (final PracticeSession s in todo) {
        await real.$1.logPractice(
          start: s.start,
          minutes: PracticeStore.minutesToSend(s.length),
        );
        await _store.markSynced(s.start);
        left--;
      }
      if (mounted) setState(() => _waiting = left);
    } catch (_) {
      final int left =
          (await _store
                  .unsynced(PracticeTab.clock())
                  .catchError((Object _) => <PracticeSession>[]))
              .length;
      if (mounted) setState(() => _waiting = left);
    }
  }

  void _syncTick() {
    _tick?.cancel();
    _tick = _since == null
        ? null
        : Timer.periodic(const Duration(seconds: 1), (_) {
            // Repaint only when the shown second changes.
            if (mounted && _elapsed.inSeconds != _shown) setState(() {});
          });
  }

  Duration get _elapsed {
    final DateTime? s = _since;
    if (s == null) return Duration.zero;
    final Duration d = PracticeTab.clock().difference(s);
    return d.isNegative ? Duration.zero : d; // the phone clock moved back
  }

  void _announce(String message) {
    final TextDirection dir = Directionality.of(context);
    SemanticsService.sendAnnouncement(View.of(context), message, dir);
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final DateTime now = PracticeTab.clock();
      await _store.start(now);
      _since = now;
      _syncTick();
      if (mounted) _announce('Practice started');
    } catch (_) {
      _broken = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _stop() async {
    final DateTime start = _since!;
    Duration length = _elapsed;
    if (length > PracticeStore.maxSession) {
      final String ran = _hm(length);
      final bool all = await showBpDialog(
        context,
        icon: LucideIcons.timer,
        title: 'Long practice session',
        message: 'The timer ran for $ran. Did you practise that long?',
        confirm: 'Save $ran',
        cancel: 'No',
      );
      if (!all) {
        if (!mounted) return;
        final int? minutes = await _askMinutes(context);
        if (minutes == null) return _discard();
        length = Duration(minutes: minutes);
      }
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await _store.finish(start, length);
      _sessions = await _store.sessions();
      _since = null;
      _syncTick();
      unawaited(Sound.stopDrone());
      unawaited(Sound.cue(SoundCue.celebrate));
      unawaited(_send());
      if (mounted) {
        _announce(
          'Practice saved. ${length.inMinutes} minutes. Today: '
          '${PracticeStore.todayMinutes(_sessions, PracticeTab.clock())} minutes.',
        );
      }
    } catch (_) {
      _broken = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _discard() async {
    setState(() => _busy = true);
    try {
      await _store.discard();
      _since = null;
      _syncTick();
      unawaited(Sound.stopDrone());
      if (mounted) _announce('Practice session discarded');
    } catch (_) {
      _broken = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _clockText(Duration d) {
    final String ms = '${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';
    return d.inHours > 0 ? '${d.inHours}:$ms' : ms;
  }

  static String _hm(Duration d) => d.inHours > 0
      ? '${d.inHours} h ${d.inMinutes % 60} min'
      : '${d.inMinutes} min';

  static const List<String> _days = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _day(DateTime t) {
    final DateTime now = PracticeTab.clock();
    final int ago = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(t.year, t.month, t.day)).inDays;
    if (ago == 0) return 'Today';
    if (ago == 1) return 'Yesterday';
    return '${_days[t.weekday - 1]} ${t.day} ${_months[t.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final bool running = _since != null;
    final Duration e = _elapsed;
    _shown = e.inSeconds;
    final DateTime now = PracticeTab.clock();
    final SvColors sv = SvColors.of(context);
    return BpPage(
      title: 'Practice',
      back: false,
      gap: 16,
      children: <Widget>[
        Text(
          StudentScope.of(context).data.enrollment.isEmpty
              ? 'Student Portal · Riyaaz'
              : StudentScope.of(context).data.enrollment.first.$2,
          style: SvType.label.copyWith(color: sv.gold700),
        ),
        // Not a BpCard: its InkWell would merge the timer, button and note
        // into one screen-reader node.
        // Figma 12740:1721: the brand-fill hero with a gold action.
        Container(
          padding: const EdgeInsets.all(SvSpace.s20),
          decoration: BoxDecoration(
            color: sv.brandFill,
            borderRadius: BorderRadius.circular(SvRadius.x2l),
          ),
          child: Column(
            children: <Widget>[
              Text(
                'RIYAAZ SESSION TIMER',
                style: SvType.label.copyWith(color: sv.accentOnBrand),
              ),
              const SizedBox(height: SvSpace.s8),
              // Screen readers get whole minutes, not a per-second stream.
              Semantics(
                container: true,
                liveRegion: true,
                label: running
                    ? 'Practising, ${e.inMinutes} minutes'
                    : 'Practice timer stopped',
                excludeSemantics: true,
                child: Text(
                  _clockText(e),
                  style: Bp.serif(48, color: sv.onBrand),
                ),
              ),
              const SizedBox(height: SvSpace.s12),
              SvPressScale(
                enabled: _loaded && !_busy && !_broken,
                child: SvPill(
                  label: running ? 'Stop Practice' : 'Start Practice',
                  icon: running ? LucideIcons.square : LucideIcons.play,
                  style: SvPillStyle.gold,
                  expand: true,
                  busy: _busy,
                  onPressed: !_loaded || _broken
                      ? null
                      : running
                      ? _stop
                      : _start,
                ),
              ),
              const SizedBox(height: SvSpace.s12),
              Text(
                _broken
                    ? 'Practice can’t be saved on this phone right now.'
                    : realStudent(context) == null
                    ? 'Saved on this phone only. Your teacher doesn’t see it '
                          'yet.'
                    : _waiting > 0
                    ? '$_waiting ${_waiting == 1 ? 'session is' : 'sessions are'} '
                          'waiting to send. They send when you’re online.'
                    : 'Your teacher and parent see your practice minutes.',
                textAlign: TextAlign.center,
                style: SvType.support.copyWith(color: sv.onBrand),
              ),
            ],
          ),
        ),
        if (_sessions.isNotEmpty) _WeekCard(sessions: _sessions, now: now),
        // Wraps at large text sizes instead of overflowing.
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: <Widget>[
            Text(
              'Today: ${PracticeStore.todayMinutes(_sessions, now)} min',
              style: Bp.sans(14, weight: Bp.semi),
            ),
            Text(
              'Last 7 days: ${PracticeStore.lastSevenDays(_sessions, now)} '
              'sessions',
              style: Bp.sans(14, weight: Bp.semi),
            ),
          ],
        ),
        DroneCard(
          onKeyboard: () => bpOpen(context, const SwaraKeyboardScreen()),
        ),
        const BpSectionTitle('Recent Sessions'),
        if (_sessions.isEmpty)
          Text(
            'No sessions yet. Start the timer when you sit down to practise.',
            style: Bp.sans(12, color: Bp.muted),
          )
        else
          for (final PracticeSession s in _sessions.take(5))
            BpKeyValue(_day(s.start), _hm(s.length)),
        const BpSectionTitle('From your teacher'),
        if (realStudent(context) case (
          final FamilyRepository f,
          final String id,
        ))
          StreamBuilder<List<PracticeTask>>(
            stream: f.practice(id),
            builder: (BuildContext context, AsyncSnapshot<List<PracticeTask>> s) {
              final List<PracticeTask> tasks = s.data ?? const <PracticeTask>[];
              if (tasks.isEmpty) {
                return Text(
                  s.hasError
                      ? 'Practice from your teacher couldn’t be loaded.'
                      : 'Nothing set yet. When your teacher sets practice, it '
                            'appears here.',
                  style: Bp.sans(12, color: Bp.muted),
                );
              }
              return Column(
                children: <Widget>[
                  for (final PracticeTask t in tasks) ...<Widget>[
                    PracticeTaskCard(task: t),
                    const SizedBox(height: SvSpace.s12),
                  ],
                ],
              );
            },
          )
        else
          const BpPendingCard(
            icon: LucideIcons.music,
            title: 'Practice from your teacher',
            body:
                'What to practise before your next class, with your teacher’s '
                'notes on it.',
            opens: 'Opens when teachers are assigned to classes.',
          ),
        const BpPendingCard(
          icon: LucideIcons.mic,
          title: 'Send your practice',
          body: 'Share a recording or a note so your teacher can review it.',
          opens: 'Opens when the academy sets up file storage.',
        ),
      ],
    );
  }
}

/// Stitch st-practicelog: this week's minutes by day and the streak.
class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.sessions, required this.now});
  final List<PracticeSession> sessions;
  final DateTime now;

  static const List<String> _letters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime monday = today.subtract(Duration(days: today.weekday - 1));
    final List<int> minutes = List<int>.filled(7, 0);
    final Set<DateTime> days = <DateTime>{};
    for (final PracticeSession p in sessions) {
      final DateTime d = DateTime(p.start.year, p.start.month, p.start.day);
      days.add(d);
      final int i = d.difference(monday).inDays;
      if (i >= 0 && i < 7) minutes[i] += p.length.inMinutes;
    }
    int streak = 0;
    DateTime cursor = days.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    final int total = minutes.fold(0, (int a, int b) => a + b);
    final int peak = minutes.fold(1, (int a, int b) => b > a ? b : a);
    return BpCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'This week',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          Text(
            total >= 60 ? '${total ~/ 60} h ${total % 60} min' : '$total min',
            style: SvType.h2.copyWith(color: c.primary),
          ),
          const SizedBox(height: SvSpace.s12),
          Semantics(
            label: 'Minutes by day: ${minutes.join(', ')}',
            excludeSemantics: true,
            child: SizedBox(
              height: 72,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Container(
                            width: 14,
                            height: 4 + 44 * minutes[i] / peak,
                            decoration: BoxDecoration(
                              color: minutes[i] > 0 ? c.primary : c.divider,
                              borderRadius: BorderRadius.circular(
                                SvRadius.full,
                              ),
                            ),
                          ),
                          const SizedBox(height: SvSpace.s4),
                          Text(
                            _letters[i],
                            style: SvType.caption.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          SvInfoRow(
            label: 'Current streak',
            value: '$streak ${streak == 1 ? 'day' : 'days'}',
          ),
        ],
      ),
    );
  }
}

/// "How long did you practise?": whole minutes, 1 to 180. Null discards.
Future<int?> _askMinutes(BuildContext context) => showDialog<int>(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext ctx) => const _MinutesDialog(),
);

class _MinutesDialog extends StatefulWidget {
  const _MinutesDialog();

  @override
  State<_MinutesDialog> createState() => _MinutesDialogState();
}

class _MinutesDialogState extends State<_MinutesDialog> {
  final TextEditingController _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final int? m = int.tryParse(_text.text.trim());
    if (m == null || m < 1 || m > 180) {
      setState(() => _error = 'Enter a number of minutes from 1 to 180.');
      return;
    }
    Navigator.pop(context, m);
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Bp.white,
    insetPadding: const EdgeInsets.symmetric(horizontal: SvSpace.s32),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SvRadius.xl),
    ),
    child: Padding(
      padding: const EdgeInsets.all(SvSpace.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('How long did you practise?', style: Bp.serif(20)),
          const SizedBox(height: SvSpace.s16),
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Minutes (1 to 180)',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: SvSpace.s20),
          BpButton('Save', onPressed: _save),
          const SizedBox(height: SvSpace.s8),
          BpButton(
            'Discard session',
            outlined: true,
            color: Bp.danger,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
