import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/async_content.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/section_header.dart';
import '../data/event_repository.dart';
import '../domain/academy_event.dart';
import 'widgets/event_card.dart';

/// Events tab (Figma `screen-events` and Community "Upcoming Sabhas &
/// Events"): upcoming events, past performances and category filters, with
/// loading, offline, error and empty states. Only public, published events
/// appear; none are published yet, so client builds show the empty state.
/// Registration/RSVP is not offered: its rules are not defined.
class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    this.onBookDemo,
    this.onEventSelected,
    this.onViewBranches,
    this.onViewCommunity,
    this.repository = const BundledEventRepository(),
    this.today,
  });

  final VoidCallback? onBookDemo;
  final ValueChanged<AcademyEvent>? onEventSelected;

  /// Empty state: a way to the branches, where events happen.
  final VoidCallback? onViewBranches;

  /// "Community" in the empty card (canonical Figma 12723:1673).
  final VoidCallback? onViewCommunity;
  final EventRepository repository;

  /// Defaults to now; injectable for tests.
  final DateTime? today;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  EventCategory? _filter;

  @override
  Widget build(BuildContext context) => BrandPage(
    title: 'Events',
    subtitle: 'Academy events and workshops.',
    children: <Widget>[
      AsyncContent<List<AcademyEvent>>(
        load: widget.repository.publicEvents,
        builder: _content,
      ),
    ],
  );

  Widget _content(BuildContext context, List<AcademyEvent> all) {
    final List<AcademyEvent> visible = <AcademyEvent>[
      for (final AcademyEvent e in all)
        if (DraftContent.visible(context, verified: e.verified)) e,
    ];
    if (visible.isEmpty) {
      return BrandEmptyState(
        title: 'No upcoming events yet',
        message:
            'Events and workshops appear here as the academy announces '
            'them. Until then, meet us at a branch or hear a class.',
        actionLabel: widget.onBookDemo == null
            ? null
            : 'Book a Free Demo Class',
        onAction: widget.onBookDemo,
        demoAction: true,
        secondaryLabel: widget.onViewBranches == null ? null : 'See branches',
        onSecondary: widget.onViewBranches,
        thirdLabel: widget.onViewCommunity == null ? null : 'Community',
        onThird: widget.onViewCommunity,
      );
    }
    final DateTime today = widget.today ?? DateTime.now();
    final List<EventCategory> categories = <EventCategory>[
      for (final EventCategory c in EventCategory.values)
        if (visible.any((AcademyEvent e) => e.category == c)) c,
    ];
    final List<AcademyEvent> shown = <AcademyEvent>[
      for (final AcademyEvent e in visible)
        if (_filter == null || e.category == _filter) e,
    ];
    int byDate(AcademyEvent a, AcademyEvent b) =>
        (a.day ?? DateTime(9999)).compareTo(b.day ?? DateTime(9999));
    final List<AcademyEvent> upcoming =
        shown.where((AcademyEvent e) => e.isUpcoming(today)).toList()
          ..sort(byDate);
    final List<AcademyEvent> past =
        shown.where((AcademyEvent e) => !e.isUpcoming(today)).toList()
          ..sort((AcademyEvent a, AcademyEvent b) => byDate(b, a));

    Widget card(AcademyEvent e) =>
        EventCard(event: e, onTap: () => widget.onEventSelected?.call(e));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (categories.length > 1) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          _Filters(
            categories: categories,
            selected: _filter,
            onSelected: (EventCategory? c) => setState(() => _filter = c),
          ),
        ],
        const SizedBox(height: SvSpace.s20),
        const SectionHeader(title: 'Upcoming'),
        if (upcoming.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              'No upcoming events right now.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ...upcoming.map(card),
        if (past.isNotEmpty) ...<Widget>[
          const SizedBox(height: SvSpace.s32),
          const SectionHeader(title: 'Past performances & highlights'),
          ...past.map(card),
        ],
      ],
    );
  }
}

/// All + one chip per category present (Course Directory chip style).
class _Filters extends StatelessWidget {
  const _Filters({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<EventCategory> categories;
  final EventCategory? selected;
  final ValueChanged<EventCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    Widget chip(String label, EventCategory? value) {
      final bool on = value == selected;
      return Padding(
        padding: const EdgeInsets.only(right: SvSpace.s8),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => onSelected(value),
          showCheckmark: false,
          shape: const StadiumBorder(),
          side: BorderSide.none,
          backgroundColor: scheme.surfaceContainer,
          selectedColor: scheme.primary,
          labelStyle: text.labelMedium?.copyWith(
            color: on ? scheme.onPrimary : scheme.primary,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          chip('All', null),
          for (final EventCategory c in categories) chip(c.label, c),
        ],
      ),
    );
  }
}
