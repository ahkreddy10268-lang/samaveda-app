import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../guest_home/domain/guest_home_content.dart';
import '../../../guest_home/presentation/widgets/course_card.dart';
import '../../domain/course.dart';

/// Horizontal row of the approved Guest Home course cards, edge to edge.
class CourseCarousel extends StatelessWidget {
  const CourseCarousel({
    super.key,
    required this.courses,
    required this.onCourseSelected,
  });

  final List<Course> courses;
  final ValueChanged<Course> onCourseSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenMargin),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < courses.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpace.m),
              CourseCard(
                course: CourseSummary(
                  id: courses[i].id,
                  title: courses[i].name,
                  image: courses[i].cardImage,
                ),
                onTap: () => onCourseSelected(courses[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
