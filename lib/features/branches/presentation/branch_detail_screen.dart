import 'package:material_ui/material_ui.dart';

import '../../../core/content/pending.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/brand_backdrop.dart';
import '../../../core/widgets/detail_scaffold.dart';
import '../../../core/widgets/draft_content.dart';
import '../../../core/widgets/section_header.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/branch_catalog.dart';
import '../domain/branch.dart';
import '../../../core/platform/external_links.dart';

/// Branch detail (Figma `screen-branch-detail`, node 12652:21451).
///
/// Always shown: hero, academy courses, the other branches and the sticky
/// "Book a Free Demo Class". Address, phone, hours and the courses taught at
/// this branch appear once their [Pending] flag is verified; until then only
/// content-review builds show them, inside a Draft frame. Maps opens the
/// confirmed locality until an exact address is verified.
class BranchDetailScreen extends StatelessWidget {
  const BranchDetailScreen({
    super.key,
    required this.branch,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
    required this.onBranchSelected,
  });

  static const String bookDemoLabel = 'Book a Free Demo Class';

  final Branch branch;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final ValueChanged<Course> onCourseSelected;
  final ValueChanged<Branch> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Pending<List<String>>? offered = branch.coursesOffered;
    final bool branchCourses = offered != null && offered.verified;
    final List<Course> courses = branchCourses
        ? <Course>[
            for (final String id in offered.value) ?CourseCatalog.byId(id),
          ]
        : CourseCatalog.courses;

    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          // Full width so headings and rows start at the left margin.
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    return DetailScaffold(
      ctaLabel: bookDemoLabel,
      onCta: onBookDemo,
      demoCta: true,
      slivers: <Widget>[
        // Figma `branch-hero`: 220 pt. Brand backdrop until a real photo is
        // approved.
        SliverToBoxAdapter(
          child: DetailHero(
            media: branch.photo,
            backdrop: branch.photo == null
                ? BrandBackdrop(
                    seed: BranchCatalog.indexOf(branch),
                    alignment: const Alignment(0.9, -0.3),
                    mandalaScale: 1.5,
                  )
                : null,
            label: 'Branch',
            title: branch.title,
            height: 220,
            backTooltip: 'Back',
            onBack: onBack,
          ),
        ),
        SliverList.list(
          children: <Widget>[
            _VisitDetails(branch: branch, padded: padded),
            const SizedBox(height: AppSpace.xxl),
            padded(
              SectionHeader(
                title: branchCourses
                    ? 'Courses Offered Here'
                    : 'Explore our courses',
              ),
            ),
            if (!branchCourses) ...<Widget>[
              const SizedBox(height: AppSpace.xs),
              padded(
                Text(
                  'Courses offered across SaMaVeDa Music Academy.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.m),
            // Figma course chips; each opens its course.
            padded(
              Wrap(
                spacing: AppSpace.s,
                runSpacing: AppSpace.s,
                children: <Widget>[
                  for (final Course c in courses)
                    ActionChip(
                      label: Text(c.name),
                      onPressed: () => onCourseSelected(c),
                      shape: const StadiumBorder(),
                      side: BorderSide.none,
                      backgroundColor: scheme.surfaceContainer,
                      labelStyle: text.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
            ),
            if (offered != null && !offered.verified)
              padded(
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.l),
                  child: _OfferedDraft(ids: offered.value),
                ),
              ),
            const SizedBox(height: AppSpace.xxl),
          ],
        ),
      ],
    );
  }
}

/// Visit the branch: always a Maps action for the confirmed locality; the
/// exact address, directions and a tappable phone appear only once the
/// academy verifies them (in content-review builds the unverified values
/// show inside a Draft frame, never as links).
class _VisitDetails extends StatelessWidget {
  const _VisitDetails({required this.branch, required this.padded});

  final Branch branch;
  final Widget Function(Widget) padded;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Widget> rows = <Widget>[];
    final List<Widget> hours = <Widget>[];
    final Pending<String>? address = branch.fullAddress ?? branch.shortAddress;
    final String? verifiedAddress = address != null && address.verified
        ? address.value
        : null;
    final Pending<String>? phone = branch.phone;
    // The locality is confirmed; the street address is not (yet).
    final String area = '${branch.name}, Hyderabad';

    void add(
      List<Widget> into,
      Pending<String>? field,
      Widget Function(String) build,
    ) {
      if (field == null) return;
      if (!DraftContent.visible(context, verified: field.verified)) return;
      into.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s),
          child: DraftContent(
            verified: field.verified,
            child: build(field.value),
          ),
        ),
      );
    }

