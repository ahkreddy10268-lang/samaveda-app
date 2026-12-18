import 'package:material_ui/material_ui.dart';

import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../courses/domain/course.dart';
import '../../courses/presentation/courses_screen.dart';
import '../data/branch_catalog.dart';
import '../data/branch_stitch.dart';
import '../domain/branch.dart';
import 'branches_screen.dart';

/// Branch Details — Google Stitch G25: studio photo (marked illustrative),
/// address, weekly class schedule, call, Google Maps, the free-demo card
/// and the other branches.
class BranchDetailScreen extends StatelessWidget {
  const BranchDetailScreen({
    super.key,
    required this.branch,
    required this.onBack,
    required this.onBookDemo,
    required this.onCourseSelected,
    required this.onBranchSelected,
    this.onAllBranches,
  });

  static const String bookDemoLabel = 'Request a Free Demo';

  final Branch branch;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;

  /// Kept for callers; Stitch G25 names no courses.
  final ValueChanged<Course> onCourseSelected;
  final ValueChanged<Branch> onBranchSelected;
  final VoidCallback? onAllBranches;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final BranchStitch? s = BranchStitchContent.of(branch.id);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s32,
          ),
          children: <Widget>[
            BackLogoBar(onBack: onBack),
            const SizedBox(height: SvSpace.s12),
            if (s != null)
              SvEntrance(
                index: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SvRadius.x2l),
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          s.image,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                        Positioned(
                          right: SvSpace.s12,
                          bottom: SvSpace.s12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SvSpace.s8,
                              vertical: SvSpace.s4,
                            ),
                            decoration: ShapeDecoration(
                              color: c.scrim.withValues(alpha: 0.75),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'Illustrative studio preview',
                              style: SvType.caption.copyWith(
                                color: SvColors.light.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: SvSpace.s20),
            Semantics(
              header: true,
              child: Text(
                s?.name ?? branch.name,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            if (s != null) ...<Widget>[
              const SizedBox(height: SvSpace.s8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.location_on_outlined, size: 18, color: c.accent),
                  const SizedBox(width: SvSpace.s4),
                  Expanded(
                    child: Text(
                      s.address,
                      style: SvType.body.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s20),
              _Card(
                icon: Icons.calendar_month_outlined,
                title: 'Weekly Class Schedule',
                children: <Widget>[
                  for (final (String day, List<(String, String)> items)
                      in s.schedule) ...<Widget>[
                    Text(day, style: SvType.overline.copyWith(color: c.accent)),
                    const SizedBox(height: SvSpace.s4),
                    for (final (String time, String detail) in items)
                      Container(
                        margin: const EdgeInsets.only(bottom: SvSpace.s4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: SvSpace.s8,
                          vertical: SvSpace.s4,
                        ),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(SvRadius.sm),
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(
                              time,
                              style: SvType.label.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: SvSpace.s8),
                            Expanded(
                              child: Text(
                                detail,
                                textAlign: TextAlign.end,
                                style: SvType.caption.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: SvSpace.s8),
                  ],
                  Divider(height: SvSpace.s8, color: c.divider),
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    'Class timings are displayed as shared by the academy. '
                    'Please contact the academy to confirm current '
                    'arrangements.',
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s16),
              _Card(
                icon: Icons.call_outlined,
                title: 'Contact the Academy',
                children: <Widget>[
                  Text(
                    BranchStitchContent.phone,
                    style: SvType.title.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: SvSpace.s12),
                  _SoftPill(
                    label: 'Call Academy',
                    icon: Icons.call_outlined,
                    onTap: () => callAcademy(context),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s16),
              _Card(
                title: 'Find This Branch',
                muted: true,
                children: <Widget>[
                  Text(
                    s.address,
                    style: SvType.caption.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: SvSpace.s12),
                  SvPill(
                    label: 'Open in Google Maps',
                    style: SvPillStyle.outlined,
                    icon: Icons.map_outlined,
                    onPressed: () => ExternalLinks.open(
                      context,
                      Uri.parse(s.mapsUrl),
                      failure: 'Could not open Google Maps.',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: SvSpace.s16),
            BeginJourneyCard(
              label: bookDemoLabel,
              body:
                  'Interested in learning at this location? Request a free '
                  'demo to start a conversation with the academy.',
              note:
                  'Submitting a request does not confirm a visit. The academy '
                  'will review your request and respond.',
              onRequest: onBookDemo,
            ),
            const SizedBox(height: SvSpace.s24),
            Semantics(
              header: true,
              child: Text(
                'Explore Other Branches',
                style: SvType.h2.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            for (final BranchStitch o in BranchStitchContent.all)
              if (o.id != branch.id)
                if (BranchCatalog.byId(o.id) case final Branch other)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SvSpace.s12),
                    child: SvNavRow(
                      title: o.name,
                      subtitle: o.address,
                      iconData: Icons.location_on_outlined,
                      onTap: () => onBranchSelected(other),
                    ),
                  ),
            if (onAllBranches case final VoidCallback all) ...<Widget>[
              const SizedBox(height: SvSpace.s4),
              _SoftPill(label: 'All Branches', onTap: all, muted: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.children,
    this.icon,
    this.muted = false,
  });

  final String title;
  final IconData? icon;
  final bool muted;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final IconData? i = icon;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: muted ? c.surface : c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (i != null) ...<Widget>[
                Icon(i, size: 18, color: c.accent),
                const SizedBox(width: SvSpace.s8),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SvType.h2.copyWith(color: c.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          ...children,
        ],
      ),
    );
  }
}

/// Full-width soft pill: gold-cream (Call Academy) or sand (All Branches).
class _SoftPill extends StatelessWidget {
  const _SoftPill({
    required this.label,
    required this.onTap,
    this.icon,
    this.muted = false,
  });

  final String label;
  final IconData? icon;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final IconData? i = icon;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: muted ? c.surface : c.iconTile,
          shape: StadiumBorder(
            side: BorderSide(color: muted ? c.divider : c.iconTile),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () {
              SvHaptics.light();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SvTarget.min),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (i != null) ...<Widget>[
                    Icon(i, size: 18, color: c.primary),
                    const SizedBox(width: SvSpace.s8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: SvType.label.copyWith(
                        color: muted ? c.textPrimary : c.primary,
                      ),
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
