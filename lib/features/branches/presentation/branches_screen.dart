import 'package:material_ui/material_ui.dart';

import '../../../core/content/pending.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_backdrop.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/branch_catalog.dart';
import '../domain/branch.dart';

/// Our Branches (Figma `screen-branch-listing`, node 12652:21372).
///
/// Back button: Figma `screen-gallery` pattern (the listing is reached from
/// the Course Directory). Cards show the branch's approved photo, or the
/// brand backdrop until one exists.
class BranchesScreen extends StatelessWidget {
  const BranchesScreen({
    super.key,
    required this.onBranchSelected,
    required this.onBack,
    this.branches = BranchCatalog.branches,
  });

  final ValueChanged<Branch> onBranchSelected;
  final VoidCallback onBack;
  final List<Branch> branches;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.s,
            AppSpace.s,
            AppSpace.l,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                BackSquareButton(
                  tooltip: 'Back to courses',
                  onPressed: onBack,
                  background: scheme.surfaceContainer,
                  iconColor: scheme.primary,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: AppSpace.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          'Our Branches',
                          style: text.displaySmall?.copyWith(
                            color: scheme.primary,
                            height: null,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Find a sanctuary of classical learning near you.',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            AppSpace.xxl,
          ),
          sliver: SliverList.separated(
            itemCount: branches.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpace.l),
            itemBuilder: (BuildContext context, int i) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSize.contentMaxWidth,
                ),
                child: BranchCard(
                  branch: branches[i],
                  seed: i,
                  onTap: () => onBranchSelected(branches[i]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma branch `card`: 130 pt visual, name, address, "View Details".
class BranchCard extends StatelessWidget {
  const BranchCard({
    super.key,
    required this.branch,
    required this.onTap,
    this.seed = 0,
  });

  final Branch branch;
  final VoidCallback onTap;

  /// Varies the brand backdrop between neighbouring cards.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Pending<String>? address = branch.shortAddress;
    return Semantics(
      button: true,
      label: branch.title,
      child: Material(
        color: scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppTokens.of(context).cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 130,
                child: BranchVisual(branch: branch, seed: seed),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpace.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Text(
                        branch.title,
                        style: text.titleLarge?.copyWith(fontSize: 20),
                      ),
                    ),
                    if (address != null &&
                        DraftContent.visible(
                          context,
                          verified: address.verified,
                        )) ...<Widget>[
                      const SizedBox(height: AppSpace.s),
                      DraftContent(
                        verified: address.verified,
                        child: Text(address.value, style: text.bodySmall),
                      ),
                    ],
                    const SizedBox(height: AppSpace.m),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                'View Details',
                                style: text.labelLarge?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ],
                        ),
                      ),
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
}

/// The branch's approved photo, or the brand backdrop with a gold pin.
class BranchVisual extends StatelessWidget {
  const BranchVisual({super.key, required this.branch, this.seed = 0});

  final Branch branch;
  final int seed;

  @override
  Widget build(BuildContext context) {
    if (branch.photo case final photo?) return ReplaceableImage(media: photo);
    final AppTokens tokens = AppTokens.of(context);
    return BrandBackdrop(
      seed: seed,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Container(
            width: AppSize.featureDisc,
            height: AppSize.featureDisc,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tokens.iconOnBrand),
            ),
            child: Icon(
              Icons.location_on_outlined,
              size: AppSize.featureIcon,
              color: tokens.iconOnBrand,
            ),
          ),
        ),
      ),
    );
  }
}
