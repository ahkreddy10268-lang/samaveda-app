import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/replaceable_image.dart';
import '../../domain/guest_home_content.dart';

/// Figma featured-course card: 220 pt wide, 110 pt image, 16 pt radius,
/// sand fill with a 1 pt white border. The description line appears only
/// when approved copy exists.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course, required this.onTap});

  final CourseSummary course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppTokens tokens = AppTokens.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String? description = course.description;
    final BorderRadius radius = BorderRadius.circular(AppRadius.lg);

    return SizedBox(
      width: AppSize.courseCardWidth,
      child: Semantics(
        container: true,
        button: true,
        label: description == null
            ? '${course.title} course'
            : '${course.title} course. $description',
        child: Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: tokens.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: AppSize.courseImageHeight,
                    child: ReplaceableImage(media: course.image),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.m),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          course.title,
                          style: text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (description != null) ...<Widget>[
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            description,
                            style: text.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
