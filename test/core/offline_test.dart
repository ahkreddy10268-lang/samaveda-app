import 'dart:io' show SocketException;

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/backend/offline.dart';
import 'package:hemanthreddy/core/widgets/async_content.dart';
import 'package:hemanthreddy/features/admin/data/academy_repository.dart';
import 'package:hemanthreddy/features/admin/presentation/admin_common.dart';

FirebaseException fb(String code) =>
    FirebaseException(plugin: 'test', code: code);

void main() {
  test('network failures are offline; server refusals are not', () {
    expect(isOfflineError(const SocketException('no route')), isTrue);
    expect(isOfflineError(fb('unavailable')), isTrue);
    expect(isOfflineError(fb('network-request-failed')), isTrue);
    expect(isOfflineError(fb('permission-denied')), isFalse);
    expect(isOfflineError(fb('user-disabled')), isFalse);
    expect(isOfflineError(null), isFalse);
  });

  test('admin actions say offline, not "server", for network failures', () {
    expect(
      failureMessage(const AcademyFailure('x', code: 'unavailable')),
      'You’re offline. Connect to the internet and try again.',
    );
    expect(
      failureMessage(const AcademyFailure('x', code: 'internal')),
      "Couldn't reach the academy server. Please try again.",
    );
  });

  testWidgets('a Firestore unavailable error shows the offline state', (
    WidgetTester t,
  ) async {
    int loads = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncContent<int>(
            load: () async {
              loads++;
              throw fb('unavailable');
            },
            builder: (_, int v) => Text('$v'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('You are offline'), findsOneWidget);
    await t.tap(find.text('Try Again'));
    await t.pumpAndSettle();
    expect(loads, 2);
  });
}
