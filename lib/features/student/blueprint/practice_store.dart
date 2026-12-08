import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One finished practice session.
class PracticeSession {
  const PracticeSession(this.start, this.length);

  final DateTime start;
  final Duration length;
}

/// The student's practice timer, kept on this phone only (D87). The running
/// session is stored as its start time, so backgrounding or killing the app
/// neither loses nor inflates time: elapsed is always `now - start`.
// ponytail: phone-only until the practice data model (item 5) is approved.
class PracticeStore {
  PracticeStore(String account)
    : _startKey = 'student.practice.$account.start',
      _logKey = 'student.practice.$account.sessions';

  final String _startKey;
  final String _logKey;

  /// Longer sessions are saved as timed only if the student confirms them;
  /// otherwise the student enters the minutes or discards the session.
  static const Duration maxSession = Duration(hours: 3);
  static const int _keep = 100;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<DateTime?> runningSince() async {
    final int? ms = (await _prefs).getInt(_startKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> start(DateTime now) async =>
      (await _prefs).setInt(_startKey, now.millisecondsSinceEpoch);

  /// Saves the running session as [length] and clears the timer.
  Future<void> finish(DateTime start, Duration length) async {
    final SharedPreferences p = await _prefs;
    final List<PracticeSession> all = await sessions()
      ..insert(0, PracticeSession(start, length));
    await p.setString(
      _logKey,
      jsonEncode(<List<int>>[
        for (final PracticeSession s in all.take(_keep))
          <int>[s.start.millisecondsSinceEpoch, s.length.inSeconds],
      ]),
    );
    await p.remove(_startKey);
  }

  /// Drops the running session without saving it.
  Future<void> discard() async => (await _prefs).remove(_startKey);

  /// Newest first.
  Future<List<PracticeSession>> sessions() async {
    final String? raw = (await _prefs).getString(_logKey);
    if (raw == null) return <PracticeSession>[];
    return <PracticeSession>[
      for (final dynamic e in jsonDecode(raw) as List<dynamic>)
        PracticeSession(
          DateTime.fromMillisecondsSinceEpoch((e as List<dynamic>)[0] as int),
          Duration(seconds: e[1] as int),
        ),
    ];
  }

  /// Minutes practised on [now]'s calendar day.
  static int todayMinutes(List<PracticeSession> all, DateTime now) => all
      .where((PracticeSession s) => _sameDay(s.start, now))
      .fold(Duration.zero, (Duration t, PracticeSession s) => t + s.length)
      .inMinutes;

  /// Sessions started in the last seven days, today included.
  static int lastSevenDays(List<PracticeSession> all, DateTime now) {
    final DateTime from = DateTime(now.year, now.month, now.day - 6);
    return all.where((PracticeSession s) => !s.start.isBefore(from)).length;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
