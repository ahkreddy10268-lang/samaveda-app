import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../booking/presentation/book_demo_screen.dart'
    show BookingOptionCard;
import '../../booking/presentation/widgets/booking_stitch.dart';

/// Guest swara taster (engagement feature approved 2026-12-19): climb the
/// seven swaras by tapping them in order, then say which way of making music
/// felt closest and get a course suggestion. Visual only, like Riyaaz: no
/// audio plays and nothing is stored or sent.
class SwaraTasterScreen extends StatefulWidget {
  const SwaraTasterScreen({
    super.key,
    required this.onBookDemo,
    required this.onExploreCourses,
  });

  final VoidCallback onBookDemo;
  final VoidCallback onExploreCourses;

  /// The ascending scale (arohanam), upper Sa last.
  static const List<(String, String)> swaras = <(String, String)>[
    ('Sa', 'Shadjam — the home note every scale returns to.'),
    ('Ri', 'Rishabham — the first step up from home.'),
    ('Ga', 'Gandharam — bright and singing.'),
    ('Ma', 'Madhyamam — the middle of the climb.'),
    ('Pa', 'Panchamam — steady, like Sa, it never changes.'),
    ('Da', 'Daivatam — reaching higher.'),
    ('Ni', 'Nishadam — one step from home again.'),
    ('Sa', 'Upper Sa — home, one octave higher.'),
  ];

  @override
  State<SwaraTasterScreen> createState() => _SwaraTasterScreenState();
}

class _SwaraTasterScreenState extends State<SwaraTasterScreen> {
  /// How many swaras have been tapped in order.
  int _done = 0;
  String? _hint;

  /// 0 vocal, 1 violin, 2 keyboard.
  int? _feel;

  static const List<(String, String, String)> _feels =
      <(String, String, String)>[
        ('Singing them', 'Vocal', 'Your voice is the instrument.'),
        ('Bowing them', 'Violin', 'The violin sings the same swaras.'),
        ('Playing them on keys', 'Keyboard', 'Each swara sits under a key.'),
      ];

  bool get _complete => _done == SwaraTasterScreen.swaras.length;

  void _tap(int i) {
    if (_complete) return;
    if (i == _done) {
      setState(() {
        _done++;
        _hint = null;
      });
      _complete ? SvHaptics.success() : SvHaptics.light();
    } else {
      SvHaptics.select();
      setState(
        () => _hint = i < _done
            ? 'Already sung. Keep climbing.'
            : 'Next is ${SwaraTasterScreen.swaras[_done].$1}. Climb one '
                  'step at a time.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    const List<(String, String)> s = SwaraTasterScreen.swaras;
    final String? line = _done == 0 ? null : s[_done - 1].$2;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: 'Tap Your First Swaras',
      subtitle:
          'Indian classical music climbs seven swaras. Tap them in order, '
          'from Sa up to the higher Sa.',
      bottom: _feel == null
          ? null
          : SvPill(label: 'Book a Free Demo', onPressed: widget.onBookDemo),
      children: <Widget>[
        Semantics(
          label: 'Swara staircase, $_done of ${s.length} tapped',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < s.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: SvSpace.s4),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: '${s[i].$1}${i < _done ? ', tapped' : ''}',
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () => _tap(i),
                      child: AnimatedContainer(
                        duration: m.medium,
                        curve: SvMotion.emphasized,
                        height: SvSpace.s48 + i * SvSpace.s8,
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.only(top: SvSpace.s8),
                        decoration: BoxDecoration(
                          color: i < _done ? c.brandFill : c.white,
                          borderRadius: BorderRadius.circular(SvRadius.lg),
                          border: Border.all(
                            color: i == _done ? c.gold700 : c.divider,
                            width: i == _done ? 2 : 1,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            s[i].$1,
                            style: SvType.bodyBold.copyWith(
                              color: i < _done ? c.onBrand : c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Semantics(
          liveRegion: true,
          child: Text(
            _hint ?? line ?? 'Start with Sa, the home note.',
            style: SvType.body.copyWith(
              color: _hint == null ? c.textSecondaryAa : c.gold700,
            ),
          ),
        ),
        if (_complete) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          const BookingNotice(
            icon: Icons.celebration_outlined,
            title: 'You climbed the whole scale!',
            message:
                'Sa Ri Ga Ma Pa Da Ni Sa is the arohanam, the ascending '
                'scale every SaMaVeDa learner begins with.',
          ),
          const BookingHeading('Which felt closest to you?'),
          for (int i = 0; i < _feels.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: BookingOptionCard(
                title: _feels[i].$1,
                selected: _feel == i,
                onTap: () => setState(() => _feel = i),
              ),
            ),
          if (_feel case final int f) ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            BookingCard(
              title: 'Try ${_feels[f].$2}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    '${_feels[f].$3} A free demo lets you try it with a guru '
                    'before deciding.',
                    style: SvType.body.copyWith(color: c.textSecondaryAa),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  SvTextAction(
                    label: 'Explore Courses',
                    onPressed: widget.onExploreCourses,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: SvSpace.s8),
          SvTextAction(
            label: 'Climb Again',
            onPressed: () => setState(() {
              _done = 0;
              _feel = null;
              _hint = null;
            }),
          ),
        ],
      ],
    );
  }
}
