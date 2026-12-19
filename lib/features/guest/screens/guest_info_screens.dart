import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_lockup.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_page.dart';
import '../data/figma_drafts.dart';
import 'figma_draft_views.dart';

/// Original Guest frames from Figma page "Guest" (`12215:14251`), section
/// 07 — About & Info, 06 (gallery) and 10 (404). The layouts follow the
/// frames; content the academy has not approved (testimonials, phone,
/// email, office hours, FAQ answers, legal text, photos) is replaced by an
/// honest pending line instead of being shown as fact (D74).

/// Figma `screen-testimonials` (`12652:21776`): the student quotes, names
/// and ratings are not approved, so the frame shows its empty state.
class TestimonialsScreen extends StatelessWidget {
  const TestimonialsScreen({super.key});

  @override
  Widget build(BuildContext context) => FigmaDraftViews.on(context)
      ? DetailPage(
          title: 'What Our Students Say',
          subtitle: FigmaDrafts.testimonialsSubtitle,
          children: const <Widget>[
            SizedBox(height: AppSpace.xl),
            TestimonialsDraft(),
          ],
        )
      : const DetailPage(
          title: 'What Our Students Say',
          subtitle: 'Stories from students and families at the academy.',
          children: <Widget>[
            BrandEmptyState(
              icon: Icons.format_quote_outlined,
              title: 'Stories coming soon',
              message:
                  'Student and family stories will appear here once the academy '
                  'approves them.',
            ),
          ],
        );
}

/// Figma `screen-404` (`12652:22624`): unknown destinations. Logo bar with
/// close, icon tile, message, full-width Go to Home, Contact Support.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.onHome, this.onContact});

  final VoidCallback onHome;

  /// Opens Contact Us; the link is hidden when null.
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: BrandLockup(
                      name: 'SaMaVeDa Music Academy',
                      color: scheme.primary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: onHome,
                    icon: Icon(Icons.close, color: scheme.primary),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    Icons.explore_off_outlined,
                    size: 40,
                    color: scheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Semantics(
                header: true,
                child: Text(
                  'Page Not Found',
                  textAlign: TextAlign.center,
                  style: text.displaySmall?.copyWith(color: scheme.primary),
                ),
              ),
              const SizedBox(height: AppSpace.s),
              Text(
                "The page you're looking for doesn't exist or has been moved.",
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                onPressed: onHome,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Go to Home'),
              ),
              if (onContact case final VoidCallback contact)
                TextButton(
                  onPressed: contact,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTokens.of(context).link,
                    minimumSize: const Size(48, 48),
                    textStyle: text.labelLarge?.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: const Text('Contact Support'),
                ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
