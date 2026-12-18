import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/content/academy_channels.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/branches/domain/branch.dart';
import 'package:hemanthreddy/features/guest/screens/contact_screen.dart';
import 'package:hemanthreddy/features/guest/screens/watch_practise_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Owner brief 2026-12-18: official YouTube channel, website practice
/// sheets and contact/social channels (Watch & Practise, Contact GU02).
void main() {
  final List<Uri> opened = <Uri>[];

  setUp(() {
    opened.clear();
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = original);
  });

  Future<void> pump(WidgetTester t, Widget w, {double scale = 1}) async {
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: w),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester t, String text) async {
    await t.scrollUntilVisible(
      find.text(text).first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(find.text(text).first);
    await t.pump();
  }

  test('links point at the official channels', () {
    expect(AcademyChannels.call.toString(), 'tel:+919866513521');
    expect(
      AcademyChannels.mail.toString(),
      'mailto:contact@saamavedamusicacademy.in',
    );
    expect(AcademyChannels.whatsApp().host, 'wa.me');
    expect(AcademyChannels.whatsApp().path, '/919866513521');
    expect(
      AcademyChannels.youTubePlaylists.toString(),
      'https://www.youtube.com/@saamavedamusicacademy/playlists',
    );
    expect(
      AcademyChannels.sheet('janta_swaras.pdf').toString(),
      'https://www.saamavedamusicacademy.in/images/janta_swaras.pdf',
    );
    expect(AcademyChannels.practiceSheets, hasLength(5));
  });

  testWidgets('Watch & Practise opens the channel, its tabs, every sheet '
      'and the social channels', (t) async {
    setViewport(t, logical: const Size(390, 3200));
    await pump(t, WatchPractiseScreen(onBack: () {}));
    await t.tap(find.text('Open Our Channel'));
    await t.pump();
    for (final String label in <String>['Videos', 'Playlists', 'Shorts']) {
      await t.tap(find.bySemanticsLabel('$label on YouTube'));
      await t.pump();
    }
    for (final (String title, String _) in AcademyChannels.practiceSheets) {
      await tapText(t, title);
    }
    for (final String s in <String>[
      'Instagram',
      'Facebook',
      'WhatsApp Channel',
    ]) {
      await tapText(t, s);
    }
    expect(opened, <Uri>[
      AcademyChannels.youTube,
      AcademyChannels.youTubeVideos,
      AcademyChannels.youTubePlaylists,
      AcademyChannels.youTubeShorts,
      for (final (String _, String file) in AcademyChannels.practiceSheets)
        AcademyChannels.sheet(file),
      AcademyChannels.instagram,
      AcademyChannels.facebook,
      AcademyChannels.whatsAppChannel,
    ]);
  });

  testWidgets('a link that cannot open says so', (t) async {
    ExternalLinks.opener = (Uri u) async => false;
    setViewport(t, logical: const Size(390, 1200));
    await pump(t, WatchPractiseScreen(onBack: () {}));
    await t.tap(find.text('Open Our Channel'));
    await t.pumpAndSettle();
    expect(find.text('Could not open YouTube on this device.'), findsOneWidget);
  });

  testWidgets('Contact calls, WhatsApps, emails and opens branches', (t) async {
    final List<Branch> branches = <Branch>[];
    int demos = 0;
    int watch = 0;
    setViewport(t, logical: const Size(390, 3600));
    await pump(
      t,
      ContactAcademyScreen(
        onBack: () {},
        onBranchSelected: branches.add,
        onBookDemo: () => demos++,
        onWatchPractise: () => watch++,
      ),
    );
    expect(find.text("We're Here to Help"), findsOneWidget);
    expect(find.textContaining('Annamayya'), findsNothing);
    await tapText(t, 'Call +91 9866513521');
    await tapText(t, 'Message on WhatsApp');
    await tapText(t, 'Email the Academy');
    expect(opened.map((Uri u) => u.scheme), <String>['tel', 'https', 'mailto']);

    await tapText(t, 'Miyapur');
    expect(branches.single.id, 'miyapur');
    await tapText(t, 'Watch & Practise');
    await tapText(t, 'Book a Free Demo');
    expect((watch, demos), (1, 1));
  });

  for (final double scale in <double>[1, 2]) {
    testWidgets(
      'both pages: guidelines and no overflow at ${scale}x on 320 dp',
      (t) async {
        final SemanticsHandle h = t.ensureSemantics();
        setViewport(t, logical: const Size(320, 640));
        for (final Widget w in <Widget>[
          WatchPractiseScreen(onBack: () {}),
          ContactAcademyScreen(
            onBack: () {},
            onBranchSelected: (_) {},
            onBookDemo: () {},
            onWatchPractise: () {},
          ),
        ]) {
          await pump(t, w, scale: scale);
          expect(t.takeException(), isNull);
          if (scale == 1) {
            await expectLater(t, meetsGuideline(androidTapTargetGuideline));
            await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
            await expectLater(t, meetsGuideline(textContrastGuideline));
          }
          await t.drag(find.byType(Scrollable).first, const Offset(0, -6000));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        h.dispose();
      },
    );
  }
}
