import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/content/academy_channels.dart';
import '../../core/platform/external_links.dart';
import '../../design_system/design_system.dart';
import '../booking/presentation/book_demo_screen.dart' show BookingOptionCard;
import '../booking/presentation/widgets/booking_stitch.dart';

/// One raga in the weekly rotation (owner decision 2026-12-19: standard
/// beginner ragas with textbook arohanam / avarohanam).
@immutable
class Raga {
  const Raga(
    this.name,
    this.arohanam,
    this.avarohanam,
    this.notation,
    this.mood,
  );

  final String name;

  /// Swara names in order, upper Sa written 'Sa'.
  final List<String> arohanam;
  final List<String> avarohanam;

  /// Textbook notation with variants, e.g. "S R1 G3 M1 P D1 N3 S'".
  final String notation;
  final String mood;

  /// The distinct swaras used (upper Sa counted once).
  Set<String> get swaras => arohanam.toSet();
}

abstract final class RagaOfWeek {
  static const List<String> allSwaras = <String>[
    'Sa',
    'Ri',
    'Ga',
    'Ma',
    'Pa',
    'Da',
    'Ni',
  ];

  static const List<Raga> rotation = <Raga>[
    Raga(
      'Mayamalavagowla',
      <String>['Sa', 'Ri', 'Ga', 'Ma', 'Pa', 'Da', 'Ni', 'Sa'],
      <String>['Sa', 'Ni', 'Da', 'Pa', 'Ma', 'Ga', 'Ri', 'Sa'],
      "S R1 G3 M1 P D1 N3 S'",
      'The first raga most learners meet: Sarali swaras are sung in it.',
    ),
    Raga(
      'Mohanam',
      <String>['Sa', 'Ri', 'Ga', 'Pa', 'Da', 'Sa'],
      <String>['Sa', 'Da', 'Pa', 'Ga', 'Ri', 'Sa'],
      "S R2 G3 P D2 S'",
      'Five swaras, bright and joyful.',
    ),
    Raga(
      'Hamsadhwani',
      <String>['Sa', 'Ri', 'Ga', 'Pa', 'Ni', 'Sa'],
      <String>['Sa', 'Ni', 'Pa', 'Ga', 'Ri', 'Sa'],
      "S R2 G3 P N3 S'",
      'Five swaras, often heard at the start of a concert.',
    ),
    Raga(
      'Kalyani',
      <String>['Sa', 'Ri', 'Ga', 'Ma', 'Pa', 'Da', 'Ni', 'Sa'],
      <String>['Sa', 'Ni', 'Da', 'Pa', 'Ma', 'Ga', 'Ri', 'Sa'],
      "S R2 G3 M2 P D2 N3 S'",
      'All seven swaras, with the raised Ma that gives it its glow.',
    ),
    Raga(
      'Shankarabharanam',
      <String>['Sa', 'Ri', 'Ga', 'Ma', 'Pa', 'Da', 'Ni', 'Sa'],
      <String>['Sa', 'Ni', 'Da', 'Pa', 'Ma', 'Ga', 'Ri', 'Sa'],
      "S R2 G3 M1 P D2 N3 S'",
      'All seven swaras, close to the major scale on a keyboard.',
    ),
    Raga(
      'Hindolam',
      <String>['Sa', 'Ga', 'Ma', 'Da', 'Ni', 'Sa'],
      <String>['Sa', 'Ni', 'Da', 'Ma', 'Ga', 'Sa'],
      "S G2 M1 D1 N2 S'",
      'Five swaras, deep and meditative.',
    ),
  ];

  /// Changes every Monday; the same raga for everyone that week.
  static Raga of(DateTime day) => rotation[weekNumber(day) % rotation.length];

  /// Weeks since Monday 5 Jan 1970.
  static int weekNumber(DateTime day) =>
      DateTime.utc(
        day.year,
        day.month,
        day.day,
      ).difference(DateTime.utc(1970, 1, 5)).inDays ~/
      7;

  /// Three questions, the right answer first in each list (shuffled by the
  /// screen): (question, options).
  static List<(String, List<String>)> quiz(Raga r) {
    final List<String> up = r.arohanam;
    final String after = up[1];
    final int count = up.length - 1;
    final List<String> missing = <String>[
      for (final String s in allSwaras)
        if (!r.swaras.contains(s)) s,
    ];
    return <(String, List<String>)>[
      (
        'In ${r.name}, which swara comes right after Sa going up?',
        <String>[
          after,
          ...<String>['Ri', 'Ga', 'Ma'].where((String s) => s != after).take(2),
        ],
      ),
      (
        'How many different swaras does ${r.name} use going up?',
        <String>[
          '$count',
          ...<String>['5', '6', '7'].where((String s) => s != '$count').take(2),
        ],
      ),
      if (missing.isNotEmpty)
        (
          'Which swara is NOT in ${r.name}?',
          <String>[
            missing.first,
            ...r.swaras.where((String s) => s != 'Sa').take(2),
          ],
        )
      else
        (
          'Which swara does every raga, ${r.name} included, begin and end on?',
          <String>['Sa', 'Pa', 'Ma'],
        ),
    ];
  }

