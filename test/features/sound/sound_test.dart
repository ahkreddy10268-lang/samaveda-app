import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/sound/sound_port.dart';
import 'package:hemanthreddy/design_system/design_system.dart';
import 'package:hemanthreddy/features/booking/domain/demo_request.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_review_screen.dart';
import 'package:hemanthreddy/features/sound/sound_screens.dart';
import 'package:hemanthreddy/features/student/blueprint/bp_shell.dart';
import 'package:hemanthreddy/features/student/blueprint/student_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';
import '../booking/booking_flow_test.dart'
    show FakeRepository, bookingApp, chooseInPerson, fillDetails, open, tapText;
import '../entry/entry_flow_test.dart' show Harness;
import '../identity/identity_admin_test.dart' show app;

/// Records what the app asks the sound layer to do.
class FakeSound implements SoundPort {
  final List<String> calls = <String>[];

  List<SoundCue> get cues => <SoundCue>[
    for (final String c in calls)
      if (c.startsWith('cue:'))
        SoundCue.values.byName(c.substring('cue:'.length)),
  ];

  @override
  Future<void> cue(SoundCue cue) async => calls.add('cue:${cue.name}');
  @override
  Future<void> playSwara(Swara s, {PitchClass? sa}) async =>
      calls.add('swara:${s.name}${sa == null ? '' : '@${sa.name}'}');
  @override
  Future<void> startDrone() async => calls.add('startDrone');
  @override
  Future<void> stopDrone() async => calls.add('stopDrone');
}

