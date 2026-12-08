import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sound/sound_port.dart';
import '../../design_system/design_system.dart';

/// Swara sounds screens (Figma section 18, SN01–SN06; D91).

/// SN05 Me › Settings › Sound.
class SoundSettingsScreen extends StatelessWidget {
  const SoundSettingsScreen({super.key});

  static const List<(String, String)> where = <(String, String)>[
    ('Booking a demo', 'Sa, Re, Ga as you finish each step'),
    ('Request sent', 'Pa, then upper Sa'),
    ('Practice saved', 'Sa, Ga, Pa, upper Sa: a short phrase'),
    ('Signed in', 'One soft Sa'),
  ];

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      appBar: const SvAppBar(title: ''),
      body: ListenableBuilder(
        listenable: Sound.settings,
        builder: (BuildContext context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s32,
          ),
          children: <Widget>[
            const SvScreenTitle('Sound', subtitle: 'Me › Settings › Sound'),
            const SizedBox(height: SvSpace.s16),
            SvToggleRow(
              title: 'Swara sounds',
              helper:
                  'Off unless you turn it on. A short note plays when you '
                  'finish a step or something is saved, never on ordinary taps.',
              value: Sound.settings.enabled,
              onChanged: Sound.settings.setEnabled,
            ),
            const SizedBox(height: SvSpace.s24),
            Semantics(
              header: true,
              child: Text(
                'WHERE YOU’LL HEAR IT',
                style: SvType.overline.copyWith(color: c.gold700),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            _Panel(
              children: <Widget>[
                for (final (String t, String s) in where)
                  _TwoLine(title: t, subtitle: s),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            const _Panel(
              children: <Widget>[
                _TwoLine(
                  title: 'Follows your phone’s volume and silent mode.',
                  subtitle:
                      'The Practice drone and the Swara keyboard play only when '
                      'you press Play or tap a key, even with this off.',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) Divider(height: SvSpace.s16, color: c.divider),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _TwoLine extends StatelessWidget {
  const _TwoLine({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: SvType.caption.copyWith(color: c.textPrimary)),
          Text(subtitle, style: SvType.meta.copyWith(color: c.textSecondaryAa)),
        ],
      ),
    );
  }
}

/// SN06 Welcome: 44 px speaker button for the same setting.
class SoundToggleButton extends StatelessWidget {
  const SoundToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ListenableBuilder(
      listenable: Sound.settings,
      builder: (BuildContext context, _) {
        final bool on = Sound.settings.enabled;
        return Semantics(
          button: true,
          toggled: on,
          label: on ? 'Swara sounds on' : 'Swara sounds off',
          excludeSemantics: true,
          child: Material(
            color: c.surface,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () async {
                final bool next = !on;
                await Sound.settings.setEnabled(next);
                if (!next || !context.mounted) return;
                showSvToast(context, 'Swara sounds on');
                await Sound.cue(SoundCue.signedIn); // one soft Sa
              },
              child: SizedBox(
                width: SvTarget.min,
                height: SvTarget.min,
                child: Icon(
                  on ? LucideIcons.volume2 : LucideIcons.volumeX,
                  size: 20,
                  color: c.primary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// SN01 / SN02: the Shruti drone card under the Practice timer.
class DroneCard extends StatelessWidget {
  const DroneCard({super.key, required this.onKeyboard});

  final VoidCallback onKeyboard;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[Sound.settings, Sound.droning]),
      builder: (BuildContext context, _) {
        final bool playing = Sound.droning.value;
        final String sa = Sound.settings.saPitch.label;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(SvRadius.xl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'SHRUTI DRONE',
                    style: SvType.overline.copyWith(color: c.gold700),
                  ),
                  if (playing) ...<Widget>[
                    const SizedBox(height: SvSpace.s8),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        children: <Widget>[
                          const DroneBars(),
                          const SizedBox(width: SvSpace.s8),
                          Expanded(
                            child: Text(
                              'Drone playing · stops when you leave Practice',
                              style: SvType.meta.copyWith(color: c.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: SvSpace.s8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Sa = $sa',
                          style: SvType.h2.copyWith(color: c.primary),
                        ),
                      ),
                      SvTextAction(
                        label: 'Change Sa',
                        onPressed: () => showChooseSa(context),
                      ),
                    ],
                  ),
                  Text(
                    playing
                        ? 'Playing Sa and Pa, like a tanpura.'
                        : 'Sa and Pa together, like a tanpura.',
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                  const SizedBox(height: SvSpace.s12),
                  SvPill(
                    label: playing ? 'Stop drone' : 'Play drone',
                    icon: playing ? LucideIcons.square : LucideIcons.play,
                    style: playing ? SvPillStyle.filled : SvPillStyle.outlined,
                    height: 48,
                    onPressed: playing ? Sound.stopDrone : Sound.startDrone,
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Plays only while Practice is open. Follows your phone’s '
                    'volume and silent mode. In class, use headphones.',
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            SvNavRow(
              title: 'Swara keyboard',
              subtitle: 'Tap Sa Re Ga Ma Pa Dha Ni Sa at your Sa',
              icon: SvIcon.music,
              onTap: onKeyboard,
            ),
          ],
        );
      },
    );
  }
}

/// Four bars that move while the drone plays; static under reduced motion.
class DroneBars extends StatefulWidget {
  const DroneBars({super.key});

  @override
  State<DroneBars> createState() => _DroneBarsState();
}

class _DroneBarsState extends State<DroneBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SvMotion.of(context).reduced) {
      _a.stop();
      _a.value = 0.5;
    } else if (!_a.isAnimating) {
      _a.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = SvColors.of(context).primary;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _a,
        builder: (BuildContext context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (final double phase in <double>[0, 0.35, 0.7, 0.2])
              Container(
                width: 3,
                height: 6 + 8 * ((_a.value + phase) % 1),
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// SN03 Choose your Sa.
Future<void> showChooseSa(BuildContext context) => showSvSheet<void>(
  context,
  label: 'Choose your Sa',
  child: const ChooseSaSheet(),
);

class ChooseSaSheet extends StatefulWidget {
  const ChooseSaSheet({super.key});

  @override
  State<ChooseSaSheet> createState() => _ChooseSaSheetState();
}

class _ChooseSaSheetState extends State<ChooseSaSheet> {
  late PitchClass _pick = Sound.settings.saPitch;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Choose your Sa',
            style: SvType.h3.copyWith(color: c.primary),
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Pick the note your teacher uses for you. Not sure? Ask in your next '
          'class. Tap a note to hear it.',
          style: SvType.support.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s16),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: SvSpace.s8,
          crossAxisSpacing: SvSpace.s8,
          childAspectRatio: 1.6,
          children: <Widget>[
            for (final PitchClass p in PitchClass.values)
              _Choice(
                label: p.label,
                selected: p == _pick,
                onTap: () {
                  setState(() => _pick = p);
                  Sound.playSwara(Swara.sa, sa: p);
                },
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        SvPill(
          label: 'Use ${_pick.label}',
          onPressed: () async {
            final NavigatorState nav = Navigator.of(context);
            await Sound.settings.setSaPitch(_pick);
            if (Sound.droning.value) await Sound.startDrone(); // retune
            nav.pop();
          },
        ),
        const SizedBox(height: SvSpace.s8),
        Center(
          child: SvTextAction(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.brandFill : c.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SvRadius.md),
          side: BorderSide(color: selected ? c.brandFill : c.neutral300),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(SvRadius.md),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: SvTarget.min),
            child: Center(
              child: Text(
                label,
                style: SvType.bodyBold.copyWith(
                  color: selected ? c.onBrand : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// SN04 Swara keyboard: 8 keys, each the swara plus its Western note.
class SwaraKeyboardScreen extends StatefulWidget {
  const SwaraKeyboardScreen({super.key});

  @override
  State<SwaraKeyboardScreen> createState() => _SwaraKeyboardScreenState();
}

class _SwaraKeyboardScreenState extends State<SwaraKeyboardScreen> {
  Swara? _down;
  bool _scale = false;

  Future<void> _playScale() async {
    setState(() => _scale = true);
    for (final Swara s in Swara.values) {
      if (!mounted) return;
      setState(() => _down = s);
      await Sound.playSwara(s);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (mounted) {
      setState(() {
        _down = null;
        _scale = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return ListenableBuilder(
      listenable: Sound.settings,
      builder: (BuildContext context, _) {
        final PitchClass sa = Sound.settings.saPitch;
        return Scaffold(
          backgroundColor: c.background,
          appBar: const SvAppBar(title: ''),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              SvSpace.screen,
              SvSpace.s8,
              SvSpace.screen,
              SvSpace.s32,
            ),
            children: <Widget>[
              SvScreenTitle(
                'Swara keyboard',
                subtitle: 'Sa = ${sa.label} · Tap a swara to hear it.',
              ),
              const SizedBox(height: SvSpace.s16),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: SvSpace.s8,
                crossAxisSpacing: SvSpace.s8,
                childAspectRatio: 0.95,
                children: <Widget>[
                  for (final Swara s in Swara.values)
                    _Key(
                      swara: s,
                      note: s == Swara.saUpper
                          ? '${sa.label} · upper'
                          : sa.plus(s.semitones).label,
                      down: _down == s,
                      onDown: () {
                        setState(() => _down = s);
                        Sound.playSwara(s);
                      },
                      onUp: () {
                        if (!_scale) setState(() => _down = null);
                      },
                    ),
                ],
              ),
              const SizedBox(height: SvSpace.s16),
              SvPill(
                label: 'Play Sa to Sa′',
                icon: LucideIcons.play,
                style: SvPillStyle.outlined,
                height: 48,
                busy: _scale,
                onPressed: _playScale,
              ),
              const SizedBox(height: SvSpace.s16),
              Container(
                padding: const EdgeInsets.all(SvSpace.s12),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(SvRadius.lg),
                ),
                child: Text(
                  'Natural (shuddha) swaras only for now. Your teacher can tell '
                  'you which Sa to use.\nChange Sa on the Practice tab. Sound '
                  'follows your phone’s volume and silent mode.',
                  style: SvType.meta.copyWith(color: c.textSecondaryAa),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.swara,
    required this.note,
    required this.down,
    required this.onDown,
    required this.onUp,
  });

  final Swara swara;
  final String note;
  final bool down;
  final VoidCallback onDown;
  final VoidCallback onUp;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color ink = down ? c.onBrand : c.primary;
    return Semantics(
      button: true,
      label: '${swara.label}, $note',
      excludeSemantics: true,
      onTap: onDown,
      child: Listener(
        onPointerDown: (_) => onDown(),
        onPointerUp: (_) => onUp(),
        onPointerCancel: (_) => onUp(),
        child: AnimatedContainer(
          duration: SvMotion.of(context).fast,
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          decoration: BoxDecoration(
            color: down ? c.brandFill : c.white,
            borderRadius: BorderRadius.circular(SvRadius.md),
            border: Border.all(color: down ? c.brandFill : c.neutral300),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(swara.label, style: SvType.h3.copyWith(color: ink)),
              Text(
                note,
                style: SvType.meta.copyWith(
                  color: down ? c.onBrand : c.textSecondaryAa,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
