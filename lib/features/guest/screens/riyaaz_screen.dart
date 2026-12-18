import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

/// Riyaaz preview — Google Stitch G19 (introduction), G20 (Shruti explorer)
/// and G21 (Tala explorer).
///
/// Visual only, as Stitch states: no audio plays. The Shruti control only
/// changes its status line; the Tala markers only move the highlight.
class RiyaazScreen extends StatefulWidget {
  const RiyaazScreen({
    super.key,
    required this.onExploreCourses,
    required this.onGuestHome,
  });

  final VoidCallback onExploreCourses;
  final VoidCallback onGuestHome;

  @override
  State<RiyaazScreen> createState() => _RiyaazScreenState();
}

enum _Shruti { ready, playing, paused, unavailable }

class _RiyaazScreenState extends State<RiyaazScreen> {
  static const List<String> _notes = <String>[
    'Sa (C)',
    'Ri (D)',
    'Ga (E)',
    'Ma (F)',
    'Pa (G)',
  ];

  static const List<(String, String)> _beats = <(String, String)>[
    (
      'Beat 1 — Cycle Start',
      'The opening beat anchors the beginning of each repeating cycle.',
    ),
    (
      'Beat 2 — Continuing Pulse',
      'Rhythm moves forward step by step at a steady, even pace.',
    ),
    (
      'Beat 3 — Mid-Cycle',
      'Listeners notice the balance between the first half and the return.',
    ),
    (
      'Beat 4 — Returning Home',
      'The final beat prepares the cycle to begin again at Beat 1.',
    ),
  ];

  /// 0 introduction (G19), 1 Shruti (G20), 2 Tala (G21).
  int _step = 0;
  int _note = 0;
  _Shruti _shruti = _Shruti.ready;
  int _beat = 0;

  /// Runs the visual Tala cycle; null when stopped.
  Timer? _cycle;

  void _stopCycle() {
    _cycle?.cancel();
    _cycle = null;
  }

  void _toggleCycle() => setState(() {
    if (_cycle != null) return _stopCycle();
    _cycle = Timer.periodic(SvMotion.talaBeat, (_) {
      final int next = (_beat + 1) % _beats.length;
      // Sam (beat 1) gets the firmer tick.
      next == 0 ? SvHaptics.medium() : SvHaptics.light();
      setState(() => _beat = next);
    });
  });

  @override
  void dispose() {
    _stopCycle();
    super.dispose();
  }

  void _go(int step) => setState(() {
    _stopCycle();
    _step = step;
  });

