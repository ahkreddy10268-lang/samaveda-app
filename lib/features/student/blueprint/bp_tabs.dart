import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../design_system/components/sv_buttons.dart' show SvPressScale;
import '../../sound/sound_screens.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../../discover/discover_routes.dart';
import '../../family/child_growth.dart';
import '../../family/child_practice.dart';
import '../../family/family_repository.dart';
import '../../identity/presentation/privacy_terms_screen.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_profile.dart';
import 'bp_shell.dart';
import 'practice_store.dart';
import 'student_data.dart';
import '../../events/events_data.dart';
import '../../events/events_screens.dart';
import '../../messages/messages.dart';
import '../../messages/role_messages.dart';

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

  @override
  Widget build(BuildContext context) => BpCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BpIconBox(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Bp.sans(14, weight: Bp.semi)),
              const SizedBox(height: 4),
              Text(body, style: Bp.sans(12, color: Bp.muted)),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  const Icon(LucideIcons.clock, size: 12, color: Bp.goldInk),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(opens, style: Bp.sans(12, color: Bp.goldInk)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _subtitle(String s) => Text(s, style: Bp.sans(14, color: Bp.muted));

/// Figma `Student / Learning` (`12740:1647`).
class LearningTab extends StatelessWidget {
  const LearningTab({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    final (FamilyRepository, String)? real = realStudent(context);
    final MessagesRepository? messages = MessagesScope.of(context);
    return BpPage(
      title: 'Learning',
      back: false,
      gap: 16,
      children: <Widget>[
        _subtitle('Your course, lessons and notes'),
        if (d.enrollment.isEmpty)
          const BpPendingCard(
            icon: LucideIcons.graduationCap,
            title: 'Your course',
            body:
                'Your course, batch and teacher appear here once the academy '
                'links your account to your admission.',
            opens: 'Opens when class records are set up.',
          )
        else
          BpTitledCard(
            title: 'Your course',
            gap: 8,
            children: <Widget>[
              for (final (String, String) e in d.enrollment)
                BpKeyValue(e.$1, e.$2),
              if (d.synthetic)
                Text(
                  'Sample data for design review',
                  style: Bp.sans(12, color: Bp.goldInk),
                ),
            ],
          ),
        if ((real, EventsScope.active) case (
          (_, final String id),
          final EventsRepository ev,
        ))
          BpMenuItem(
            icon: LucideIcons.calendarDays,
            label: 'Events',
            description: 'Recitals and workshops you are invited to',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StudentEvents(studentId: id, repository: ev),
              ),
            ),
          ),
        if (real != null && messages != null)
          BpMenuItem(
            icon: LucideIcons.messageCircleQuestion,
            label: 'Ask your teacher',
            description: 'A question about your lessons or practice',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StudentQuestions(
                  studentId: real.$2,
                  family: real.$1,
                  repository: messages,
                ),
              ),
            ),
          ),
        const BpPendingCard(
          icon: LucideIcons.bookOpen,
          title: 'Lessons and notes',
          body:
              'Lesson notes, practice audio and reference material from '
              'your teacher.',
          opens: 'Opens when the academy publishes lesson content.',
        ),
        const BpSectionTitle('Courses at SaMaVeDa Music Academy'),
        for (final Course c in CourseCatalog.courses)
          BpMenuItem(
            icon: LucideIcons.music,
            label: c.name,
            description: 'About the ${c.name} course',
            onTap: () => DiscoverRoutes.course(context, c),
          ),
        BpMenuItem(
          icon: LucideIcons.users,
          label: 'Our teachers',
          description: 'Who teaches at the academy',
          onTap: () => DiscoverRoutes.faculty(context),
        ),
      ],
    );
  }
}

/// Figma `Student / Musical Growth` (`12740:1780`): six areas, no scores.
class GrowthTab extends StatelessWidget {
  const GrowthTab({super.key});

  static const List<(IconData, String)> areas = <(IconData, String)>[
    (LucideIcons.audioWaveform, 'Shruti'),
    (LucideIcons.clock, 'Laya'),
    (LucideIcons.hand, 'Technique'),
    (LucideIcons.sparkles, 'Expression'),
    (LucideIcons.smile, 'Confidence'),
    (LucideIcons.sprout, 'Overall Growth'),
  ];

  @override
  Widget build(BuildContext context) {
    final (FamilyRepository, String)? real = realStudent(context);
    if (real != null) {
      return BpPage(
        title: 'Musical Growth',
        back: false,
        gap: 12,
        children: <Widget>[
          _subtitle('Six areas your teacher observes'),
          Text(
            'Your teacher writes observations on each area in words. There '
            'are no marks or scores.',
            style: Bp.sans(12, color: Bp.muted),
          ),
          ObservationsOf(
            repository: real.$1,
            studentId: real.$2,
            builder: (List<Observation> o) => GrowthAreas(observations: o),
          ),
        ],
      );
    }
    return _sample(context);
  }

