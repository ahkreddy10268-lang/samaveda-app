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
    this.preferredDate,
    this.preferredTime,
  });

  factory SentRequest.of(DemoRequest r, String reference, DateTime sentAt) =>
      SentRequest(
        reference: reference,
        courseId: r.courseId,
        branchId: r.branchId,
        sentAt: sentAt,
        preferredDate: r.preferredDate,
        preferredTime: r.preferredTime,
      );

  final String reference;
  final String courseId;
  final String branchId;
  final DateTime sentAt;
  final DateTime? preferredDate;
  final PreferredTime? preferredTime;

  Map<String, Object?> toJson() => <String, Object?>{
    'reference': reference,
    'courseId': courseId,
    'branchId': branchId,
    'sentAt': sentAt.toIso8601String(),
    'preferredDate': preferredDate == null ? null : isoDay(preferredDate!),
    'preferredTime': preferredTime?.name,
  };

  static SentRequest? fromJson(Map<String, Object?> j) {
    final Object? ref = j['reference'];
    final Object? course = j['courseId'];
    final Object? branch = j['branchId'];
    final DateTime? sent = DateTime.tryParse('${j['sentAt']}');
    if (ref is! String || course is! String || branch is! String) return null;
    if (sent == null) return null;
    return SentRequest(
      reference: ref,
      courseId: course,
      branchId: branch,
      sentAt: sent,
      preferredDate: j['preferredDate'] is String
          ? DateTime.tryParse(j['preferredDate']! as String)
          : null,
      preferredTime: PreferredTime.values
          .where((PreferredTime t) => t.name == j['preferredTime'])
          .firstOrNull,
    );
  }
}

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
