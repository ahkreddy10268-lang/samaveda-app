import 'package:flutter/foundation.dart';

import '../../../core/content/media_ref.dart';
import '../../../core/content/pending.dart';
import '../domain/academy_event.dart';

/// Academy events.
///
/// No event is approved yet, so client builds show the Events empty state.
/// The entries below are Figma sample content (Guest › 06 — Community &
/// Events; final User flow screens › screen-events), kept unverified so the
/// designs can be reviewed with `--dart-define=CONTENT_REVIEW=true`. Figma
/// disagrees with itself (Thyagaraja Aradhana is "Oct 24" in Community and
/// "December 24, 2024" in Event Details); none of it is academy fact.
/// To publish a real event: add it with `verified: true` and verified
/// details.
abstract final class EventCatalog {
  // Samples are compiled out of release builds, not only hidden.
  static const List<AcademyEvent> events = kReleaseMode
      ? <AcademyEvent>[]
      : <AcademyEvent>[
          AcademyEvent(
            id: 'figma-thyagaraja-aradhana',
            title: 'Thyagaraja Aradhana Festival',
            image: MediaRef(
              assetPath: 'assets/reference/figma/event_aradhana.jpg',
              semanticLabel: '',
            ),
            category: EventCategory.festival,
            date: Pending((2024, 12, 24)),
            time: Pending('6:00 PM onwards'),
            venue: Pending('Ravindra Bharathi Auditorium'),
            about: Pending(
              'Join SaMaVeDa Music Academy in celebrating the 176th Thyagaraja '
              'Aradhana. Disciples and legendary maestros gather to render the '
              'famous Pancharatna Kritis in sacred homage.',
            ),
            highlights: Pending(<String>[
              'Group rendering of Pancharatna Kritis by 100+ musicians.',
              'Solo concert debut by top prodigy students of our academy.',
              'Interactive panel on Raga structures and math rhythms in Carnatic.',
            ]),
            performers: Pending(<(String, String)>[
              ('Vocal teacher 1 (VT-01)', 'Chitravina Master'),
              ('Vocal teacher 2 (VT-02)', 'Senior Vocalist'),
            ]),
          ),
          AcademyEvent(
            id: 'figma-saraswati-puja-recital',
            title: 'Saraswati Puja Recital',
            category: EventCategory.recital,
            date: Pending((2024, 11, 8)),
            venue: Pending('Gachibowli Temple Sabha Hall'),
            branchId: 'gachibowli',
          ),
          AcademyEvent(
            id: 'figma-annual-day',
            title: 'Annual Day Performance Showcase',
            category: EventCategory.sabha,
            date: Pending((2024, 8, 15)),
            venue: Pending('Gachibowli Grand Auditorium'),
          ),
          AcademyEvent(
            id: 'figma-raga-deepika',
            title: 'Raga Deepika Masterclass',
            category: EventCategory.workshop,
            date: Pending((2024, 7, 26)),
          ),
        ];

  static AcademyEvent? byId(String id) {
    for (final AcademyEvent e in events) {
      if (e.id == id) return e;
    }
    return null;
  }
}
