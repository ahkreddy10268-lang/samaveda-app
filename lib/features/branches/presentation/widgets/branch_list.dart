import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/nav_row.dart';
import '../../domain/branch.dart';

/// Compact branch rows (shared [NavRow] pattern with a location icon).
class BranchList extends StatelessWidget {
  const BranchList({
    super.key,
    required this.branches,
    required this.onBranchSelected,
  });

  final List<Branch> branches;
  final ValueChanged<Branch> onBranchSelected;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final Branch b in branches)
        NavRow(
          icon: Icons.location_on_outlined,
          title: b.title,
          onTap: () => onBranchSelected(b),
        ),
    ],
  );
}
