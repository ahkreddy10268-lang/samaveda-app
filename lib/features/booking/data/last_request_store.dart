import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/demo_request.dart';

/// The last demo request this device sent, kept on the device so My Journey
/// and Your Booking can show it. Stores only the server reference and the
/// choices (course, branch, preference); never the name or mobile number.
class SentRequest {
  const SentRequest({
    required this.reference,
    required this.courseId,
    required this.branchId,
    required this.sentAt,
    this.preference,
  });

  factory SentRequest.of(DemoRequest r, String reference, DateTime sentAt) =>
      SentRequest(
        reference: reference,
        courseId: r.courseId,
        branchId: r.branchId,
        sentAt: sentAt,
        preference: preferenceLine(r),
      );

  final String reference;
  final String courseId;

  /// Null for an online request.
  final String? branchId;
  final DateTime sentAt;

  /// The preferred day and time as shown, e.g. "Saturday · 3:00 PM".
  final String? preference;

  Map<String, Object?> toJson() => <String, Object?>{
    'reference': reference,
    'courseId': courseId,
    'branchId': branchId,
    'sentAt': sentAt.toIso8601String(),
    'preference': preference,
  };

  static SentRequest? fromJson(Map<String, Object?> j) {
    final Object? ref = j['reference'];
    final Object? course = j['courseId'];
    final Object? branch = j['branchId'];
    final DateTime? sent = DateTime.tryParse('${j['sentAt']}');
    if (ref is! String || course is! String || branch is! String?) return null;
    if (sent == null) return null;
    return SentRequest(
      reference: ref,
      courseId: course,
      branchId: branch,
      sentAt: sent,
      preference: j['preference'] as String?,
    );
  }
}

/// "Saturday · 3:00 PM" (branch timing) or "Sat, Sun · Evening" (online).
String? preferenceLine(DemoRequest r) {
  final String days = r.preferredDays.length == 1 && r.preferredSlot != null
      ? _fullDay(r.preferredDays.single)
      : <String>[
          for (final (String code, String label) in weekdays)
            if (r.preferredDays.contains(code)) label,
        ].join(', ');
  final String? time = r.preferredSlot ?? r.preferredTime?.label;
  final String line = <String>[if (days.isNotEmpty) days, ?time].join(' · ');
  return line.isEmpty ? null : line;
}

String _fullDay(String code) => const <String, String>{
  'mon': 'Monday',
  'tue': 'Tuesday',
  'wed': 'Wednesday',
  'thu': 'Thursday',
  'fri': 'Friday',
  'sat': 'Saturday',
  'sun': 'Sunday',
}[code]!;

abstract final class LastRequestStore {
  static const String _key = 'booking.lastRequest';

  /// The last sent request, for screens that stay mounted (My Journey).
  static final ValueNotifier<SentRequest?> latest = ValueNotifier<SentRequest?>(
    null,
  );
  static bool _loaded = false;

  /// Loads [latest] from storage once per app run.
  static Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    latest.value ??= await load();
  }

  static Future<void> save(SentRequest r) async {
    latest.value = r;
    try {
      await (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode(r.toJson()),
      );
    } catch (_) {
      // Storage is a convenience; the confirmation screen already shows it.
    }
  }

  static Future<SentRequest?> load() async {
    try {
      final String? raw = (await SharedPreferences.getInstance()).getString(
        _key,
      );
      if (raw == null) return null;
      final Object? j = jsonDecode(raw);
      return j is Map<String, Object?> ? SentRequest.fromJson(j) : null;
    } catch (_) {
      return null;
    }
  }
}
