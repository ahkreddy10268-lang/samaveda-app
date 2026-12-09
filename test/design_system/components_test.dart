import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/design_system/design_system.dart';

/// One screen holding every component, used by the a11y and layout checks.
Widget catalogue({required ThemeData theme, double textScale = 1}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(402, 2600),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        appBar: SvAppBar(
          title: 'Recital detail',
          actionLabel: 'Edit',
          onAction: () {},
          onBack: () {},
        ),
        bottomNavigationBar: SvBottomNav(
          destinations: SvTabs.admin,
          currentIndex: 3,
          onSelect: (_) {},
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            const SvScreenTitle(
              'Admissions',
              subtitle: 'Gachibowli · this week',
            ),
            SvSegmented(
              options: const <String>['Students', 'Guardians'],
              selected: 0,
              onChanged: (_) {},
            ),
            SvPill(label: 'Book a Free Demo Class', onPressed: () {}),
            SvPill(
              label: 'Add a practice log',
              icon: Icons.add,
              onPressed: () {},
            ),
            SvPill(
              label: 'Delete recording',
              style: SvPillStyle.outlined,
              destructive: true,
              onPressed: () {},
            ),
            SvPill(
              label: 'Continue',
              style: SvPillStyle.outlined,
              onPressed: () {},
            ),
            SvPill(label: 'Pay now', style: SvPillStyle.gold, onPressed: () {}),
            SvHeroCard(
              eyebrow: 'Next step',
              title: 'Choose a demo slot',
              body: 'It takes a minute.',
              actionLabel: 'Open',
              onAction: () {},
            ),
            const SvPendingCard(
              feature: 'Practice log',
              purpose: 'Share practice with your teacher.',
              opensWhen: 'Opens after your first class',
            ),
            SvSectionHeader(
              title: 'Your family',
              actionLabel: 'View all',
              onAction: () {},
            ),
            SvPersonRow(
              name: 'Testchild One',
              meta: 'Kondapur · Vocal',
              onTap: () {},
            ),
            SvNavRow(
              title: 'Attendance',
              subtitle: 'This month',
              icon: SvIcon.attendance,
              onTap: () {},
            ),
            const SvInfoRow(label: 'Branch', value: 'Madinaguda'),
            const SvInfoRow(
              label: 'Note',
              value: 'Bring the violin tuned and arrive early this week.',
            ),
            SvGrowthRow(
              title: 'Shruti',
              status: 'No observations yet',
              onTap: () {},
            ),
            SvToggleRow(
              title: 'Class reminders',
              helper: 'An hour before',
              value: true,
              onChanged: (_) {},
            ),
            SvToggleRow(
              title: 'Fee reminders',
              value: false,
              onChanged: (_) {},
            ),
            SvSlotOption(
              time: 'Sat 14 Dec · 10:00 am',
              meta: 'Miyapur · Keyboard',
              selected: true,
              onTap: () {},
            ),
            SvSlotOption(
              time: 'Sun 15 Dec · 4:00 pm',
              meta: 'Miyapur · Keyboard',
              selected: false,
              onTap: () {},
            ),
            SvChecklistItem(title: 'Add your child', done: true, onTap: () {}),
            SvChecklistItem(
              title: 'Pick a batch',
              helper: 'Takes a minute',
              done: false,
              onTap: () {},
            ),
            Wrap(
              children: <Widget>[
                for (final SvChipTone t in SvChipTone.values)
                  SvChip(label: t.name, tone: t, onTap: () {}),
              ],
            ),
            Wrap(
              children: <Widget>[
                for (final SvDayState s in SvDayState.values)
                  SvCalendarDay(day: 12, state: s),
              ],
            ),
            const SvMessageBubble(
              text: 'Practise twice today.',
              meta: '10:42 am',
              fromMe: false,
            ),
            const SvMessageBubble(text: 'Done.', meta: '6:15 pm', fromMe: true),
            const SvField(
              label: 'Child’s name',
              helper: 'As on the school record',
            ),
            const SvField(
              label: 'Phone number',
              error: 'Enter a 10-digit number',
            ),
            const SvField(label: 'Search', hint: 'Search your students'),
            SvSelectField<int>(
              label: 'Branch',
              hint: 'Choose a branch',
              value: 1,
              options: const <(int, String)>[(1, 'Kondapur'), (2, 'Miyapur')],
              onChanged: (_) {},
            ),
            SvDateField(
              label: 'Date',
              hint: 'Choose a date',
              value: null,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              onChanged: (_) {},
              error: 'Choose a date',
            ),
            const SvOfflineBanner(),
            const Row(
              children: <Widget>[
                Expanded(
                  child: SvStatTile(value: '12', label: 'Classes'),
                ),
                Expanded(
                  child: SvStatTile(value: '3', label: 'Practice days'),
                ),
              ],
            ),
            SvEmptyState(
              title: 'Nothing yet',
              message: 'Classes will show here.',
              actionLabel: 'Try again',
              onAction: () {},
            ),
            SvEmptyState(
              iconData: Icons.person_outline,
              title: 'No students yet',
              message: 'Students appear when the academy assigns them.',
              actionLabel: 'Contact the academy',
              onAction: () {},
              secondaryLabel: 'Plan lessons',
              onSecondary: () {},
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final (String mode, ThemeData theme) in <(String, ThemeData)>[
    ('light', SvTheme.light()),
    ('dark', SvTheme.dark()),
  ]) {
    group(mode, () {
      testWidgets('meets tap-target, label and contrast guidelines', (
        WidgetTester t,
      ) async {
        final SemanticsHandle h = t.ensureSemantics();
        t.view.physicalSize = const Size(402, 2600);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(catalogue(theme: theme));
        await t.pumpAndSettle(const Duration(milliseconds: 100));
        await expectLater(
          t,
          meetsGuideline(
            const MinimumTapTargetGuideline(
              size: Size(44, 44),
              link: 'SC 2.5.8 / app floor 44',
            ),
          ),
        );
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
        h.dispose();
      });

      for (final double scale in <double>[1, 1.3]) {
        for (final double width in <double>[360, 402]) {
          testWidgets('no overflow at ${width.toInt()} px, text ×$scale', (
            WidgetTester t,
          ) async {
            t.view.physicalSize = Size(width, 2600);
            t.view.devicePixelRatio = 1;
            addTearDown(t.view.reset);
            await t.pumpWidget(catalogue(theme: theme, textScale: scale));
            await t.pump(const Duration(milliseconds: 400));
            expect(t.takeException(), isNull);
          });
        }
      }
    });
  }

  testWidgets('icon pill: one label, icon and text share the colour', (
    WidgetTester t,
  ) async {
    final SemanticsHandle h = t.ensureSemantics();
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: Scaffold(
          body: SvPill(
            label: 'Start',
            icon: Icons.play_arrow,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Start'), findsOneWidget);
    final Color icon = t.widget<Icon>(find.byIcon(Icons.play_arrow)).color!;
    expect(t.widget<Text>(find.text('Start')).style!.color, icon);
    expect(icon, SvColors.light.onBrand);
    h.dispose();
  });

  testWidgets('destructive outlined pill: error-aa outline and label', (
    WidgetTester t,
  ) async {
    for (final (ThemeData theme, SvColors c) in <(ThemeData, SvColors)>[
      (SvTheme.light(), SvColors.light),
      (SvTheme.dark(), SvColors.dark),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SvPill(
              label: 'Delete',
              style: SvPillStyle.outlined,
              destructive: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final Material m = t.widget<Material>(
        find.descendant(
          of: find.byType(SvPill),
          matching: find.byType(Material),
        ),
      );
      expect(m.color, Colors.transparent);
      expect((m.shape! as StadiumBorder).side.color, c.errorAa);
      expect(t.widget<Text>(find.text('Delete')).style!.color, c.errorAa);
    }
  });

  testWidgets('empty state: custom icon and a working second action', (
    WidgetTester t,
  ) async {
    int primary = 0, secondary = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: Scaffold(
          body: SvEmptyState(
            iconData: Icons.person_outline,
            title: 'No students yet',
            message: 'Students appear when assigned.',
            actionLabel: 'Contact',
            onAction: () => primary++,
            secondaryLabel: 'Plan lessons',
            onSecondary: () => secondary++,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byType(SvIconView), findsNothing);
    await t.tap(find.text('Plan lessons'));
    expect((primary, secondary), (0, 1));
    final SvPill second = t.widget<SvPill>(
      find.widgetWithText(SvPill, 'Plan lessons'),
    );
    expect(second.style, SvPillStyle.outlined);
  });

  testWidgets('every icon renders', (WidgetTester t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: Wrap(
          children: <Widget>[
            for (final SvIcon i in SvIcon.values) SvIconView(i),
          ],
        ),
      ),
    );
    expect(find.byType(SvIconView), findsNWidgets(42));
    expect(t.takeException(), isNull);
  });

  testWidgets('toggle row flips and reports toggled state', (
    WidgetTester t,
  ) async {
    final SemanticsHandle h = t.ensureSemantics();
    bool v = false;
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext ctx, StateSetter set) => SvToggleRow(
              title: 'Class reminders',
              value: v,
              onChanged: (bool n) => set(() => v = n),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Class reminders'));
    await t.pumpAndSettle();
    expect(v, isTrue);
    expect(
      t.getSemantics(find.bySemanticsLabel('Class reminders')),
      matchesSemantics(
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    h.dispose();
  });

  testWidgets('calendar day speaks its state', (WidgetTester t) async {
    final SemanticsHandle h = t.ensureSemantics();
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: const SvCalendarDay(day: 12, state: SvDayState.absent),
      ),
    );
    expect(find.bySemanticsLabel('12, absent'), findsOneWidget);
    h.dispose();
  });

  testWidgets('long InfoRow values fall back to a stacked note', (
    WidgetTester t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: SvTheme.light(),
        home: const Scaffold(
          body: SvInfoRow(
            label: 'Note',
            value: 'A value much longer than twenty characters',
          ),
        ),
      ),
    );
    expect(find.byType(SvNote), findsOneWidget);
  });

  group('motion', () {
    testWidgets('Reduce Motion zeroes durations and scales', (
      WidgetTester t,
    ) async {
      late SvMotion m;
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (BuildContext ctx) {
              m = SvMotion.of(ctx);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(m.reduced, isTrue);
      expect(m.page, Duration.zero);
      expect(m.sheetIn, Duration.zero);
      expect(m.pressScale, 1);
    });

    testWidgets('standard motion matches the handoff', (WidgetTester t) async {
      expect(SvMotion.standard.page, const Duration(milliseconds: 300));
      expect(SvMotion.standard.dialog, const Duration(milliseconds: 200));
      expect(SvMotion.standard.sheetIn, const Duration(milliseconds: 320));
      expect(SvMotion.standard.sheetOut, const Duration(milliseconds: 250));
      expect(SvMotion.standard.pressScale, 0.97);
    });

    testWidgets('sheet: scrim first, then slide; closes in 250 ms', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        MaterialApp(
          theme: SvTheme.light(),
          home: Builder(
            builder: (BuildContext ctx) => Center(
              child: SvPill(
                label: 'Open',
                expand: false,
                onPressed: () =>
                    showSvSheet<void>(ctx, child: const Text('Sheet body')),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Open'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      // After the scrim phase the sheet has not moved yet.
      final double atScrimEnd = t.getTopLeft(find.text('Sheet body')).dy;
      await t.pump(const Duration(milliseconds: 320));
      final double settled = t.getTopLeft(find.text('Sheet body')).dy;
      expect(atScrimEnd, greaterThan(settled + 50));
      await t.tapAt(const Offset(20, 20));
      await t.pump();
      await t.pump(const Duration(milliseconds: 260));
      expect(find.text('Sheet body'), findsNothing);
    });

    testWidgets('dialog returns true on action', (WidgetTester t) async {
      bool? result;
      await t.pumpWidget(
        MaterialApp(
          theme: SvTheme.light(),
          home: Builder(
            builder: (BuildContext ctx) => Center(
              child: SvPill(
                label: 'Ask',
                expand: false,
                onPressed: () async => result = await showSvDialog(
                  ctx,
                  title: 'Sign out?',
                  message: 'You can sign in again any time.',
                  actionLabel: 'Sign out',
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Ask'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sign out'));
      await t.pumpAndSettle();
      expect(result, isTrue);
    });
  });

  group('batch 2 components', () {
    Widget host(Widget child) => MaterialApp(
      theme: SvTheme.light(),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );

    testWidgets('search: hint shows while empty, typing replaces it', (
      WidgetTester t,
    ) async {
      await t.pumpWidget(
        host(const SvField(label: 'Search', hint: 'Search your students')),
      );
      expect(find.text('Search your students'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Test');
      await t.pump();
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('select: reads as a button, sheet picks a value', (
      WidgetTester t,
    ) async {
      final SemanticsHandle h = t.ensureSemantics();
      String? value;
      await t.pumpWidget(
        host(
          StatefulBuilder(
            builder: (BuildContext ctx, StateSetter set) =>
                SvSelectField<String>(
                  label: 'Branch',
                  hint: 'Choose a branch',
                  value: value,
                  options: const <(String, String)>[
                    ('k', 'Kondapur'),
                    ('m', 'Miyapur'),
                  ],
                  onChanged: (String v) => set(() => value = v),
                ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Branch, Choose a branch'), findsOneWidget);
      await t.tap(find.text('Choose a branch'));
      await t.pumpAndSettle();
      await t.tap(find.text('Miyapur'));
      await t.pumpAndSettle();
      expect(value, 'm');
      expect(find.bySemanticsLabel('Branch, Miyapur'), findsOneWidget);
      h.dispose();
    });

    testWidgets('select without onChanged is disabled', (WidgetTester t) async {
      await t.pumpWidget(
        host(
          const SvSelectField<String>(
            label: 'Branch',
            value: null,
            options: <(String, String)>[('k', 'Kondapur')],
            onChanged: null,
          ),
        ),
      );
      await t.tap(find.byType(InkWell));
      await t.pumpAndSettle();
      expect(find.text('Kondapur'), findsNothing);
    });

    testWidgets('date: shows the chosen day and opens the picker', (
      WidgetTester t,
    ) async {
      DateTime? picked;
      await t.pumpWidget(
        host(
          SvDateField(
            label: 'Date',
            value: DateTime(2026, 11, 28),
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            onChanged: (DateTime d) => picked = d,
          ),
        ),
      );
      expect(find.text('Sat, 28 Nov 2026'), findsOneWidget);
      await t.tap(find.text('Sat, 28 Nov 2026'));
      await t.pumpAndSettle();
      await t.tap(find.text('30'));
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(picked, DateTime(2026, 11, 30));
    });

    testWidgets('toast: a new one replaces the one on screen', (
      WidgetTester t,
    ) async {
      late BuildContext ctx;
      await t.pumpWidget(
        host(
          Builder(
            builder: (BuildContext c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final void Function(String) toast = svToaster(ctx);
      toast('Attendance saved.');
      await t.pump();
      showSvToast(ctx, 'Observation saved.');
      await t.pump();
      expect(find.text('Attendance saved.'), findsNothing);
      expect(find.text('Observation saved.'), findsOneWidget);
      await t.pump(const Duration(seconds: 4));
      expect(find.text('Observation saved.'), findsNothing);
    });

    testWidgets('offline banner: M06 text, announced', (WidgetTester t) async {
      final SemanticsHandle h = t.ensureSemantics();
      await t.pumpWidget(host(const SvOfflineBanner()));
      expect(find.text(SvOfflineBanner.text), findsOneWidget);
      expect(
        t.getSemantics(find.byType(SvOfflineBanner)),
        isSemantics(isLiveRegion: true, label: SvOfflineBanner.text),
      );
      h.dispose();
    });
  });
}
