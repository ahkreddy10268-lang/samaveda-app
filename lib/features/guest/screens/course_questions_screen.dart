import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/data/course_catalog.dart';
import '../data/faq_stitch.dart';
import 'faq_screen.dart';

/// Course Questions — Google Stitch GU04: a tab per course and its
/// questions, one answer open at a time. Answers the academy has not
/// confirmed say so and point to the academy instead of guessing.
class CourseQuestionsScreen extends StatefulWidget {
  const CourseQuestionsScreen({
    super.key,
    required this.onBack,
    required this.onBookDemo,
    required this.onContact,
    this.courseId = 'vocal',
  });

  final VoidCallback onBack;
  final ValueChanged<String> onBookDemo;
  final VoidCallback onContact;
  final String courseId;

  static const String title = 'Course Questions';
  static const String pending = 'Academy confirmation needed';
  static const String unavailable =
      'Please contact the academy for the latest information about this '
      'course.';

  /// (id, question, confirmed answer or null) per course, from Stitch GU04.
  static const Map<String, List<(String, String, String?)>>
  questions = <String, List<(String, String, String?)>>{
    'vocal': <(String, String, String?)>[
      ('v1', 'What does Vocal learning at SaMaVeDa cover?', null),
      (
        'v2',
        'Which Hyderabad branches list Vocal classes?',
        'Vocal is listed at Nallagandla, Kondapur, Madinaguda, Miyapur '
            '(Mayuri Nagar), and Gachibowli. Online learning is also '
            'available for learners outside Hyderabad.',
      ),
      (
        'v3',
        'Can beginners start Vocal with a free demo?',
        'Yes. You can explore the Vocal course details and request a free '
            'demo to begin a conversation with the academy.',
      ),
      ('v4', 'What are the class fees, duration, and age eligibility?', null),
    ],
    'violin': <(String, String, String?)>[
      ('n1', 'What does Violin learning at SaMaVeDa cover?', null),
      (
        'n2',
        'Which Hyderabad branches list Violin classes?',
        'Violin is listed at Nallagandla, Kondapur, Madinaguda, Miyapur '
            '(Mayuri Nagar), and Gachibowli. Online learning is also '
            'available.',
      ),
      ('n3', 'Are instruments provided or should I bring my own violin?', null),
      ('n4', 'What are the class fees, duration, and age eligibility?', null),
    ],
    'keyboard': <(String, String, String?)>[
      ('k1', 'What does Keyboard learning at SaMaVeDa cover?', null),
      (
        'k2',
        'Which Hyderabad branches list Keyboard classes?',
        'Keyboard is listed at Nallagandla, Kondapur, Madinaguda, Miyapur '
            '(Mayuri Nagar), and Gachibowli. Online learning is also '
            'available.',
      ),
      ('k3', 'Are keyboards supplied at the branch or required at home?', null),
      (
        'k4',
        'What are the class fees, duration, and certification details?',
        null,
      ),
    ],
  };

  @override
  State<CourseQuestionsScreen> createState() => _CourseQuestionsScreenState();
}

class _CourseQuestionsScreenState extends State<CourseQuestionsScreen> {
  late String _course =
      CourseQuestionsScreen.questions.containsKey(widget.courseId)
      ? widget.courseId
      : 'vocal';
  late String? _open = CourseQuestionsScreen.questions[_course]!.first.$1;

  String get _name => CourseCatalog.byId(_course)?.name ?? _course;

  void _select(String id) => setState(() {
    SvHaptics.select();
    _course = id;
    _open = CourseQuestionsScreen.questions[id]!.first.$1;
  });

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            BackLogoBar(onBack: widget.onBack),
            const SizedBox(height: SvSpace.s16),
            Text(
              '$_name · Course Questions',
              style: SvType.label.copyWith(color: c.gold700),
            ),
            const SizedBox(height: SvSpace.s4),
            Semantics(
              header: true,
              child: Text(
                CourseQuestionsScreen.title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Common questions about $_name at SaMaVeDa Music Academy.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            Wrap(
              spacing: SvSpace.s8,
              children: <Widget>[
                for (final String id in CourseQuestionsScreen.questions.keys)
                  SvChoice(
                    label: CourseCatalog.byId(id)?.name ?? id,
                    selected: id == _course,
                    onTap: () => _select(id),
                  ),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            for (final (String id, String q, String? a)
                in CourseQuestionsScreen.questions[_course]!)
              Padding(
                padding: const EdgeInsets.only(bottom: SvSpace.s8),
                child: FaqTile(
                  faq: (
                    id: id,
                    category: _name,
                    question: q,
                    answer: a ?? CourseQuestionsScreen.unavailable,
                    action: a == null ? FaqAction.call : null,
                  ),
                  badge: a == null ? CourseQuestionsScreen.pending : null,
                  open: _open == id,
                  onToggle: () {
                    SvHaptics.select();
                    setState(() => _open = _open == id ? null : id);
                  },
                  onAction: () => callAcademy(context),
                ),
              ),
            const SizedBox(height: SvSpace.s16),
            BookingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Still have questions?',
                      style: SvType.h2.copyWith(color: c.primary),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Our academy team can share the latest course '
                    'arrangements, schedules, and details directly.',
                    style: SvType.body.copyWith(color: c.textSecondaryAa),
                  ),
                  const SizedBox(height: SvSpace.s12),
                  SvPill(
                    label: 'Call Academy',
                    icon: Icons.call_outlined,
                    onPressed: () => callAcademy(context),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  SvPill(
                    label: 'WhatsApp',
                    style: SvPillStyle.outlined,
                    icon: Icons.chat_outlined,
                    onPressed: () => ExternalLinks.open(
                      context,
                      AcademyChannels.whatsApp(
                        'Namaste SaMaVeDa Music Academy, I have a question '
                        'about the $_name course.',
                      ),
                      failure:
                          "Couldn't open WhatsApp. Call ${AcademyChannels.phone}.",
                    ),
                  ),
                  SvTextAction(
                    label:
                        'View all academy contact options & Hyderabad '
                        'branches',
                    onPressed: widget.onContact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            Container(
              padding: const EdgeInsets.all(SvSpace.s16),
              decoration: BoxDecoration(
                color: c.brandFill,
                borderRadius: BorderRadius.circular(SvRadius.x2l),
                boxShadow: SvShadow.elevated,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Ready to Try a Free Demo?',
                      style: SvType.h2.copyWith(color: c.onBrand),
                    ),
                  ),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    'Request a free demo with $_name preselected.',
                    style: SvType.caption.copyWith(color: c.onBrand),
                  ),
                  const SizedBox(height: SvSpace.s16),
                  SvPill(
                    label: 'Book a Free Demo',
                    style: SvPillStyle.gold,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => widget.onBookDemo(_course),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
