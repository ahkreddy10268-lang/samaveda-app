import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';

import '../../../../core/content/pending.dart';
import '../../../../core/widgets/draft_content.dart';
import '../../domain/academy_event.dart';

const List<String> _months = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> _monthNames = <String>[
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "December 24, 2024".
String longDate(DateTime d) =>
    '${_monthNames[d.month - 1]} ${d.day}, ${d.year}';

/// Whether [field] may render in this build.
bool showField(BuildContext context, Pending<Object?>? field) =>
    field != null && DraftContent.visible(context, verified: field.verified);

/// Figma "Upcoming Sabhas & Events" row: maroon date tile, Cormorant title,
/// venue. Unverified events render only in review builds, framed as Draft.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});

  final AcademyEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!DraftContent.visible(context, verified: event.verified)) {
      return const SizedBox.shrink();
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime? day = showField(context, event.date) ? event.day : null;
    final String? venue = showField(context, event.venue)
        ? event.venue!.value
        : null;
    final String? time = showField(context, event.time)
        ? event.time!.value
        : null;
    final String meta = <String>[?venue, ?time].join(' • ');

    final Widget card = Semantics(
      button: true,
      label: <String>[
        event.title,
        if (day != null) longDate(day),
        if (meta.isNotEmpty) meta,
      ].join(', '),
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: SvColors.of(context).white),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(SvSpace.s16),
            child: Row(
              children: <Widget>[
                _DateTile(day: day),
                const SizedBox(width: SvSpace.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        event.category.label.toUpperCase(),
                        style: text.labelSmall?.copyWith(
                          color: SvColors.of(context).gold700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        event.title,
                        style: text.titleMedium?.copyWith(fontSize: 18),
                      ),
                      if (meta.isNotEmpty) ...<Widget>[
                        const SizedBox(height: SvSpace.s4),
                        Text(
                          meta,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: SvSpace.s12),
      child: DraftContent(verified: event.verified, child: card),
    );
  }
}

/// 56 × 64 maroon tile: gold month over a white Cormorant day; an event
/// icon when the date isn't published.
class _DateTile extends StatelessWidget {
  const _DateTile({required this.day});

  final DateTime? day;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime? d = day;
    return Container(
      width: 56,
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: SvSpace.s8),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(SvRadius.lg),
      ),
      child: d == null
          ? Icon(Icons.event_outlined, color: SvColors.of(context).accent)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  _months[d.month - 1],
                  style: text.titleMedium?.copyWith(
                    color: SvColors.of(context).accent,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${d.day}',
                  style: text.displaySmall?.copyWith(
                    color: SvColors.of(context).background,
                    fontSize: 24,
                    height: 1.1,
                  ),
                ),
              ],
            ),
    );
  }
}
