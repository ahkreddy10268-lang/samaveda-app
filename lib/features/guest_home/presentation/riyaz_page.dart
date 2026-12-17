import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../design_system/design_system.dart';
import '../../guest/data/figma_drafts.dart';

/// Guest "Explore Riyaaz": the Shruti & Tala practice tool on its own page
/// until the Stitch Riyaaz screens (G19–G21) replace it.
class GuestRiyaazPage extends StatelessWidget {
  const GuestRiyaazPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: onBack),
      title: const Text('Riyaaz'),
    ),
    body: const SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(SvSpace.screen),
        child: _RiyazTool(draft: true),
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;
  final bool onDark = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s,
        vertical: SvSpace.s4,
      ),
      decoration: BoxDecoration(
        color: onDark
            ? scheme.secondary.withValues(alpha: 0.25)
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: SvType.overline.copyWith(
          color: onDark ? scheme.secondary : scheme.primary,
        ),
      ),
    );
  }
}

/// Figma "Shruti & Tala Riyaz Tool": pick a tonic (with its kattai) and tap
/// through the eight beats of Adi Tala (laghu 1–4, dhrutam 5–6 and 7–8).
class _RiyazTool extends StatefulWidget {
  const _RiyazTool({required this.draft});

  final bool draft;

  @override
  State<_RiyazTool> createState() => _RiyazToolState();
}

class _RiyazToolState extends State<_RiyazTool> {
  static const List<(String, String)> _pitches = <(String, String)>[
    ('C', '1'),
    ('C#', '1.5'),
    ('D', '2'),
    ('D#', '2.5'),
    ('G', '5'),
  ];
  int _pitch = 1;
  int _beat = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final (String note, String kattai) = _pitches[_pitch];
    Widget panel(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: SvColors.of(context).white,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.graphic_eq, color: scheme.primary),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Text(
                  'Shruti & Tala Riyaz Tool',
                  style: text.titleLarge?.copyWith(color: scheme.primary),
                ),
              ),
              const _Chip('INTERACTIVE'),
            ],
          ),
          if (widget.draft) ...<Widget>[
            const SizedBox(height: AppSpace.s),
            Text(
              FigmaDrafts.homeRiyaz,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpace.l),
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Tonic Pitch (Adhara Shadjam)',
                        style: text.bodySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Flexible(
                      child: Text(
                        '$note (Kattai $kattai)',
                        textAlign: TextAlign.end,
                        style: text.titleLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < _pitches.length; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SvSpace.s4,
                          ),
                          child: ChoiceChip(
                            label: Center(child: Text(_pitches[i].$1)),
                            selected: i == _pitch,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _pitch = i),
                            labelStyle: text.labelMedium?.copyWith(
                              color: i == _pitch
                                  ? scheme.onPrimary
                                  : scheme.primary,
                            ),
                            selectedColor: scheme.primary,
                            backgroundColor: scheme.surfaceContainer,
                            side: BorderSide.none,
                            padding: EdgeInsets.zero,
                            labelPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.m),
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpace.s,
                  children: <Widget>[
                    Text('Adi Tala Cycle (8 Aksharas)', style: text.bodySmall),
                    Text(
                      'Chatusra Nadai',
                      style: text.labelSmall?.copyWith(
                        color: AppTokens.of(context).link,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.m),
                Row(
                  children: <Widget>[
                    for (int b = 0; b < 8; b++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SvSpace.s4,
                          ),
                          child: Semantics(
                            button: true,
                            selected: b == _beat,
                            label: 'Beat ${b + 1}',
                            child: InkWell(
                              onTap: () => setState(() => _beat = b),
                              borderRadius: BorderRadius.circular(SvRadius.sm),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: b == _beat
                                      ? scheme.primary
                                      : b >= 4 && b.isEven
                                      ? scheme.secondary.withValues(alpha: 0.35)
                                      : scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(
                                    SvRadius.sm,
                                  ),
                                ),
                                child: ExcludeSemantics(
                                  child: Text(
                                    '${b + 1}',
                                    style: text.labelMedium?.copyWith(
                                      color: b == _beat
                                          ? scheme.onPrimary
                                          : scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpace.s,
                  children: <Widget>[
                    for (final String l in const <String>[
                      'Laghu (1-4)',
                      'Dhrutam (5-6)',
                      'Dhrutam (7-8)',
                    ])
                      Text(
                        l,
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
