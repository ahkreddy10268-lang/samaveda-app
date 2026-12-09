import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

/// A designed feature that is not open yet (design decision D3): gold
/// outline icon, Cormorant title, what it will do, and what it waits for.
/// It has no button, so nothing on it pretends to work.
class PendingFeatureCard extends StatelessWidget {
  const PendingFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.waitingFor,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Plain-language reason it is unavailable, e.g. "Opens when …".
  final String? waitingFor;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? waiting = waitingFor;
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SvRadius.xl),
          border: Border.all(color: c.surface, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 24, color: c.primary),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: SvType.rowTitle.copyWith(color: c.primary),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    message,
                    style: SvType.meta.copyWith(color: c.textSecondaryAa),
                  ),
                  if (waiting != null) ...<Widget>[
                    const SizedBox(height: SvSpace.s8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: SvIconView(
                            SvIcon.clock,
                            size: 14,
                            color: c.textSecondaryAa,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            waiting,
                            style: SvType.label.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
