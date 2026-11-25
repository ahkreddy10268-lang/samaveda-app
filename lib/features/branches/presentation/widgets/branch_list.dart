import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/branch.dart';

/// Compact branch rows (Guest Home feature-row pattern: 40 pt maroon disc
/// with a gold icon, sand card, chevron).
class BranchList extends StatelessWidget {
  const BranchList({
    super.key,
    required this.branches,
    required this.onBranchSelected,
  });

  final List<Branch> branches;
  final ValueChanged<Branch> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    return Column(
      children: <Widget>[
        for (final Branch b in branches)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s),
            child: Semantics(
              button: true,
              label: b.title,
              excludeSemantics: true,
              child: Material(
                color: scheme.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  side: BorderSide(color: tokens.cardBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onBranchSelected(b),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.l,
                      vertical: AppSpace.m,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: AppSize.featureDisc,
                          height: AppSize.featureDisc,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            size: AppSize.featureIcon,
                            color: tokens.iconOnBrand,
                          ),
                        ),
                        const SizedBox(width: AppSpace.l),
                        Expanded(
                          child: Text(
                            b.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
