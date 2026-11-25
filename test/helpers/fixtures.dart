import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/features/guest_home/data/guest_home_content_source.dart';
import 'package:hemanthreddy/features/guest_home/domain/guest_home_content.dart';

/// LAYOUT FIXTURE — not academy content.
///
/// Fills the sections that stay hidden until content is verified, with text
/// of similar length to the Figma frame, so the full layout can be checked
/// against the design. Every string says it is a sample. Never ship this.
final GuestHomeContent fullLayoutFixture = GuestHomeContent(
  brandName: GuestHomeContentSource.approved.brandName,
  hero: GuestHomeContentSource.approved.hero,
  featuredCourses: const <CourseSummary>[
    CourseSummary(
      id: 'vocal',
      title: 'Vocal',
      description: 'Sample description for layout review, two lines long.',
      image: MediaRef(
        assetPath: 'assets/reference/course_vocal.png',
        semanticLabel: '',
      ),
    ),
    CourseSummary(
      id: 'violin',
      title: 'Violin',
      description: 'Sample description for layout review, two lines long.',
      image: MediaRef(
        assetPath: 'assets/reference/course_violin.png',
        semanticLabel: '',
      ),
    ),
    CourseSummary(
      id: 'keyboard',
      title: 'Keyboard',
      description: 'Sample description for layout review, two lines long.',
      image: MediaRef(
        assetPath: 'assets/reference/course_keyboard.png',
        semanticLabel: '',
      ),
    ),
  ],
  highlights: const <Highlight>[
    Highlight(
      title: 'Sample highlight one',
      body: 'Sample body text for layout review only, about two lines long.',
      icon: HighlightIcon.star,
    ),
    Highlight(
      title: 'Sample highlight two',
      body: 'Sample body text for layout review only, about two lines long.',
      icon: HighlightIcon.curriculum,
    ),
    Highlight(
      title: 'Sample highlight three',
      body: 'Sample body text for layout review only, about two lines long.',
      icon: HighlightIcon.star,
    ),
  ],
  faculty: const <FacultyMember>[
    FacultyMember(id: 'sample-1', name: 'Sample Name', role: 'Sample role'),
    FacultyMember(id: 'sample-2', name: 'Sample Name', role: 'Sample role'),
    FacultyMember(id: 'sample-3', name: 'Sample Name', role: 'Sample role'),
  ],
);
