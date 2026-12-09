import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/backend/offline.dart';
import 'package:hemanthreddy/core/widgets/offline_banner.dart';
import 'package:hemanthreddy/features/identity/presentation/session_gate.dart';

import '../features/identity/identity_admin_test.dart'
    show FakeIdentity, FakeRepo, admin, app;

/// M06 / D89: the offline strip follows Firestore's `isFromCache`, after a
/// grace period that skips the normal cache-first start.
void main() {
  test('from cache past the grace period: showing saved data', () async {
    const Duration grace = Duration(milliseconds: 200);
    Future<void> wait(int ms) =>
        Future<void>.delayed(Duration(milliseconds: ms));
    final SavedDataTracker tracker = SavedDataTracker(grace: grace);
    final StreamController<bool> src = StreamController<bool>();
    final StreamSubscription<bool> sub = tracker
        .track(src.stream, (bool fromCache) => fromCache)
        .listen((_) {});

    src.add(true); // cache-first flash at start-up …
    await wait(50);
    src.add(false); // … then the server answers
    await wait(400);
    expect(tracker.showing.value, isFalse, reason: 'start-up flash');

    src.add(true); // server unreachable: Firestore serves its cache
    await wait(50);
    expect(tracker.showing.value, isFalse, reason: 'still in grace');
    await wait(400);
    expect(tracker.showing.value, isTrue);

    src.add(false); // back online
    await wait(10);
    expect(tracker.showing.value, isFalse);

    src.add(true);
    await wait(400);
    expect(tracker.showing.value, isTrue);
    await sub.cancel(); // screen closed: its listener no longer counts
    expect(tracker.showing.value, isFalse);
  });

  testWidgets('signed-in admin sees the M06 strip only while offline', (
    WidgetTester t,
  ) async {
    final FakeIdentity identity = FakeIdentity();
    final FakeRepo repo = FakeRepo();
    await t.pumpWidget(
      app(
        SessionGate(
          service: identity,
          repository: repo,
          guest: const SizedBox(),
        ),
      ),
    );
    identity.controller.add(admin);
    await t.pumpAndSettle();
    expect(find.text(OfflineBanner.text), findsNothing);
    repo.saved.value = true;
    await t.pumpAndSettle();
    expect(find.text(OfflineBanner.text), findsOneWidget);
    expect(identity.calls, isNot(contains('signOut')), reason: 'stays in');
    repo.saved.value = false;
    await t.pumpAndSettle();
    expect(find.text(OfflineBanner.text), findsNothing);
  });
}
