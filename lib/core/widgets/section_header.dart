import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// Section title with an optional trailing action (Figma "Featured Courses"
/// row). The title is announced as a heading.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.eyebrow,
  });

  final String title;
  final Widget? action;

  /// Small gold line above the title (Figma role Home sections).
  final String? eyebrow;

  /// With an action, the row is 48 dp tall (the action's touch target)
  /// instead of the title's 28 pt line: 10 pt extra above and below.
  static const double actionTargetInset = (48 - 28) / 2;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? over = eyebrow;
    Widget heading = Semantics(
      header: true,
      child: Text(title, style: SvType.sectionTitle.copyWith(color: c.primary)),
    );
    if (over != null) {
      heading = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(over, style: SvType.overline.copyWith(color: c.gold700)),
          const SizedBox(height: 2),
          heading,
        ],
      );
    }
    final Widget? trailing = action;
    if (trailing == null) return heading;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(child: heading),
        trailing,
      ],
    );
  }
}
