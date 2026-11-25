import 'package:material_ui/material_ui.dart';

/// Section title with an optional trailing action (Figma "Featured Courses"
/// row). The title is announced as a heading.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  /// With an action, the row is 48 dp tall (the action's touch target)
  /// instead of the title's 28 pt line: 10 pt extra above and below.
  static const double actionTargetInset = (48 - 28) / 2;

  @override
  Widget build(BuildContext context) {
    final Widget heading = Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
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
