import '../../../core/content/audience.dart';
import '../domain/academy_event.dart';
import 'event_catalog.dart';

/// Guest-facing source of academy events.
///
/// Returns PUBLIC events only. Student- and alumni-only events belong to a
/// separate authenticated source (future Student/Parent experiences).
abstract interface class EventRepository {
  Future<List<AcademyEvent>> publicEvents();
}

/// Events bundled with the app (no backend yet).
class BundledEventRepository implements EventRepository {
  const BundledEventRepository([this.events = EventCatalog.events]);

  final List<AcademyEvent> events;

  @override
  Future<List<AcademyEvent>> publicEvents() async => <AcademyEvent>[
    for (final AcademyEvent e in events)
      if (e.audience == Audience.public) e,
  ];
}
