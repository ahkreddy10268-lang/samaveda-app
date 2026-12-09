import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../backend/backend.dart';

/// Owner test access: one-tap sign-in to the seeded emulator accounts, the
/// emulator's one-time code on screen, and raw error codes on sign-in
/// failures.
///
/// On only when BOTH hold (fail closed, like `PreviewMode`):
/// - a debug build (`kDebugMode`; false in profile and release),
/// - `--dart-define=TEST_MODE=true` (exact text).
///
/// [enabled] is a compile-time constant, so release builds drop every
/// test-mode screen, account and string (`tool/verify_test_mode_isolation.sh`
/// proves it on the real binary).
abstract final class TestMode {
  static const bool enabled =
      kDebugMode && String.fromEnvironment('TEST_MODE') == 'true';

  /// The same rule as [enabled], for tests.
  static bool resolve({required bool isDebug, required String flag}) =>
      isDebug && flag == 'true';

  /// Seed password from `firebase-tests/seed.mjs` (emulator only).
  static const String seedPassword = 'Test-Only-2026!';

  /// The seeded accounts behind the "Sign in as…" buttons.
  static const List<TestAccount> accounts = <TestAccount>[
    TestAccount('Admin', 'Test Owner', email: 'owner@samaveda.test'),
    TestAccount(
      'Front desk (Gachibowli)',
      'Test Front Desk',
      email: 'gachibowli.staff@samaveda.test',
    ),
    TestAccount(
      'Teacher',
      'Test Teacher, Kondapur',
      email: 'teacher@samaveda.test',
    ),
    TestAccount(
      'Parent with 2 children',
      'Testparent One',
      phone: '9800000101',
    ),
    TestAccount('Parent with 1 child', 'Testparent Two', phone: '9800000102'),
    TestAccount(
      'Student',
      'Testchild Two',
      email: 'testchild2.student@samaveda.test',
    ),
  ];

  /// Latest code the Auth emulator generated for [nationalNumber], or null
  /// when the backend is not the emulator or no code exists yet. The
  /// emulator never sends SMS; it keeps the codes behind this REST endpoint.
  static Future<String?> emulatorCode(String nationalNumber) async {
    if (!enabled || Backend.mode != BackendMode.emulator) return null;
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 3);
    try {
      final HttpClientRequest req = await client.getUrl(
        Uri.http(
          '${Backend.emulatorHost}:9099',
          '/emulator/v1/projects/demo-samaveda/verificationCodes',
        ),
      );
      final HttpClientResponse res = await req.close();
      final Object? body = jsonDecode(await res.transform(utf8.decoder).join());
      return latestCode(body, nationalNumber);
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// The newest code for [nationalNumber] in the emulator's JSON reply
  /// (later entries are newer).
  @visibleForTesting
  static String? latestCode(Object? body, String nationalNumber) {
    if (body is! Map || body['verificationCodes'] is! List) return null;
    String? code;
    for (final Object? c in body['verificationCodes'] as List<Object?>) {
      if (c is Map && '${c['phoneNumber']}'.endsWith(nationalNumber)) {
        code = '${c['code']}';
      }
    }
    return code;
  }
}

class TestAccount {
  const TestAccount(this.label, this.who, {this.email, this.phone});

  /// Button text, e.g. "Parent with 2 children".
  final String label;

  /// Seeded display name.
  final String who;

  /// Email sign-in (staff and students), with [TestMode.seedPassword].
  final String? email;

  /// Phone sign-in (parents): 10-digit national number.
  final String? phone;
}
