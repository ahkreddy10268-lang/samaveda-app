import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/events/events_data.dart' show waitlistHoldHours;
import '../design_system.dart';

/// Dev-only review screen for the design system. Not linked from
/// production navigation; open it from a debug menu or a test.
/// Light and Dark. Content is sample copy, not academy data.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SaMaVeDa design system',
      debugShowCheckedModeBanner: false,
      theme: SvTheme.light(),
      darkTheme: SvTheme.dark(),
      themeMode: _mode,
      home: GalleryHome(
        mode: _mode,
        onMode: (ThemeMode m) => setState(() => _mode = m),
      ),
    );
  }
}

class GalleryHome extends StatefulWidget {
  const GalleryHome({super.key, required this.mode, required this.onMode});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onMode;

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  static const List<(String, List<SvNavDestination>)> _roles =
      <(String, List<SvNavDestination>)>[
        ('Parent', SvTabs.parent),
        ('Student', SvTabs.student),
        ('Teacher', SvTabs.teacher),
        ('Admin', SvTabs.admin),
      ];

  int _role = 0;
  int _tab = 0;
  int _segment = 0;
  int _slot = 0;
  String? _branch;
  DateTime? _date;
  bool _reminders = true;
  bool _task = false;

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final SvColors c = SvColors.of(context);
    final int modeIndex = switch (widget.mode) {
      ThemeMode.system => 0,
      ThemeMode.light => 1,
      ThemeMode.dark => 2,
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SvTheme.systemBars(b),
      child: Scaffold(
        appBar: const SvAppBar(title: 'Design system'),
        bottomNavigationBar: SvBottomNav(
          destinations: _roles[_role].$2,
          currentIndex: _tab.clamp(0, _roles[_role].$2.length - 1),
          onSelect: (int i) => setState(() => _tab = i),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            const SvScreenTitle(
              'Step 1 · Foundations',
              subtitle: 'Tokens, type, icons and components from Figma. Sample copy only.',
            ),
            _gap,
            SvSegmented(
              options: const <String>['System', 'Light', 'Dark'],
              selected: modeIndex,
              onChanged: (int i) => widget.onMode(
                <ThemeMode>[
                  ThemeMode.system,
                  ThemeMode.light,
                  ThemeMode.dark,
                ][i],
              ),
            ),
            _section('Colour'),
            _Swatches(c),
            _section('Type'),
            ..._typeSamples(c),
            _section('Icons'),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                for (final SvIcon i in SvIcon.values)
                  Tooltip(
                    message: i.name,
                    child: SvIconView(
                      i,
                      color: c.primary,
                      semanticLabel: i.name,
                    ),
                  ),
              ],
            ),
            _section('Buttons'),
            SvPill(label: 'Save changes', onPressed: () {}),
            _gap8,
            SvPill(
              label: 'Continue',
              style: SvPillStyle.outlined,
              onPressed: () {},
            ),
            _gap8,
            SvPill(
              label: 'Book a Free Demo Class',
              style: SvPillStyle.gold,
              onPressed: () {},
            ),
            _gap8,
            const SvPill(label: 'Unavailable', onPressed: null),
            _gap8,
            SvPill(
              label: 'Add a practice log',
              icon: Icons.add,
              onPressed: () {},
            ),
            _gap8,
            SvPill(
              label: 'Delete recording',
              style: SvPillStyle.outlined,
              destructive: true,
              onPressed: () {},
            ),
            _section('Hero and cards'),
            SvHeroCard(
              eyebrow: 'Next step',
              title: 'Choose a demo slot',
              body: 'Pick a time that suits you. It takes a minute.',
              actionLabel: 'Choose a slot',
              onAction: () {},
            ),
            _gap,
            Row(
              children: const <Widget>[
                Expanded(
                  child: SvStatTile(value: '12', label: 'Classes attended'),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: SvStatTile(value: '3', label: 'Practice days'),
                ),
              ],
            ),
            _gap,
            const SvPendingCard(
              feature: 'Practice log',
              purpose: 'Record practice and share it with your Vocal teacher.',
              opensWhen: 'Opens when your first class is done',
            ),
            _section('Rows'),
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
            _gap8,
            SvNavRow(
              title: 'Attendance',
              subtitle: 'This month at a glance',
              icon: SvIcon.attendance,
              onTap: () {},
            ),
            const SvInfoRow(label: 'Branch', value: 'Gachibowli'),
            const SvInfoRow(
              label: 'Note',
              value: 'Bring the violin tuned; class starts five minutes early this week.',
            ),
            const SvGrowthRow(title: 'Shruti', status: 'No observations yet'),
            _gap,
            SvToggleRow(
              title: 'Class reminders',
              helper: 'An hour before each class',
              value: _reminders,
              onChanged: (bool v) => setState(() => _reminders = v),
            ),
            _gap8,
            for (int i = 0; i < 2; i++) ...<Widget>[
              SvSlotOption(
                time: i == 0
                    ? 'Sat 14 Dec · 10:00 – 10:45 am'
                    : 'Sun 15 Dec · 4:00 – 4:45 pm',
                meta: 'Nallagandla · Keyboard',
                selected: _slot == i,
                onTap: () => setState(() => _slot = i),
              ),
              _gap8,
            ],
            SvChecklistItem(
              title: 'Add your child',
              helper: 'So we can suggest the right batch',
              done: _task,
              onTap: () => setState(() => _task = !_task),
            ),
            _section('Status'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SvChipTone t in SvChipTone.values)
                  SvChip(
                    label: t.name[0].toUpperCase() + t.name.substring(1),
                    tone: t,
                  ),
              ],
            ),
            _gap,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final (int i, SvDayState s) in SvDayState.values.indexed)
                  SvCalendarDay(day: 10 + i, state: s),
              ],
            ),
            _gap,
            const SvMessageBubble(
              text: 'Please practise the second varisai twice today.',
              meta: '10:42 am',
              fromMe: false,
              sender: 'Your Vocal teacher',
            ),
            _gap8,
            const SvMessageBubble(
              text: 'Done, recording attached.',
              meta: '6:15 pm',
              fromMe: true,
            ),
            _gap,
            const SvOfflineBanner(),
            _section('Fields'),
            const SvField(
              label: 'Child’s name',
              helper: 'As on the school record',
            ),
            const SvField(
              label: 'Phone number',
              error: 'Enter a 10-digit number',
            ),
            const SvField(label: 'Branch', enabled: false),
            const SvField(label: 'Search', hint: 'Search your students'),
            SvSelectField<String>(
              label: 'Branch',
              hint: 'Choose a branch',
              value: _branch,
              options: const <(String, String)>[
                ('gachibowli', 'Gachibowli'),
                ('kondapur', 'Kondapur'),
                ('miyapur', 'Miyapur'),
              ],
              onChanged: (String v) => setState(() => _branch = v),
            ),
            SvDateField(
              label: 'Date',
              hint: 'Choose a date',
              value: _date,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              onChanged: (DateTime d) => setState(() => _date = d),
            ),
            _section('Overlays'),
            SvPill(
              label: 'Open dialog',
              style: SvPillStyle.outlined,
              onPressed: () => showSvDialog(
                context,
                title: 'Sign out?',
                message: 'You will need your phone number to sign in again.',
                actionLabel: 'Sign out',
              ),
            ),
            _gap8,
            SvPill(
              label: 'Open destructive dialog',
              style: SvPillStyle.outlined,
              onPressed: () => showSvDialog(
                context,
                title: 'Remove this slot?',
                message: 'Families who chose it will be asked to pick another.',
                actionLabel: 'Remove',
                destructive: true,
              ),
            ),
            _gap8,
            SvPill(
              label: 'Open sheet',
              style: SvPillStyle.outlined,
              onPressed: () => showSvSheet<void>(
                context,
                label: 'Offer place',
                child: Builder(
                  builder: (BuildContext ctx) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Offer place',
                        style: SvType.cardTitle.copyWith(color: c.primary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The family has $waitlistHoldHours hours to accept before the offer moves on.',
                        style: SvType.support.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SvPill(
                        label: 'Send offer',
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _gap8,
            SvPill(
              label: 'Show toast',
              style: SvPillStyle.outlined,
              onPressed: () => showSvToast(context, 'Saved'),
            ),
            _gap8,
            SvPill(
              label: 'Push a screen',
              style: SvPillStyle.outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const _PushedScreen()),
              ),
            ),
            _section('States'),
            const SvSkeleton(blocks: 2),
            _gap,
            SvEmptyState(
              icon: SvIcon.offline,
              title: 'You’re offline',
              message: 'Showing what was saved at 9:40 am. Changes need a connection.',
              actionLabel: 'Try again',
              onAction: () {},
            ),
            _gap8,
            SvEmptyState(
              iconData: Icons.person_outline,
              title: 'No students yet',
              message: 'Students appear when the academy assigns them.',
              actionLabel: 'Contact the academy',
              onAction: () {},
              secondaryLabel: 'Plan lessons',
              onSecondary: () {},
            ),
            _section('Tab bars'),
            SvSegmented(
              options: const <String>['Parent', 'Student', 'Teacher'],
              selected: _segment,
              onChanged: (int i) => setState(() {
                _segment = i;
                _role = i;
                _tab = 0;
              }),
            ),
            _gap8,
            SvPill(
              label: 'Show Admin tabs',
              style: SvPillStyle.outlined,
              onPressed: () => setState(() {
                _role = 3;
                _tab = 0;
              }),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _typeSamples(SvColors c) => <Widget>[
    for (final (String n, TextStyle s, Color col)
        in <(String, TextStyle, Color)>[
          ('Display 32', SvType.display, c.primary),
          ('Screen title 30', SvType.screenTitle, c.primary),
          ('H1 28', SvType.h1, c.primary),
          ('H2 24', SvType.h2, c.primary),
          ('H3 20', SvType.h3, c.primary),
          ('Body Large 16', SvType.bodyLarge, c.textPrimary),
          ('Body 14', SvType.body, c.textPrimary),
          ('Body Bold 14', SvType.bodyBold, c.textPrimary),
          ('Stat Number 22', SvType.statNumber, c.primary),
          ('Button 14', SvType.button, c.textPrimary),
          ('Caption 12', SvType.caption, c.textSecondaryAa),
          ('OVERLINE 11', SvType.overline, c.textSecondaryAa),
        ])
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(n, style: s.copyWith(color: col)),
      ),
  ];

  static const Widget _gap = SizedBox(height: 16);
  static const Widget _gap8 = SizedBox(height: 8);

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 12),
    child: SvSectionHeader(title: t),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches(this.c);

  final SvColors c;

  @override
  Widget build(BuildContext context) {
    final List<(String, Color)> roles = <(String, Color)>[
      ('primary', c.primary),
      ('brand-fill', c.brandFill),
      ('on-brand', c.onBrand),
      ('accent', c.accent),
      ('gold-700', c.gold700),
      ('gold-300', c.gold300),
      ('background', c.background),
      ('surface', c.surface),
      ('white', c.white),
      ('text-primary', c.textPrimary),
      ('text-sec-aa', c.textSecondaryAa),
      ('text-secondary', c.textSecondary),
      ('success-aa', c.successAa),
      ('error-aa', c.errorAa),
      ('info', c.info),
      ('divider', c.divider),
      ('neutral-300', c.neutral300),
      ('icon-inactive', c.iconInactive),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.6,
      children: <Widget>[
        for (final (String n, Color col) in roles)
          Container(
            padding: const EdgeInsets.all(8),
            alignment: Alignment.bottomLeft,
            decoration: BoxDecoration(
              color: col,
              borderRadius: BorderRadius.circular(SvRadius.lg),
              border: Border.all(color: c.divider),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: BorderRadius.circular(SvRadius.sm),
              ),
              child: Text(
                n,
                style: SvType.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ),
      ],
    );
  }
}

class _PushedScreen extends StatelessWidget {
  const _PushedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SvAppBar(title: 'Recital detail', actionLabel: 'Edit'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const <Widget>[
          SvInfoRow(label: 'Branch', value: 'Miyapur'),
          SvInfoRow(label: 'Performers', value: '8'),
          SvNote(
            label: 'Dress code',
            value: 'Traditional; arrive 30 minutes before the start.',
          ),
        ],
      ),
    );
  }
}
