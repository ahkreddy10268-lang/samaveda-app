import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

/// Person avatar (design decision D10): maroon disc, gold Cormorant initial.
class InitialsDisc extends StatelessWidget {
  const InitialsDisc({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
        ),
        child: Text(
          initial,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SvColors.of(context).accent,
            fontSize: size * 0.45,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class GuardianLoading extends StatelessWidget {
  const GuardianLoading({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: <Widget>[
        for (int i = 0; i < 2; i++)
          Container(
            height: 84,
            margin: const EdgeInsets.only(top: SvSpace.s12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(SvRadius.x2l),
            ),
          ),
      ],
    ),
  );
}

/// Shown while records are synthetic (server-enforced until decision 2).
class TestRecordNotice extends StatelessWidget {
  const TestRecordNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(SvSpace.s12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: scheme.secondary),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.science_outlined, color: scheme.secondary, size: 20),
            const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Text(
                'Test records. These are sample children for trying out the '
                'app, not real students.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
