import 'package:flutter/foundation.dart';

import '../../../core/content/audience.dart';
import '../../../core/content/media_ref.dart';
import '../../../core/content/pending.dart';

/// Kinds of academy events (used for filtering and the hero label).
enum EventCategory {
  sabha('Sabha'),
  festival('Festival'),
  recital('Recital'),
  workshop('Workshop'),
  competition('Competition');

  const EventCategory(this.label);
  final String label;
}

/// An academy event. [verified] publishes the event itself (title,
/// category); each detail carries its own [Pending] flag. Unverified events
/// and details appear only in content-review builds, framed as Draft.
@immutable
class AcademyEvent {
  const AcademyEvent({
    required this.id,
    required this.title,
    required this.category,
    this.verified = false,
    this.audience = Audience.public,
    this.date,
    this.time,
    this.venue,
    this.branchId,
    this.about,
    this.highlights,
    this.performers,
    this.image,
  });

  final String id;
  final String title;
  final EventCategory category;
  final bool verified;
  final Audience audience;

  /// Day of the event as (year, month, day); decides upcoming vs past.
  final Pending<(int, int, int)>? date;
  final Pending<String>? time;
  final Pending<String>? venue;

  /// Branch hosting the event, when it is held at one (pre-selects booking).
  final String? branchId;
  final Pending<String>? about;
  final Pending<List<String>>? highlights;

  /// Performer name and role. Real people: publish only with consent.
  final Pending<List<(String, String)>>? performers;

  /// Approved event photograph; null shows the brand backdrop.
  final MediaRef? image;

  /// Upcoming unless the date is known and before [today].
  bool isUpcoming(DateTime today) {
    final DateTime? d = day;
    return d == null ||
        !d.isBefore(DateTime(today.year, today.month, today.day));
  }

  DateTime? get day => switch (date?.value) {
    (final int y, final int m, final int d) => DateTime(y, m, d),
    null => null,
  };
}