    if (verifiedAddress != null) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s),
          child: _IconLine(
            icon: Icons.location_on_outlined,
            text: verifiedAddress,
          ),
        ),
      );
    } else {
      // The design's text, shown exactly but marked: Figma frames give
      // different addresses, so Maps uses only the confirmed area (D52).
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (address != null) ...<Widget>[
                _IconLine(
                  icon: Icons.location_on_outlined,
                  text: address.value,
                ),
                if (!DraftContent.visible(context)) ...<Widget>[
                  const SizedBox(height: AppSpace.xs),
                  const HomeTag('Address awaiting academy confirmation'),
                ],
                const SizedBox(height: AppSpace.s),
              ],
              if (!DraftContent.visible(context))
                Text(
                  'Until the academy confirms the address, Maps opens the '
                  '$area area.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      );
    }
    if (phone != null && phone.verified) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s),
          child: TextButton.icon(
            onPressed: () => ExternalLinks.open(
              context,
              ExternalLinks.phone(phone.value),
              failure: "Couldn't open the phone app.",
            ),
            icon: const Icon(Icons.phone_outlined, size: 18),
            label: Text(phone.value),
          ),
        ),
      );
    } else {
      add(
        rows,
        phone,
        (String v) => _IconLine(icon: Icons.phone_outlined, text: v),
      );
    }
    add(
      hours,
      branch.weekdayHours,
      (String v) => _IconLine(icon: Icons.schedule_outlined, text: v),
    );
    add(
      hours,
      branch.sundayNote,
      (String v) => Text(
        v,
        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );

    return padded(
      Padding(
        padding: const EdgeInsets.only(top: AppSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SectionHeader(title: 'Location & Details'),
            ...rows,
            const SizedBox(height: AppSpace.l),
            _MapCard(
              onOpen: () => ExternalLinks.open(
                context,
                ExternalLinks.mapsSearch(
                  verifiedAddress == null
                      ? area
                      : 'SaMaVeDa Music Academy, $verifiedAddress',
                ),
                failure: "Couldn't open Maps on this device.",
              ),
            ),
            if (verifiedAddress != null) ...<Widget>[
              const SizedBox(height: AppSpace.m),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: () => ExternalLinks.open(
                    context,
                    ExternalLinks.mapsDirections(verifiedAddress),
                    failure: "Couldn't open Maps on this device.",
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 18),
                  label: const Text('Get directions'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.xxl),
            const SectionHeader(title: 'Academy Hours'),
            if (hours.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s),
                child: Text(
                  'Hours are being confirmed by the academy.',
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...hours,
          ],
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: AppSpace.s),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Review builds only: Figma's per-branch course list, awaiting
/// verification.
class _OfferedDraft extends StatelessWidget {
  const _OfferedDraft({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final String names = <String>[
      for (final String id in ids) ?CourseCatalog.byId(id)?.name,
    ].join(', ');
    return DraftContent(
      child: Text(
        'Courses taught at this branch: $names',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// Abstract map illustration for the branch locality: roads and a pin on a
/// blush tile. It is decoration (no street names, no true position), so it
/// shows nothing the academy has not confirmed; the Maps button opens the
/// real map.
class _MapCard extends StatelessWidget {
  const _MapCard({required this.onOpen});

  final VoidCallback onOpen;

  static const String openLabel = 'Open in Google Maps';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg + 4),
      child: SizedBox(
        height: 132,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _MapPainter(
                    road: scheme.surface,
                    ground: scheme.surfaceContainerHigh,
                    block: scheme.surfaceContainer,
                    pin: scheme.primary,
                  ),
                ),
              ),
            ),
            FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                shape: const StadiumBorder(),
              ),
              child: const Text(openLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.road,
    required this.ground,
    required this.block,
    required this.pin,
  });

  final Color road;
  final Color ground;
  final Color block;
  final Color pin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final Paint blocks = Paint()..color = block;
    for (double x = 8; x < size.width; x += 64) {
      for (double y = 8; y < size.height; y += 44) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 52, 32),
            const Radius.circular(6),
          ),
          blocks,
        );
      }
    }
    final Paint roads = Paint()
      ..color = road
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.62)
        ..quadraticBezierTo(
          size.width * 0.4,
          size.height * 0.3,
          size.width,
          size.height * 0.5,
        ),
      roads,
    );
    canvas.drawLine(
      Offset(size.width * 0.62, 0),
      Offset(size.width * 0.5, size.height),
      roads,
    );
    final Offset c = Offset(size.width * 0.58, size.height * 0.42);
    canvas.drawCircle(
      c.translate(0, 14),
      7,
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawCircle(c, 13, Paint()..color = pin);
    canvas.drawCircle(c, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.road != road || old.ground != ground || old.block != block;
}