  void _back() => _step == 0 ? Navigator.of(context).maybePop() : _go(0);

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Widget body = switch (_step) {
      0 => _intro(c),
      1 => _shrutiPage(c),
      _ => _talaPage(c),
    };
    final (String cta, VoidCallback onCta) = switch (_step) {
      0 => ('Start with Shruti', () => _go(1)),
      1 => ('Explore Tala Next', () => _go(2)),
      _ => ('Explore Courses', widget.onExploreCourses),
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
              _Header(onBack: _back),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : SvMotion.standard.medium,
                  switchInCurve: SvMotion.emphasized,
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
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        if (_step == 0)
                          SvTextAction(
                            label: 'Explore Tala',
                            onPressed: () => _go(2),
                          )
                        else
                          SvTextAction(
                            label: 'Back to Riyaaz',
                            onPressed: () => _go(0),
                          ),
                        if (_step == 2)
                          SvTextAction(
                            label: 'Visit Guest Home',
                            onPressed: widget.onGuestHome,
                            style: SvType.label.copyWith(color: c.textPrimary),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(SvColors c, String overline, String title, String lead) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (overline.isNotEmpty) ...<Widget>[
            Text(overline, style: SvType.overline.copyWith(color: c.accent)),
            const SizedBox(height: SvSpace.s8),
          ],
          Semantics(
            header: true,
            child: Text(title, style: SvType.h1.copyWith(color: c.textPrimary)),
          ),
          const SizedBox(height: SvSpace.s8),
          Text(lead, style: SvType.body.copyWith(color: c.textSecondaryAa)),
          const SizedBox(height: SvSpace.s20),
        ],
      );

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
                'assets/stitch/riyaaz_intro.jpg',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.transparent,
                      c.brandFill.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: SvSpace.s16,
                bottom: SvSpace.s16,
                child: _Tag('FREE GUEST PREVIEW', fill: c.white),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: SvSpace.s24),
      _title(
        c,
        '',
        'Make Time for Riyaaz',
        'Discover the joy of musical practice through a short introduction '
            'to pitch and rhythm.',
      ),
      const _Card(
        title: 'A Small Step in Your Musical Practice',
        body:
            'Riyaaz is the practice that helps musicians develop familiarity, '
            'listening and consistency over time.',
      ),
      const SizedBox(height: SvSpace.s12),
      SvNavRow(
        title: 'Explore Shruti',
        subtitle:
            'Begin discovering pitch through a simple listening '
            'experience.',
        iconData: Icons.graphic_eq,
        onTap: () => _go(1),
      ),
      const SizedBox(height: SvSpace.s12),
      SvNavRow(
        title: 'Explore Tala',
        subtitle:
            'Discover rhythm through a simple introduction to beats '
            'and cycles.',
        iconData: Icons.equalizer,
        onTap: () => _go(2),
      ),
      const SizedBox(height: SvSpace.s12),
      const _Note(
        icon: Icons.info_outline,
        title: 'Free Guest Preview',
        body: 'Explore a short introduction without creating an account.',
      ),
    ],
  );

  Widget _shrutiPage(SvColors c) {
    final String note = _notes[_note];
    final (String status, String detail) = switch (_shruti) {
      _Shruti.ready => (
        'Simulated Preview Ready · $note',
        'Visual rhythm & pitch preview only — studio audio files are not '
            'included in this prototype.',
      ),
      _Shruti.playing => (
        'Playing (Simulated) · $note',
        'Visual preview active — no real audio is played in this prototype.',
      ),
      _Shruti.paused => (
        'Paused · $note',
        'Tap Play to resume or Restart to begin from the start.',
      ),
      _Shruti.unavailable => (
        'Audio preview not yet available',
        'The listening experience will be available when the studio audio '
            'is added.',
      ),
    };
    final bool off = _shruti == _Shruti.unavailable;
    final bool playing = _shruti == _Shruti.playing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _title(
          c,
          'SHRUTI EXPLORER',
          'Explore Shruti',
          'Begin listening to pitch and discover how musical notes relate to '
              'one another.',
        ),
        const _Card(
          title: 'What Is Shruti?',
          body:
              'Shruti is associated with pitch and the fine distinctions '
              'heard in Indian classical music. Listening carefully is an '
              'important part of exploring it.',
        ),
        const SizedBox(height: SvSpace.s16),
        _Panel(
          children: <Widget>[
            Text(
              'LISTEN AND EXPLORE',
              textAlign: TextAlign.center,
              style: SvType.overline.copyWith(color: c.accent),
            ),
            const SizedBox(height: SvSpace.s12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: SvSpace.s8,
              runSpacing: SvSpace.s8,
              children: <Widget>[
                for (int i = 0; i < _notes.length; i++)
                  _Choice(
                    label: _notes[i],
                    selected: i == _note,
                    onTap: () => setState(() {
                      _note = i;
                      if (!off) _shruti = _Shruti.ready;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: SvSpace.s24),
            Center(
              child: _Breathing(
                active: playing,
                child: Container(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.iconTile.withValues(alpha: 0.5),
                  ),
                  child: Container(
                    width: 112,
                    height: 112,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.iconTile,
                    ),
                    child: Semantics(
                      button: true,
                      enabled: !off,
                      label: playing ? 'Pause preview' : 'Play preview',
                      excludeSemantics: true,
                      child: Material(
                        color: off ? c.neutral300 : c.brandFill,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: off
                              ? null
                              : () {
                                  SvHaptics.select();
                                  setState(
                                    () => _shruti = playing
                                        ? _Shruti.paused
                                        : _Shruti.playing,
                                  );
                                },
                          child: SizedBox(
                            width: 80,
                            height: 80,
                            child: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_outlined,
                              size: 36,
                              color: c.onBrand,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s20),
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: SvType.title.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s4),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: SvSpace.s8,
              runSpacing: SvSpace.s8,
              children: <Widget>[
                _Choice(
                  label: 'Restart',
                  icon: Icons.replay,
                  onTap: off
                      ? null
                      : () => setState(() => _shruti = _Shruti.ready),
                ),
                _Choice(
                  label: off ? 'Restore Preview' : 'Unavailable State',
                  icon: Icons.volume_off_outlined,
                  onTap: () => setState(
                    () => _shruti = off ? _Shruti.ready : _Shruti.unavailable,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        const _Note(
          icon: Icons.hearing,
          title: 'Take a moment to listen',
          body: 'Focus on the sound and notice how pitch feels and changes.',
        ),
      ],
    );
  }

  Widget _talaPage(SvColors c) {
    final (String beatTitle, String beatNote) = _beats[_beat];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _title(
          c,
          'TALA EXPLORER',
          'Explore Tala',
          'Discover rhythm through the idea of beats and repeating cycles.',
        ),
        const _Card(
          title: 'What Is Tala?',
          body:
              'Tala is a rhythmic framework in Indian classical music. It '
              'helps organise beats into recurring cycles.',
        ),
        const SizedBox(height: SvSpace.s16),
        _Panel(
          children: <Widget>[
            Text(
              'ILLUSTRATIVE RHYTHM CYCLE · VISUAL ONLY',
              textAlign: TextAlign.center,
              style: SvType.overline.copyWith(color: c.accent),
            ),
            const SizedBox(height: SvSpace.s4),
            Text(
              'Tap a beat marker to follow how a cycle moves and returns.',
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s8),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(SvRadius.lg),
                border: Border.all(color: c.divider),
              ),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _beats.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: SvSpace.s8),
                    Expanded(
                      child: _Beat(
                        n: i + 1,
                        on: i == _beat,
                        label: _beats[i].$1,
                        onTap: () {
                          SvHaptics.select();
                          setState(() {
                            _stopCycle();
                            _beat = i;
                          });
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Center(
              child: _Choice(
                label: _cycle == null ? 'Play Cycle' : 'Pause Cycle',
                icon: _cycle == null
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                onTap: _toggleCycle,
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(SvSpace.s16),
                decoration: BoxDecoration(
                  color: c.white,
                  borderRadius: BorderRadius.circular(SvRadius.lg),
                  border: Border.all(color: c.divider),
                ),
                child: AnimatedSwitcher(
                  duration: SvMotion.of(context).normal,
                  child: Column(
                    key: ValueKey<int>(_beat),
                    children: <Widget>[
                      Text(
                        beatTitle,
                        textAlign: TextAlign.center,
                        style: SvType.title.copyWith(color: c.primary),
                      ),
                      const SizedBox(height: SvSpace.s4),
                      Text(
                        beatNote,
                        textAlign: TextAlign.center,
                        style: SvType.caption.copyWith(
                          color: c.textSecondaryAa,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            Text(
              'Visual-only preview — audio playback is not active here.',
              textAlign: TextAlign.center,
              style: SvType.caption.copyWith(color: c.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        const _Note(
          icon: Icons.equalizer,
          title: 'Follow the Rhythm',
          body: 'Notice how the beats move through a repeating cycle.',
        ),
      ],
    );
  }
}

/// Stitch Riyaaz bar: back circle, logo, "Riyaaz Preview" tag.
class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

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
          const SvLogo(),
          const SizedBox(width: SvSpace.s8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _Tag('RIYAAZ PREVIEW', fill: c.iconTile),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.fill});

  final String label;
  final Color fill;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: SvSpace.s12,
      vertical: SvSpace.s4,
    ),
    decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
    child: Text(
      label,
      style: SvType.overline.copyWith(color: SvColors.of(context).primary),
    ),
  );
}

/// White bordered card: serif title, body.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: SvType.h2.copyWith(color: c.textPrimary)),
          const SizedBox(height: SvSpace.s8),
          Text(body, style: SvType.caption.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
  }
}

/// Large white panel holding an explorer.
class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Muted note card with an icon (info, listen, rhythm).
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.xl),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: c.accent),
          const SizedBox(width: SvSpace.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: SvType.label.copyWith(color: c.textPrimary)),
                const SizedBox(height: SvSpace.s4),
                Text(
                  body,
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pill: a note choice (selectable) or a secondary control.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    this.selected,
    this.icon,
    required this.onTap,
  });

  final String label;
  final bool? selected;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool on = selected ?? false;
    final Color fg = on
        ? c.onBrand
        : onTap == null
        ? c.textSecondary
        : c.primary;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: on ? c.brandFill : c.surface,
        shape: StadiumBorder(
          side: BorderSide(color: on ? c.brandFill : c.divider),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: SvSpace.s48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: SvSpace.s4),
                  ],
                  Flexible(
                    child: Text(label, style: SvType.label.copyWith(color: fg)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One Tala beat marker: number with a dot below.
class _Beat extends StatelessWidget {
  const _Beat({
    required this.n,
    required this.on,
    required this.label,
    required this.onTap,
  });

  final int n;
  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      child: AnimatedScale(
        scale: on ? 1.06 : 1,
        duration: SvMotion.of(context).normal,
        curve: SvMotion.emphasized,
        child: Material(
          color: on ? c.brandFill : c.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.md),
            side: BorderSide(color: on ? c.brandFill : c.divider),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(SvRadius.md),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: SvSpace.s12),
              child: Column(
                children: <Widget>[
                  Text(
                    '$n',
                    style: SvType.title.copyWith(
                      color: on ? c.onBrand : c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? c.accentOnBrand : c.neutral300,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slow breathing scale around the Shruti control while the preview
/// "plays". Static under Reduce Motion.
class _Breathing extends StatelessWidget {
  const _Breathing({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SvMotion m = SvMotion.of(context);
    if (!active || m.reduced) return child;
    return child
        .animate(onPlay: (AnimationController c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1,
          end: 1.08,
          duration: m.ambientPeriod ~/ 2,
          curve: Curves.easeInOut,
        );
  }
}
