/// What an FAQ answer's button does.
enum FaqAction { call, demo, watch }

/// Frequently Asked Questions — Google Stitch G33, as-is, plus two
/// answers from the owner's 2026-12-18 brief (marked below) and WhatsApp
/// and email added to "How can I contact the academy?".
typedef FaqStitch = ({
  String id,
  String category,
  String question,
  String answer,
  FaqAction? action,
});

abstract final class FaqStitchContent {
  static const List<String> categories = <String>[
    'All',
    'Courses',
    'Branches & Timings',
    'Demo Requests',
    'First Visit',
    'General',
  ];

  static const List<FaqStitch> all = <FaqStitch>[
    (
      id: 'q1',
      category: 'Courses',
      question: 'What can I learn at SaMaVeDa?',
      answer:
          'The known learning offerings include Vocal, Violin and Keyboard. '
          'Contact the academy for current arrangements and availability.',
      action: null,
    ),
    (
      id: 'q2',
      category: 'Courses',
      question: 'Do you offer both vocal and instrumental learning?',
      answer:
          "The academy's supplied learning information includes Vocal, Violin "
          'and Keyboard. You can explore these offerings in the Courses '
          'section.',
      action: null,
    ),
    (
      id: 'q3',
      category: 'Courses',
      question: 'Can beginners explore music learning?',
      answer:
          'You can explore the courses and use the Music Finder to discover a '
          'possible starting direction. The academy can help discuss suitable '
          'learning arrangements.',
      action: null,
    ),
    (
      id: 'q5',
      category: 'Courses',
      question: 'Can I explore course options before requesting a demo?',
      answer:
          'Yes. You can browse the course directory, view course information '
          "and explore the academy's branches before submitting a demo "
          'request.',
      action: null,
    ),
    (
      id: 'q6',
      category: 'Branches & Timings',
      question: "Where are SaMaVeDa's branches located?",
      answer:
          'The academy has supplied locations in Nallagandla, Kondapur, '
          'Madinaguda, Miyapur (Mayuri Nagar) and Gachibowli. Visit the '
          'Branches section for their addresses and Google Maps directions.',
      action: null,
    ),
    (
      id: 'q7',
      category: 'Branches & Timings',
      question: 'How can I check the class timings?',
      answer:
          'Each branch has its own weekly schedule. Visit the Branch Details '
          'section to view the supplied timings.',
      action: null,
    ),
    (
      id: 'q8',
      category: 'Branches & Timings',
      question: 'Can I choose a convenient branch?',
      answer:
          'Yes. Explore all five branch locations and compare the supplied '
          'weekly class schedules before requesting a demo.',
      action: null,
    ),
    (
      id: 'q9',
      category: 'Branches & Timings',
      question: 'How can I contact the academy?',
      // Owner 2026-12-18: WhatsApp and email added to Stitch's answer.
      answer:
          'Call or WhatsApp the academy at 9866513521, or email '
          'contact@saamavedamusicacademy.in.',
      action: FaqAction.call,
    ),
    (
      id: 'q10',
      category: 'Branches & Timings',
      question: 'Are all instruments taught at every branch?',
      answer:
          'Vocal, Violin and Keyboard are included in the supplied branch '
          'schedules. The instruments and timings differ by branch. Check '
          "each branch's detailed schedule before making an enquiry.",
      action: null,
    ),
    (
      id: 'q11',
      category: 'Demo Requests',
      question: 'How can I request a free demo?',
      answer:
          'Choose a learning offering, select a branch and a suitable listed '
          'session, then provide your contact details to submit a request.',
      action: FaqAction.demo,
    ),
    (
      id: 'q12',
      category: 'Demo Requests',
      question: 'Does submitting a demo request confirm my visit?',
      answer:
          'No. Submitting a request does not confirm a visit. The academy will '
          'review your request and respond.',
      action: null,
    ),
    (
      id: 'q13',
      category: 'Demo Requests',
      question: 'What happens after I submit a request?',
      answer:
          'Your request is submitted for academy review. The academy will need '
          'to respond before your visit can be treated as confirmed.',
      action: null,
    ),
    (
      id: 'q14',
      category: 'Demo Requests',
      question: 'What if I cannot find a suitable time?',
      answer:
          'Please contact the academy at 9866513521 to discuss your preferred '
          'timing.',
      action: null,
    ),
    (
      id: 'q15',
      category: 'First Visit',
      question: 'What should I know before visiting a branch?',
      answer:
          'Check the branch address and supplied weekly class timings. You can '
          'also contact the academy before travelling.',
      action: null,
    ),
    (
      id: 'q16',
      category: 'First Visit',
      question: 'Can a parent accompany a child?',
      answer:
          'Parents and guardians can contact the academy at 9866513521 to '
          "discuss arrangements for a child's first visit.",
      action: null,
    ),
    (
      id: 'q17',
      category: 'First Visit',
      question: 'Should I contact the academy before visiting?',
      answer:
          'Yes. A demo request is not a confirmed visit. Contact the academy '
          'to clarify arrangements before travelling.',
      action: null,
    ),
    (
      id: 'q18',
      category: 'General',
      question: 'How do I find the nearest academy location?',
      answer:
          'Explore the five branch locations and open the relevant Google Maps '
          'destination from the Branch Details screen.',
      action: null,
    ),
    (
      id: 'q19',
      category: 'General',
      question: "How can I learn more about the academy's musical activities?",
      answer:
          'Explore the Gallery, Community and Events sections to discover '
          'musical traditions and illustrative learning experiences.',
      action: null,
    ),
    // Owner 2026-12-18: official YouTube channel and website sheets.
    (
      id: 'o1',
      category: 'General',
      question: "Where can I watch the academy's performances and lessons?",
      answer:
          'On the official SaMaVeDa YouTube channel, @saamavedamusicacademy. '
          'Open Watch & Practise to browse its videos, playlists and Shorts.',
      action: FaqAction.watch,
    ),
    (
      id: 'o2',
      category: 'General',
      question: 'Is there practice material I can use at home?',
      answer:
          'Yes. Sarali, Janta, Dhatu and Upper Sthayi Swaras and the Saptha '
          'Thala Alankaras are shared as practice sheets in Watch & Practise.',
      action: FaqAction.watch,
    ),
  ];
}
