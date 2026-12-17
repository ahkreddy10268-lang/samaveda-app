import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

/// Music Finder — Google Stitch G15 (introduction), G16 (interests),
/// G17 (who is learning) and G18 (experience, then the recommendation).
///
/// Optional and local: nothing is stored or sent. The recommendation only
/// points at the academy's three courses; the academy advises the rest.
class MusicFinderScreen extends StatefulWidget {
  const MusicFinderScreen({
    super.key,
    required this.onExploreCourses,
    required this.onBookDemo,
  });

  /// Leaves the finder for the Course Directory.
  final VoidCallback onExploreCourses;

  /// Leaves the finder for the free-demo request.
  final VoidCallback onBookDemo;

  @override
  State<MusicFinderScreen> createState() => _MusicFinderScreenState();
}

/// One selectable option: icon, title, body.
typedef _Option = (IconData, String, String);

class _MusicFinderScreenState extends State<MusicFinderScreen> {
  static const List<_Option> _interests = <_Option>[
    (
      Icons.mic_none_outlined,
      'Vocal Music',
      'Explore classical singing traditions, melody, and breath.',
    ),
    (
      Icons.music_note_outlined,
      'Instrumental Music',
      'Discover strings and melodic classical instruments.',
    ),
    (
      Icons.graphic_eq,
      'Rhythm and Percussion',
      'Explore tala, tempo, and classical percussion accompaniment.',
    ),
    (
      Icons.explore_outlined,
      'Exploring Indian Classical Music',
      'Open to discovering where to begin across traditions.',
    ),
  ];

  static const List<_Option> _learners = <_Option>[
    (
      Icons.person_outline,
      'Myself',
      'I’m exploring music learning for myself.',
    ),
    (
      Icons.family_restroom_outlined,
      'My Child',
      'I’m exploring music learning for my child.',
    ),
    (
      Icons.person_add_alt_outlined,
      'Someone Else',
      'I’m exploring learning options for another person.',
    ),
  ];

  static const List<_Option> _levels = <_Option>[
    (
      Icons.eco_outlined,
      'I’m a Beginner',
      'I’m new to learning music or would like to start with the basics.',
    ),
    (
      Icons.music_note_outlined,
      'I Have Some Experience',
      'I’ve attended classes, practised or explored music before.',
    ),
    (
      Icons.auto_stories_outlined,
      'I’ve Been Learning for a While',
      'I have previous learning experience and would like to continue '
          'developing.',
    ),
  ];

  /// 0 intro (G15), 1 interests (G16), 2 learner (G17), 3 experience (G18),
  /// 4 recommendation (G18 result).
  int _step = 0;
  final Set<int> _picked = <int>{};
  int? _learner;
  int? _level;

  void _go(int step) => setState(() => _step = step);

  void _back() =>
      _step == 0 ? Navigator.of(context).maybePop() : _go(_step - 1);

  void _close() => Navigator.of(context).maybePop();

  void _restart() => setState(() {
    _step = 1;
    _picked.clear();
    _learner = null;
    _level = null;
  });

