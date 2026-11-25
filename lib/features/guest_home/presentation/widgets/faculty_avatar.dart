import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/replaceable_image.dart';
import '../../domain/guest_home_content.dart';

/// Figma "Meet Our Faculty" item: 90 pt circular portrait, name and role.
/// Rendered only for verified faculty (decision 6).
///
/// Deviations from the frame, by the type floors: name 14 → 16 px
/// (Cormorant minimum), role 10 → 12 px (spec Caption).
class FacultyAvatar extends StatelessWidget {
  const FacultyAvatar({super.key, required this.member});

  final FacultyMember member;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return SizedBox(
      width: AppSize.facultyCardWidth,
      child: MergeSemantics(
        child: Column(
          children: <Widget>[
            ClipOval(
              child: SizedBox.square(
                dimension: AppSize.facultyPortrait,
                child: ReplaceableImage(media: member.portrait),
              ),
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              member.name,
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              member.role,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
