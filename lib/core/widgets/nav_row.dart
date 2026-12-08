import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// The design system's nav row (bp/NavRow, [SvNavRow]) for Material icons:
/// maroon disc with a gold icon, Cormorant title, optional subtitle,
/// trailing chevron (or a lock for members-only destinations).
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.locked = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? sub = subtitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s8),
      child: Semantics(
        button: true,
        label: <String>[title, ?sub, if (locked) 'members only'].join(', '),
        excludeSemantics: true,
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(SvSpace.s16),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.brandFill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 20, color: c.accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: SvType.rowTitle.copyWith(color: c.primary),
                        ),
                        if (sub != null)
                          Text(
                            sub,
                            style: SvType.meta.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  locked
                      ? Icon(Icons.lock_outline, size: 20, color: c.gold700)
                      : SvIconView(
                          SvIcon.chevron,
                          size: 20,
                          color: c.iconInactive,
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