void main() {
  late FakeSound fake;
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Sound.reset();
    fake = FakeSound();
    Sound.port = fake;
  });
  tearDown(Sound.reset);

  group('pitch maths', () {
    test('C♯ Sa is about 277.18 Hz; A is 440; C is 261.63', () {
      expect(saFrequency(PitchClass.cSharp), closeTo(277.18, 0.01));
      expect(saFrequency(PitchClass.a), closeTo(440, 1e-9));
      expect(saFrequency(PitchClass.c), closeTo(261.63, 0.01));
    });

    test('Pa is 7 semitones above Sa; upper Sa is an octave', () {
      final double sa = saFrequency(PitchClass.cSharp);
      expect(
        swaraFrequency(PitchClass.cSharp, Swara.pa) / sa,
        closeTo(math.pow(2, 7 / 12), 1e-12),
      );
      expect(
        swaraFrequency(PitchClass.cSharp, Swara.saUpper),
        closeTo(2 * sa, 1e-9),
      );
    });

    test('natural swaras only, and their Western notes from C♯', () {
      expect(
        <int>[for (final Swara s in Swara.values) s.semitones],
        <int>[0, 2, 4, 5, 7, 9, 11, 12],
      );
      expect(
        <String>[
          for (final Swara s in Swara.values)
            PitchClass.cSharp.plus(s.semitones).label,
        ],
        <String>['C♯', 'D♯', 'F', 'F♯', 'G♯', 'A♯', 'C', 'C♯'],
      );
    });
  });

  test('the cue table matches the Sound map', () {
    expect(cueNotes, <SoundCue, List<Swara>>{
      SoundCue.step1: <Swara>[Swara.sa],
      SoundCue.step2: <Swara>[Swara.re],
      SoundCue.step3: <Swara>[Swara.ga],
      SoundCue.requestSent: <Swara>[Swara.pa, Swara.saUpper],
      SoundCue.celebrate: <Swara>[Swara.sa, Swara.ga, Swara.pa, Swara.saUpper],
      SoundCue.signedIn: <Swara>[Swara.sa],
    });
    expect(noteLength, const Duration(milliseconds: 150));
    final Duration phrase =
        cueNoteLength(SoundCue.celebrate) *
        cueNotes[SoundCue.celebrate]!.length;
    expect(phrase <= const Duration(milliseconds: 450), isTrue);
  });

  group('settings', () {
    test('default is off, Sa C♯', () async {
      final SoundSettings s = SoundSettings();
      await s.load();
      expect(s.enabled, isFalse);
      expect(s.saPitch, PitchClass.cSharp);
    });

    test('persistence round-trip', () async {
      final SoundSettings a = SoundSettings();
      await a.setEnabled(true);
      await a.setSaPitch(PitchClass.g);
      final SoundSettings b = SoundSettings();
      await b.load();
      expect(b.enabled, isTrue);
      expect(b.saPitch, PitchClass.g);
    });

    test('an unknown stored pitch falls back to C♯', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SoundSettings.saKey: 'h',
      });
      final SoundSettings s = SoundSettings();
      await s.load();
      expect(s.saPitch, PitchClass.cSharp);
    });

    test('cues are gated by the setting; the drone is not', () async {
      await Sound.cue(SoundCue.step1);
      await Sound.startDrone();
      expect(fake.calls, <String>['startDrone']);
      await Sound.settings.setEnabled(true);
      await Sound.cue(SoundCue.step1);
      expect(fake.cues, <SoundCue>[SoundCue.step1]);
    });
  });

  group('booking cues', () {
    Future<void> book(WidgetTester tester) async {
      final FakeRepository repo = FakeRepository(
        isLive: true,
        answer: () async => const DemoRequestSubmitted('SMV-0001'),
      );
      await open(tester, bookingApp(repository: repo));
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      await fillDetails(tester);
      await tapText(tester, BookingReviewScreen.sendLabel);
    }

    testWidgets('sound off: no cue across a full booking', (tester) async {
      await book(tester);
      expect(fake.calls, isEmpty);
    });

    testWidgets('sound on: step1, step2, step3, requestSent', (tester) async {
      await Sound.settings.setEnabled(true);
      await book(tester);
      expect(fake.cues, <SoundCue>[
        SoundCue.step1,
        SoundCue.step2,
        SoundCue.step3,
        SoundCue.requestSent,
      ]);
    });
  });

  group('practice drone', () {
    Future<void> openPractice(WidgetTester tester) async {
      setViewport(tester, logical: const Size(412, 2400));
      await tester.pumpWidget(
        app(
          StudentShell(
            data: StudentData.fresh,
            onSignOut: () {},
            accountId: 'a',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Practice').last);
      await tester.pumpAndSettle();
      expect(find.text('Sa = C♯'), findsOneWidget);
    }

    Future<void> play(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Play drone'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play drone'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(Sound.droning.value, isTrue);
      expect(find.text('Stop drone'), findsOneWidget);
      expect(
        find.text('Drone playing · stops when you leave Practice'),
        findsOneWidget,
      );
    }

    testWidgets('stops on tab change', (tester) async {
      await openPractice(tester);
      await play(tester);
      await tester.tap(find.text('Home').last);
      await tester.pump(const Duration(milliseconds: 300));
      expect(fake.calls, <String>['startDrone', 'stopDrone']);
      expect(Sound.droning.value, isFalse);
    });

    testWidgets('stops when the app is paused', (tester) async {
      await openPractice(tester);
      await play(tester);
      for (final AppLifecycleState s in <AppLifecycleState>[
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump();
      expect(fake.calls, <String>['startDrone', 'stopDrone']);
      for (final AppLifecycleState s in <AppLifecycleState>[
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('stopping the practice timer stops the drone and, with sound '
        'on, plays the celebration', (tester) async {
      await Sound.settings.setEnabled(true);
      await openPractice(tester);
      await tester.tap(find.text('Start Practice'));
      await tester.pumpAndSettle();
      await play(tester);
      await tester.ensureVisible(find.text('Stop Practice'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Stop Practice'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(fake.calls, <String>['startDrone', 'stopDrone', 'cue:celebrate']);
    });

    testWidgets('Choose your Sa: preview on tap, Use saves, Cancel keeps', (
      tester,
    ) async {
      await openPractice(tester);
      await tester.tap(find.text('Change Sa'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('G'));
      await tester.pumpAndSettle();
      expect(fake.calls, <String>['swara:sa@g']);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(Sound.settings.saPitch, PitchClass.cSharp);
      await tester.tap(find.text('Change Sa'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('G'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use G'));
      await tester.pumpAndSettle();
      expect(Sound.settings.saPitch, PitchClass.g);
      expect(find.text('Sa = G'), findsOneWidget);
    });

    testWidgets('Swara keyboard: a key plays its swara; labels carry the '
        'Western note', (tester) async {
      await openPractice(tester);
      await tester.tap(find.text('Swara keyboard'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Ga, F'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ga, F'));
      await tester.pumpAndSettle();
      expect(fake.calls, <String>['swara:ga']);
    });
  });

  testWidgets('Welcome speaker toggles the setting and its label', (
    tester,
  ) async {
    final SemanticsHandle sem = tester.ensureSemantics();
    setViewport(tester, logical: const Size(402, 874));
    await tester.pumpWidget(Harness().app());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Swara sounds off'), findsOneWidget);
    await tester.tap(find.byType(SoundToggleButton));
    await tester.pump();
    expect(Sound.settings.enabled, isTrue);
    expect(find.bySemanticsLabel('Swara sounds on'), findsOneWidget);
    expect(find.text('Swara sounds on'), findsOneWidget); // toast
    expect(fake.cues, <SoundCue>[SoundCue.signedIn]); // one soft Sa
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byType(SoundToggleButton));
    await tester.pumpAndSettle();
    expect(Sound.settings.enabled, isFalse);
    expect(find.bySemanticsLabel('Swara sounds off'), findsOneWidget);
    expect(fake.cues, <SoundCue>[SoundCue.signedIn], reason: 'no cue when off');
    sem.dispose();
  });

  testWidgets('Settings › Sound switch is off by default and saves', (
    tester,
  ) async {
    setViewport(tester, logical: const Size(402, 1200));
    await tester.pumpWidget(
      MaterialApp(theme: SvTheme.light(), home: const SoundSettingsScreen()),
    );
    await tester.pumpAndSettle();
    final Finder row = find.byType(SvToggleRow);
    expect(tester.widget<SvToggleRow>(row).value, isFalse);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(tester.widget<SvToggleRow>(row).value, isTrue);
    expect(
      (await SharedPreferences.getInstance()).getBool(SoundSettings.enabledKey),
      isTrue,
    );
  });

  for (final (String mode, ThemeData theme) in <(String, ThemeData)>[
    ('light', SvTheme.light()),
    ('dark', SvTheme.dark()),
  ]) {
    for (final (String name, Widget screen) in <(String, Widget)>[
      (
        'SN03 Choose your Sa',
        const Scaffold(
          body: SafeArea(
            child: Padding(padding: EdgeInsets.all(16), child: ChooseSaSheet()),
          ),
        ),
      ),
      ('SN04 Swara keyboard', const SwaraKeyboardScreen()),
      ('SN05 Settings › Sound', const SoundSettingsScreen()),
    ]) {
      testWidgets('$name ($mode): tap target, labels, contrast', (
        tester,
      ) async {
        final SemanticsHandle h = tester.ensureSemantics();
        setViewport(tester, logical: const Size(402, 1200));
        await tester.pumpWidget(MaterialApp(theme: theme, home: screen));
        await tester.pumpAndSettle();
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(
              size: Size(44, 44),
              link: 'app floor 44',
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        h.dispose();
      });
    }
  }
}
