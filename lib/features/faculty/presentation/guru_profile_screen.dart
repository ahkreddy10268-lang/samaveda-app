import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/data/course_stitch.dart';
import '../../courses/domain/course.dart';
import '../data/guru_stitch.dart';
import 'faculty_screen.dart';

/// Guru Profile — Google Stitch G27 (editorial): maroon hero with an arch
/// portrait, a chip row to switch gurus in place, About, Teaching Approach,
/// the related course and the free-demo actions.
class GuruProfileScreen extends StatefulWidget {
  const GuruProfileScreen({
    super.key,
    required this.initial,
    required this.onBack,
    required this.onBookDemo,
    required this.onExploreCourses,
    this.onCourseSelected,
  });

  final GuruStitch initial;
  final VoidCallback onBack;
  final VoidCallback onBookDemo;
  final VoidCallback onExploreCourses;
  final ValueChanged<String>? onCourseSelected;

  @override
  State<GuruProfileScreen> createState() => _GuruProfileScreenState();
}

class _GuruProfileScreenState extends State<GuruProfileScreen> {
  late GuruStitch _guru = widget.initial;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final GuruStitch g = _guru;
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
            Row(
              children: <Widget>[
                BackLogoBar(onBack: widget.onBack),
                const SizedBox(width: SvSpace.s8),
                // The tag takes the leftover width and wraps at large text.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s12,
                        vertical: SvSpace.s4,
                      ),
                      decoration: ShapeDecoration(
                        color: c.iconTile,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        'GURU PROFILE',
                        style: SvType.overline.copyWith(color: c.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            AnimatedSwitcher(
              duration: SvMotion.of(context).medium,
              switchInCurve: SvMotion.emphasized,
              child: _Hero(key: ValueKey<String>(g.id), guru: g),
            ),
            const SizedBox(height: SvSpace.s12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final GuruStitch o in GuruStitchContent.all) ...<Widget>[
                    if (o != GuruStitchContent.all.first)
                      const SizedBox(width: SvSpace.s8),
                    _SwitchChip(
                      label: o.shortName,
                      selected: o.id == g.id,
                      onTap: () {
                        if (o.id == g.id) return;
                        SvHaptics.select();
                        setState(() => _guru = o);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
            AnimatedSwitcher(
              duration: SvMotion.of(context).medium,
              switchInCurve: SvMotion.emphasized,
              child: _Body(
                key: ValueKey<String>(g.id),
                guru: g,
                onCourseSelected: widget.onCourseSelected,
              ),
            ),
            const SizedBox(height: SvSpace.s24),
            SvPill(
              label: 'Request a Free Demo',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: widget.onBookDemo,
            ),
            const SizedBox(height: SvSpace.s8),
            SvPill(
              label: 'Explore Courses',
              style: SvPillStyle.outlined,
              onPressed: widget.onExploreCourses,
            ),
            const SizedBox(height: SvSpace.s12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.call_outlined, size: 16, color: c.accent),
                const SizedBox(width: SvSpace.s8),
                Expanded(
                  child: Text(
                    'Submitting a request does not confirm a visit. Call '
                    '9866513521 for general enquiries.',
                    style: SvType.caption.copyWith(color: c.textSecondaryAa),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({super.key, required this.guru});

  final GuruStitch guru;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    Widget tile(IconData icon, String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(SvSpace.s12),
        decoration: BoxDecoration(
          color: c.onBrand.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(SvRadius.lg),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: c.accentOnBrand),
            const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: SvType.caption.copyWith(color: c.onBrand)),
                  Text(value, style: SvType.label.copyWith(color: c.onBrand)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(SvSpace.s20),
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        boxShadow: SvShadow.elevated,
      ),
      child: Column(
        children: <Widget>[
          Semantics(
            image: true,
            label: '${guru.name} — photo coming soon',
            child: Container(
              width: 128,
              height: 160,
              padding: const EdgeInsets.all(SvSpace.s4 / 2),
              decoration: BoxDecoration(
                color: c.accentOnBrand,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(64),
                  bottom: Radius.circular(SvRadius.sm),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(62),
                  bottom: Radius.circular(SvRadius.sm),
                ),
                child: GuruMonogram(guru: guru, style: SvType.display),
              ),
            ),
          ),
          const SizedBox(height: SvSpace.s16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SvSpace.s12,
              vertical: SvSpace.s4,
            ),
            decoration: ShapeDecoration(
              color: c.onBrand.withValues(alpha: 0.12),
              shape: StadiumBorder(
                side: BorderSide(color: c.onBrand.withValues(alpha: 0.4)),
              ),
            ),
            child: Text(
              'ILLUSTRATIVE PROFILE',
              style: SvType.overline.copyWith(color: c.onBrand),
            ),
          ),
          const SizedBox(height: SvSpace.s12),
          Semantics(
            header: true,
            child: Text(
              guru.name,
              textAlign: TextAlign.center,
              style: SvType.h1.copyWith(color: c.onBrand),
            ),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(guru.focus, style: SvType.body.copyWith(color: c.onBrand)),
          Divider(
            height: SvSpace.s32,
            color: c.onBrand.withValues(alpha: 0.25),
          ),
          Row(
            children: <Widget>[
              tile(Icons.music_note_outlined, 'Focus', guru.focus),
              const SizedBox(width: SvSpace.s8),
              tile(Icons.hearing, 'Format', 'Guided Practice'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({super.key, required this.guru, this.onCourseSelected});

  final GuruStitch guru;
  final ValueChanged<String>? onCourseSelected;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Course? course = CourseCatalog.byId(guru.courseId);
    final CourseStitch? cs = CourseStitchContent.of(guru.courseId);
    final ValueChanged<String>? open = onCourseSelected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Card(
          title: 'About the Guru',
          trailing: Icon(Icons.format_quote, color: c.accentOnBrand),
          child: Container(
            padding: const EdgeInsets.only(left: SvSpace.s12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: c.accentOnBrand, width: 2),
              ),
            ),
            child: Text(
              guru.about,
              style: SvType.body.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        _Card(
          title: 'Teaching Approach',
          leading: Icons.auto_awesome,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                guru.approach,
                style: SvType.body.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SvSpace.s12),
              Wrap(
                spacing: SvSpace.s8,
                runSpacing: SvSpace.s8,
                children: <Widget>[
                  for (final String p in guru.pillars)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SvSpace.s12,
                        vertical: SvSpace.s4,
                      ),
                      decoration: ShapeDecoration(
                        color: c.iconTile,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        p,
                        style: SvType.caption.copyWith(color: c.textPrimary),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (course != null && cs != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          _Card(
            title: 'Related Learning Offering',
            child: Semantics(
              button: open != null,
              label: '${course.name}, ${cs.category}',
              excludeSemantics: true,
              child: SvPressScale(
                enabled: open != null,
                child: Material(
                  color: c.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SvRadius.lg),
                    side: BorderSide(color: c.divider),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: open == null ? null : () => open(course.id),
                    child: Padding(
                      padding: const EdgeInsets.all(SvSpace.s8),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(SvRadius.sm),
                            child: Image.asset(
                              cs.image,
                              width: 64,
                              height: 48,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(width: SvSpace.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  course.name,
                                  style: SvType.title.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                                Text(
                                  cs.category,
                                  style: SvType.caption.copyWith(
                                    color: c.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (open != null)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: c.brandFill,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: c.onBrand,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget child;
  final IconData? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final IconData? l = leading;
    final Widget? t = trailing;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.white,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (l != null) ...<Widget>[
                Icon(l, size: 18, color: c.accent),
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
              ?t,
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          child,
        ],
      ),
    );
  }
}

class _SwitchChip extends StatelessWidget {
  const _SwitchChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Show $label',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SvTarget.min),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: SvMotion.of(context).normal,
              curve: SvMotion.emphasized,
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s12,
                vertical: SvSpace.s4,
              ),
              decoration: ShapeDecoration(
                color: selected ? c.brandFill : c.white,
                shape: StadiumBorder(
                  side: BorderSide(color: selected ? c.brandFill : c.divider),
                ),
              ),
              child: Text(
                label,
                style: SvType.label.copyWith(
                  color: selected ? c.onBrand : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
