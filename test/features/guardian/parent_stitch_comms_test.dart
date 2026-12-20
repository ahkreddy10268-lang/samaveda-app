import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/features/guardian/blueprint/parent_data.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_comms.dart';
import 'package:hemanthreddy/features/guardian/blueprint/pp_shell.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../identity/identity_admin_test.dart' show app;

final ParentData _real = ParentData.forAccount(
  guardianId: 'g1',
  students: const <Never>[],
  links: const <Never>[],
);

void main() {
  int signOuts = 0;

  Future<void> host(
    WidgetTester tester,
    Widget page, {
    ParentData data = ParentData.preview,
    Size size = const Size(412, 3000),
    double text = 1,
  }) async {
    setViewport(tester, logical: size);
    final ParentScope scope = ParentScope(
      data: data,
      childIndex: 0,
      onSignOut: () => signOuts++,
      selectTab: (_) {},
      selectChild: (_) {},
      child: page,
    );
    ParentScope.active = scope;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(text)),
        child: app(scope),
      ),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() => ParentScope.active = null);

  testWidgets('hub: sample threads per child; chips filter them', (
    tester,
  ) async {
    await host(tester, const AcademyMessages());
    expect(find.text('ILLUSTRATIVE PREVIEW'), findsOneWidget);
    expect(find.text('Guru Ananya Lakshmi'), findsOneWidget);
    expect(find.text('Guru Sai Charan'), findsOneWidget);
    expect(find.textContaining('Testchild Five practised'), findsOneWidget);
    await tester.ensureVisible(find.text('Testchild Six').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testchild Six').first);
    await tester.pumpAndSettle();
    expect(find.text('Guru Ananya Lakshmi'), findsNothing);
    expect(find.text('Winter Break Schedule Reminder'), findsOneWidget);
  });

  testWidgets('thread composer adds locally only and says so', (tester) async {
    await host(tester, const MessageDetail(child: 1));
    expect(find.text('Guru Sai Charan'), findsOneWidget);
    expect(find.textContaining('Namaste Testparent'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Thank you, Guruji');
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(find.text('Thank you, Guruji'), findsOneWidget);
    expect(
      find.text(
        'Added to local preview only. Real message delivery is not enabled.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('real accounts: honest messaging and notification states', (
    tester,
  ) async {
    await host(tester, const MessageDetail(), data: _real);
    expect(find.text('Messaging is not enabled yet'), findsOneWidget);
    await host(tester, const ParentNotifications(), data: _real);
    expect(find.text("You're all caught up."), findsOneWidget);
    expect(find.text('Notification Service Pending'), findsOneWidget);
    await host(tester, const NotificationDetail(index: 0), data: _real);
    expect(find.text('This notification is unavailable'), findsOneWidget);
  });

  testWidgets('notifications: filter, mark all read locally, open detail', (
    tester,
  ) async {
    await host(tester, const ParentNotifications());
    expect(find.text('Term fee receipt recorded'), findsOneWidget);
    await tester.ensureVisible(find.text('Events'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Term fee receipt recorded'), findsNothing);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all as read?'), findsOneWidget);
    await tester.tap(find.text('Mark Read'));
    await tester.pump();
    expect(find.text('Marked as read in preview only.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
    await tester.tap(find.text('Annual Classical Music Showcase'));
    await tester.pumpAndSettle();
    expect(find.text('Family-Wide'), findsOneWidget);
    expect(find.text('Open Discover'), findsOneWidget);
  });

  testWidgets('help: WhatsApp opens a prefilled chat, nothing sent', (
    tester,
  ) async {
    final List<Uri> opened = <Uri>[];
    final Future<bool> Function(Uri) saved = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = saved);
    await host(tester, const ParentSupport());
    await tester.tap(find.text('Message on WhatsApp'));
    await tester.pumpAndSettle();
    expect(opened.single.host, 'wa.me');
    expect(opened.single.path, '/919866513521');
    await tester.tap(find.text('App Access & Sign-In'));
    await tester.pumpAndSettle();
    expect(find.textContaining('activated after academy'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Why is my payment not marked confirmed immediately?'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('verified manually'), findsOneWidget);
  });

  testWidgets('settings: fixed items say why; sign out asks first', (
    tester,
  ) async {
    signOuts = 0;
    await host(tester, const ParentSettings());
    expect(find.textContaining('English only in this build'), findsOneWidget);
    expect(find.textContaining('Not Configured'), findsOneWidget);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign Out of SaMaVeDa?'), findsOneWidget);
    await tester.tap(find.text('Sign Out').last);
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  testWidgets('every comms screen fits 2x text at 360dp', (tester) async {
    for (final ParentData d in <ParentData>[ParentData.preview, _real]) {
      for (final Widget w in <Widget>[
        const AcademyMessages(),
        const MessageDetail(),
        const MessageDetail(child: 1),
        const ParentNotifications(),
        for (int i = 0; i < parentNotes.length; i++)
          NotificationDetail(index: i),
        const ParentSupport(),
        const ParentSettings(),
      ]) {
        await host(tester, w, data: d, size: const Size(360, 6000), text: 2);
        expect(tester.takeException(), isNull, reason: '$w');
      }
    }
  });
}