  Widget _sample(BuildContext context) => BpPage(
    title: 'Musical Growth',
    back: false,
    gap: 12,
    children: <Widget>[
      _subtitle('Six areas your teacher observes'),
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('How it works', style: Bp.sans(14, weight: Bp.semi)),
            const SizedBox(height: 4),
            Text(
              'Your teacher’s written observations will appear under each '
              'area. The academy has not set a scale or schedule for them '
              'yet, so nothing here is a mark.',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ),
      ),
      for (final (IconData, String) a in areas)
        BpMenuItem(
          icon: a.$1,
          label: a.$2,
          description: 'No observations yet',
          onTap: () => bpPending(
            context,
            a.$2,
            'No observations yet. Your teacher’s written observations on '
            '${a.$2} will appear here.',
          ),
        ),
    ],
  );
}

/// Figma `Student / Me` (`12741:1542`).
class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentData d = StudentScope.of(context).data;
    return BpPage(
      title: 'Me',
      back: false,
      gap: 8,
      children: <Widget>[
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              const BpIconBox(LucideIcons.shield),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Student', style: Bp.sans(12, color: Bp.muted)),
                    Text(d.name, style: Bp.serif(20)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const BpSectionTitle('Your account'),
        BpMenuItem(
          icon: LucideIcons.user,
          label: 'Personal information',
          description: 'Kept by the academy',
          onTap: () => bpOpen(context, const PersonalInfo()),
        ),
        BpMenuItem(
          icon: LucideIcons.idCard,
          label: 'Membership and fees',
          description: 'Your plan and fee status',
          onTap: () => bpFeesPending(context),
        ),
        BpMenuItem(
          icon: LucideIcons.award,
          label: 'Certificates and achievements',
          description: 'Awarded by the academy',
          onTap: () => openModule(context, BpModule.certificates),
        ),
        BpMenuItem(
          icon: LucideIcons.download,
          label: 'Downloads',
          description: 'Saved for offline use',
          onTap: () => openModule(context, BpModule.downloads),
        ),
        BpMenuItem(
          icon: LucideIcons.settings,
          label: 'Settings',
          description: 'Display, notifications and privacy',
          onTap: () => openModule(context, BpModule.settings),
        ),
        BpMenuItem(
          icon: LucideIcons.circleHelp,
          label: 'Help and support',
          description: 'Questions about classes, fees or the app',
          onTap: () => openModule(context, BpModule.helpFeedback),
        ),
        const SizedBox(height: 8),
        const BpSectionTitle('Privacy'),
        BpMenuItem(
          icon: LucideIcons.shieldCheck,
          label: 'Privacy and terms',
          description: 'How the academy uses your information',
          onTap: () => bpOpen(context, const PrivacyTermsScreen()),
        ),
        const SizedBox(height: 8),
        const BpSectionTitle('Help'),
        BpMenuItem(
          icon: LucideIcons.mapPin,
          label: 'Visit a branch',
          description: 'Find your nearest SaMaVeDa Music Academy branch',
          onTap: () => DiscoverRoutes.branches(context),
        ),
        const SizedBox(height: 8),
        BpMenuItem(
          icon: LucideIcons.logOut,
          label: 'Sign out',
          danger: true,
          onTap: () => bpSignOut(context),
        ),
      ],
    );
  }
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
    return BpPage(
      title: 'Practice',
      back: false,
      gap: 16,
      children: <Widget>[
        _subtitle('Your daily riyaz'),
        // Not a BpCard: its InkWell would merge the timer, button and note
        // into one screen-reader node.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Bp.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Bp.border),
          ),
          child: Column(
            children: <Widget>[
              Text(
                'PRACTICE TIMER',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
              ),
              const SizedBox(height: 8),
              // Screen readers get whole minutes, not a per-second stream.
              Semantics(
                container: true,
                liveRegion: true,
                label: running
                    ? 'Practising, ${e.inMinutes} minutes'
                    : 'Practice timer stopped',
                excludeSemantics: true,
                child: Text(_clockText(e), style: Bp.serif(48)),
              ),
              const SizedBox(height: 12),
              SvPressScale(
                enabled: _loaded && !_busy && !_broken,
                child: BpButton(
                  running ? 'Stop practice' : 'Start practice',
                  icon: running ? LucideIcons.square : LucideIcons.play,
                  busy: _busy,
                  onPressed: !_loaded || _broken
                      ? null
                      : running
                      ? _stop
                      : _start,
                ),
              ),
              const SizedBox(height: 12),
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
                style: Bp.sans(12, color: _broken ? Bp.danger : Bp.muted),
              ),
            ],
          ),
        ),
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
        const BpSectionTitle('Recent sessions'),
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
                    const SizedBox(height: 12),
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
    insetPadding: const EdgeInsets.symmetric(horizontal: 32),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('How long did you practise?', style: Bp.serif(20)),
          const SizedBox(height: 16),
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
          const SizedBox(height: 20),
          BpButton('Save', onPressed: _save),
          const SizedBox(height: 8),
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
