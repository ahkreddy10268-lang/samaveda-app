import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/replaceable_image.dart';
import '../data/branch_catalog.dart';
import '../domain/branch.dart';

/// Our Branches (Figma `screen-branch-listing`, node 12652:21372).
///
/// The back button is the Figma `screen-gallery` pattern; the listing frame
/// has none because Figma shows it as a tab root, but here it is reached
/// from the Course Directory.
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

/// Figma branch `card`: 130 pt photo, name, address, "View Details".
class BranchCard extends StatelessWidget {
  const BranchCard({super.key, required this.branch, required this.onTap});

  final Branch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final BranchDraft? draft = branch.draft;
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
                child: ReplaceableImage(media: branch.image),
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
                    if (draft != null) ...<Widget>[
                      const SizedBox(height: AppSpace.s),
                      DraftContent(
                        child: Text(draft.shortAddress, style: text.bodySmall),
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