  /// Courses to explore first, from the chosen interests. Rhythm and the
  /// open choice have no single course, so they suggest all three.
  List<String> get _courses {
    final Set<String> out = <String>{
      if (_picked.contains(0)) 'Vocal',
      if (_picked.contains(1)) ...<String>['Violin', 'Keyboard'],
    };
    return out.isEmpty || _picked.contains(2) || _picked.contains(3)
        ? <String>['Vocal', 'Violin', 'Keyboard']
        : out.toList();
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final (
      Widget body,
      String? cta,
      VoidCallback? onCta,
      String? note,
    ) = switch (_step) {
      0 => (
        _intro(c),
        'Start My Finder',
        () => _go(1),
        'You can explore courses directly at any time.',
      ),
      1 => (
        _choose(
          c,
          eyebrow: 'Music Finder · Proposed Categories',
          title: 'What Are You Interested In?',
          lead:
              'Choose the musical interests you would like to explore. '
              'You can select more than one.',
          options: _interests,
          selected: (int i) => _picked.contains(i),
          onTap: (int i) => setState(
            () => _picked.contains(i) ? _picked.remove(i) : _picked.add(i),
          ),
          multi: true,
        ),
        'Continue',
        _picked.isEmpty ? null : () => _go(2),
        'You can change your direction as you explore the academy.',
      ),
      2 => (
        _choose(
          c,
          eyebrow: 'Music Finder',
          title: 'Who Is Learning?',
          lead:
              'Let’s understand who you’re exploring music learning for. '
              'Choose one option.',
          options: _learners,
          selected: (int i) => _learner == i,
          onTap: (int i) => setState(() => _learner = i),
        ),
        'Continue',
        _learner == null ? null : () => _go(3),
        'You can explore courses directly at any time.',
      ),
      3 => (
        _choose(
          c,
          eyebrow: 'Music Finder',
          title: 'What Is Your Musical Experience?',
          lead:
              'Every musical journey begins somewhere. Tell us a little '
              'about your experience.',
          hint: 'No previous experience is needed.',
          options: _levels,
          selected: (int i) => _level == i,
          onTap: (int i) => setState(() => _level = i),
        ),
        'See My Learning Direction',
        _level == null ? null : () => _go(4),
        null,
      ),
      _ => (_result(c), null, null, null),
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: c.background,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              _Header(
                onBack: _back,
                action: _step == 0 ? 'Maybe Later' : 'Skip Finder',
                onAction: _close,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : SvMotion.standard.medium,
                  switchInCurve: SvMotion.emphasized,
                  transitionBuilder: (Widget child, Animation<double> a) =>
                      FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                  child: SingleChildScrollView(
                    key: ValueKey<int>(_step),
                    padding: const EdgeInsets.fromLTRB(
                      SvSpace.screen,
                      SvSpace.s8,
                      SvSpace.screen,
                      SvSpace.s24,
                    ),
                    child: body,
                  ),
                ),
              ),
              if (cta != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.screen,
                    SvSpace.s8,
                    SvSpace.screen,
                    SvSpace.s16,
                  ),
                  child: Column(
                    children: <Widget>[
                      SvPill(
                        label: cta,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: onCta,
                      ),
                      if (_step == 0)
                        SvTextAction(
                          label: 'Explore Courses',
                          onPressed: widget.onExploreCourses,
                        ),
                      if (_step == 3)
                        SvTextAction(label: 'Skip Finder', onPressed: _close),
                      if (note != null) ...<Widget>[
                        const SizedBox(height: SvSpace.s4),
                        Text(
                          note,
                          textAlign: TextAlign.center,
                          style: SvType.caption.copyWith(
                            color: c.textSecondaryAa,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _intro(SvColors c) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(SvRadius.xl),
        child: AspectRatio(
          aspectRatio: 2,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                'assets/stitch/finder_intro.jpg',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              Positioned(
                left: SvSpace.s16,
                bottom: SvSpace.s16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SvSpace.s12,
                    vertical: SvSpace.s4,
                  ),
                  decoration: ShapeDecoration(
                    color: c.white,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'MUSIC FINDER · OPTIONAL',
                    style: SvType.overline.copyWith(color: c.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: SvSpace.s24),
      Semantics(
        header: true,
        child: Text(
          'Let’s Find Your Musical Path',
          style: SvType.h1.copyWith(color: c.textPrimary),
        ),
      ),
      const SizedBox(height: SvSpace.s8),
      Text(
        'Not sure where to begin? Tell us a little about your interests and '
        'we’ll help you explore possible learning directions.',
        style: SvType.body.copyWith(color: c.textSecondaryAa),
      ),
      const SizedBox(height: SvSpace.s16),
      for (final _Option o in const <_Option>[
        (
          Icons.music_note_outlined,
          'Share Your Interests',
          'Tell us what kind of music interests you.',
        ),
        (
          Icons.tune,
          'Explore Your Preferences',
          'Answer a few simple questions about your learning preferences.',
        ),
        (
          Icons.explore_outlined,
          'Discover Possible Paths',
          'Explore options that may be a good starting point.',
        ),
      ]) ...<Widget>[
        _OptionCard(option: o),
        const SizedBox(height: SvSpace.s12),
      ],
    ],
  );

  Widget _choose(
    SvColors c, {
    required String eyebrow,
    required String title,
    required String lead,
    required List<_Option> options,
    required bool Function(int) selected,
    required ValueChanged<int> onTap,
    String? hint,
    bool multi = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        eyebrow.toUpperCase(),
        style: SvType.overline.copyWith(color: c.accent, letterSpacing: 1.2),
      ),
      const SizedBox(height: SvSpace.s4),
      Semantics(
        header: true,
        child: Text(title, style: SvType.h1.copyWith(color: c.textPrimary)),
      ),
      const SizedBox(height: SvSpace.s8),
      Text(lead, style: SvType.body.copyWith(color: c.textSecondaryAa)),
      if (hint != null) ...<Widget>[
        const SizedBox(height: SvSpace.s8),
        Row(
          children: <Widget>[
            Icon(Icons.spa_outlined, size: 16, color: c.gold700),
            const SizedBox(width: SvSpace.s4),
            Expanded(
              child: Text(
                hint,
                style: SvType.caption.copyWith(color: c.gold700),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: SvSpace.s16),
      for (int i = 0; i < options.length; i++) ...<Widget>[
        _OptionCard(
          option: options[i],
          selected: selected(i),
          multi: multi,
          onTap: () => onTap(i),
        ),
        const SizedBox(height: SvSpace.s12),
      ],
    ],
  );

  Widget _result(SvColors c) {
    String names(Iterable<int> ids, List<_Option> from) => ids.isEmpty
        ? 'Not specified'
        : ids.map((int i) => from[i].$2).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'MUSIC FINDER · RECOMMENDATION',
          style: SvType.overline.copyWith(color: c.accent, letterSpacing: 1.2),
        ),
        const SizedBox(height: SvSpace.s4),
        Semantics(
          header: true,
          child: Text(
            'A Starting Point for Your Journey',
            style: SvType.h1.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Based on what you’ve shared, here’s a possible direction to '
          'explore.',
          style: SvType.body.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s16),
        SvBlushCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (String k, String v) in <(String, String)>[
                (
                  'Selected Interests',
                  names(_picked.toList()..sort(), _interests),
                ),
                ('Learning For', names(<int>[?_learner], _learners)),
                ('Experience', names(<int>[?_level], _levels)),
              ]) ...<Widget>[
                Text(
                  k.toUpperCase(),
                  style: SvType.overline.copyWith(color: c.textSecondaryAa),
                ),
                const SizedBox(height: SvSpace.s4),
                Text(v, style: SvType.title.copyWith(color: c.textPrimary)),
                const SizedBox(height: SvSpace.s12),
              ],
              Divider(color: c.divider, height: SvSpace.s16),
              Text(
                'Explore courses related to your selected interests.',
                style: SvType.body.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SvSpace.s8),
              Wrap(
                spacing: SvSpace.s8,
                runSpacing: SvSpace.s8,
                children: <Widget>[
                  for (final String course in _courses)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s12,
                        vertical: SvSpace.s4,
                      ),
                      decoration: ShapeDecoration(
                        color: c.surface,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        course,
                        style: SvType.bodyBold.copyWith(color: c.primary),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Text(
          'This is a starting point to help you explore. The academy can help '
          'you understand suitable learning options.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s24),
        SvPill(
          label: 'Explore Courses',
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: widget.onExploreCourses,
        ),
        const SizedBox(height: SvSpace.s12),
        SvPill(
          label: 'Request a Free Demo',
          style: SvPillStyle.outlined,
          onPressed: widget.onBookDemo,
        ),
        const SizedBox(height: SvSpace.s4),
        Center(
          child: SvTextAction(label: 'Start Over', onPressed: _restart),
        ),
      ],
    );
  }
}

/// Stitch finder bar: back circle, wordmark, Maybe Later / Skip Finder.
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.action,
    required this.onAction,
  });

  final VoidCallback onBack;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SvSpace.s12),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            style: IconButton.styleFrom(
              backgroundColor: c.white,
              side: BorderSide(color: c.divider),
            ),
            icon: Icon(Icons.arrow_back_rounded, size: 18, color: c.primary),
          ),
          const SizedBox(width: SvSpace.s8),
          Expanded(
            child: ExcludeSemantics(
              child: Text(
                'SaMaVeDa',
                overflow: TextOverflow.ellipsis,
                style: SvType.h3.copyWith(color: c.primary, letterSpacing: 1),
              ),
            ),
          ),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: SvTextAction(
                label: action,
                onPressed: onAction,
                style: SvType.buttonSmall.copyWith(color: c.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch option card: icon tile, title, body and a round check.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    this.selected,
    this.multi = false,
    this.onTap,
  });

  final _Option option;

  /// Null for the G15 info cards (no check).
  final bool? selected;
  final bool multi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool? on = selected;
    final BorderRadius r = BorderRadius.circular(SvRadius.xl);
    final Widget card = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : SvMotion.standard.normal,
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: r,
        border: Border.all(
          color: on == true ? c.primary : c.divider,
          width: on == true ? 2 : 1,
        ),
        boxShadow: SvShadow.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: onTap == null
              ? null
              : () {
                  SvHaptics.select();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Row(
              children: <Widget>[
                SvIconTile(option.$1),
                const SizedBox(width: SvSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        option.$2,
                        style: SvType.title.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        option.$3,
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                    ],
                  ),
                ),
                if (on != null) ...<Widget>[
                  const SizedBox(width: SvSpace.s12),
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : SvMotion.standard.normal,
                    width: SvSpace.s24,
                    height: SvSpace.s24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? c.brandFill : c.white,
                      border: Border.all(
                        color: on ? c.brandFill : c.divider,
                        width: 1.5,
                      ),
                    ),
                    child: on
                        ? Icon(Icons.check, size: 16, color: c.onBrand)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (on == null) return card;
    return Semantics(
      button: true,
      checked: multi ? on : null,
      selected: multi ? null : on,
      inMutuallyExclusiveGroup: !multi,
      label: '${option.$2}. ${option.$3}',
      excludeSemantics: true,
      child: card,
    );
  }
}