  static String _badgeKey(DateTime day) =>
      'engagement.ragaBadge.${weekNumber(day)}';

  /// Whether this phone earned this week's badge (kept on the phone only).
  static Future<bool> hasBadge(DateTime day) async =>
      (await SharedPreferences.getInstance()).getBool(_badgeKey(day)) ?? false;

  static Future<void> saveBadge(DateTime day) async =>
      (await SharedPreferences.getInstance()).setBool(_badgeKey(day), true);
}

/// Home card: this week's raga, its scale, the channel and the quiz.
class RagaOfWeekCard extends StatelessWidget {
  const RagaOfWeekCard({super.key, this.today});

  /// Overrides the clock (tests).
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final DateTime now = today ?? DateTime.now();
    final Raga r = RagaOfWeek.of(now);
    return SvBlushCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Raga of the Week',
            style: SvType.label.copyWith(color: c.gold700),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(r.name, style: SvType.h2.copyWith(color: c.textPrimary)),
          const SizedBox(height: SvSpace.s4),
          Text(r.mood, style: SvType.body.copyWith(color: c.textSecondaryAa)),
          const SizedBox(height: SvSpace.s8),
          Text(
            'Arohanam: ${r.arohanam.join(' ')}',
            style: SvType.bodyBold.copyWith(color: c.textPrimary),
          ),
          Text(
            'Avarohanam: ${r.avarohanam.join(' ')}',
            style: SvType.bodyBold.copyWith(color: c.textPrimary),
          ),
          Text(
            r.notation,
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          const SizedBox(height: SvSpace.s12),
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s8,
            children: <Widget>[
              SvPill(
                label: 'Take the 3-Question Quiz',
                expand: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RagaQuizScreen(raga: r, today: now),
                  ),
                ),
              ),
              SvTextAction(
                label: 'Listen on Our YouTube Channel',
                onPressed: () => ExternalLinks.open(
                  context,
                  AcademyChannels.youTube,
                  failure: "Couldn't open YouTube on this phone.",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Three questions about this week's raga; all right earns the week's
/// Swara Explorer badge on this phone.
class RagaQuizScreen extends StatefulWidget {
  const RagaQuizScreen({super.key, required this.raga, required this.today});

  final Raga raga;
  final DateTime today;

  @override
  State<RagaQuizScreen> createState() => _RagaQuizScreenState();
}

class _RagaQuizScreenState extends State<RagaQuizScreen> {
  late final List<(String, List<String>)> _qs = RagaOfWeek.quiz(widget.raga);
  late final List<List<String>> _shown = <List<String>>[
    for (int i = 0; i < _qs.length; i++)
      // Rotate so the right answer isn't always first; stable per question.
      <String>[
        ..._qs[i].$2.skip(i % _qs[i].$2.length),
        ..._qs[i].$2.take(i % _qs[i].$2.length),
      ],
  ];
  final Map<int, String> _answers = <int, String>{};
  bool _checked = false;

  int get _score => <int>[
    for (int i = 0; i < _qs.length; i++)
      if (_answers[i] == _qs[i].$2.first) 1,
  ].length;

  Future<void> _check() async {
    setState(() => _checked = true);
    if (_score == _qs.length) {
      SvHaptics.success();
      await RagaOfWeek.saveBadge(widget.today);
    } else {
      SvHaptics.light();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final bool all = _answers.length == _qs.length;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: '${widget.raga.name} Quiz',
      subtitle: 'Arohanam: ${widget.raga.arohanam.join(' ')}',
      bottom: _checked
          ? SvPill(
              label: _score == _qs.length ? 'Done' : 'Try Again',
              onPressed: _score == _qs.length
                  ? () => Navigator.of(context).maybePop()
                  : () => setState(() {
                      _answers.clear();
                      _checked = false;
                    }),
            )
          : SvPill(label: 'Check Answers', onPressed: all ? _check : null),
      children: <Widget>[
        for (int i = 0; i < _qs.length; i++) ...<Widget>[
          BookingHeading('${i + 1}. ${_qs[i].$1}'),
          for (final String o in _shown[i])
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: BookingOptionCard(
                title: _checked && o == _qs[i].$2.first ? '$o ✓' : o,
                selected: _answers[i] == o,
                onTap: _checked ? () {} : () => setState(() => _answers[i] = o),
              ),
            ),
        ],
        if (_checked) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Semantics(
            liveRegion: true,
            child: BookingNotice(
              icon: _score == _qs.length
                  ? Icons.workspace_premium_outlined
                  : Icons.info_outline_rounded,
              title: _score == _qs.length
                  ? 'Swara Explorer badge earned!'
                  : '$_score of ${_qs.length} right',
              message: _score == _qs.length
                  ? 'You know this week’s raga. A new raga arrives on Monday.'
                  : 'Look at the arohanam above and try again.',
            ),
          ),
          Text(
            'Your badge is kept on this phone.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
        ],
      ],
    );
  }
}
