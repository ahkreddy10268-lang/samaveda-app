import 'package:material_ui/material_ui.dart';

import '../../../../core/content/academy_channels.dart';
import '../../../../design_system/design_system.dart';
import '../../../branches/data/branch_stitch.dart';
import '../../../branches/presentation/branches_screen.dart';
import '../../../courses/data/course_catalog.dart';
import '../../data/last_request_store.dart';
import '../../domain/demo_request.dart';

/// Shared layout for the Stitch booking flow (G35–G40): back and logo, an
/// optional three-step bar, the title block, scrolling content and a
/// bottom action area that stays in reach.
class BookingStitchPage extends StatelessWidget {
  const BookingStitchPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.step,
    this.steps = 3,
    this.stepLabel,
    this.onBack,
    this.bottom,
    this.leading,
  });

  final String title;
  final String? subtitle;

  /// 1–3 for the form steps; null on result pages.
  final int? step;
  final int steps;
  final String? stepLabel;
  final VoidCallback? onBack;
  final Widget? leading;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final int? s = step;
    final VoidCallback? back = onBack;
    final Widget? lead = leading;
    final Widget? b = bottom;
    return Material(
      color: c.background,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  SvSpace.screen,
                  SvSpace.s8,
                  SvSpace.screen,
                  SvSpace.s32,
                ),
                children: <Widget>[
                  if (back != null) BackLogoBar(onBack: back),
                  if (s != null) ...<Widget>[
                    const SizedBox(height: SvSpace.s16),
                    _StepBar(step: s, of: steps),
                    const SizedBox(height: SvSpace.s8),
                    Text(
                      'Step $s of $steps — $stepLabel',
                      style: SvType.label.copyWith(color: c.gold700),
                    ),
                  ],
                  if (lead != null) ...<Widget>[
                    const SizedBox(height: SvSpace.s24),
                    lead,
                  ],
                  const SizedBox(height: SvSpace.s16),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: lead == null
                          ? TextAlign.start
                          : TextAlign.center,
                      style: SvType.h1.copyWith(color: c.textPrimary),
                    ),
                  ),
                  if (subtitle case final String sub) ...<Widget>[
                    const SizedBox(height: SvSpace.s8),
                    Text(
                      sub,
                      textAlign: lead == null
                          ? TextAlign.start
                          : TextAlign.center,
                      style: SvType.body.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                  const SizedBox(height: SvSpace.s16),
                  ...children,
                ],
              ),
            ),
            if (b != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.background,
                  border: Border(top: BorderSide(color: c.divider)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SvSpace.screen,
                    SvSpace.s12,
                    SvSpace.screen,
                    SvSpace.s8,
                  ),
                  child: b,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Three segments; the current one fills in as the step opens.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.of});

  final int step;
  final int of;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    return Semantics(
      label: 'Step $step of $of',
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          for (int i = 1; i <= of; i++) ...<Widget>[
            if (i > 1) const SizedBox(width: SvSpace.s4),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(SvRadius.full),
                child: SizedBox(
                  height: SvSpace.s4,
                  child: ColoredBox(
                    color: c.divider,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: i == step ? 0 : (i < step ? 1 : 0),
                        end: i <= step ? 1 : 0,
                      ),
                      duration: m.slow,
                      curve: SvMotion.emphasized,
                      builder: (_, double v, _) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: v,
                        child: ColoredBox(color: c.accent),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// White card, radius 24, divider outline; optional title and Edit.
class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.child,
    this.title,
    this.onEdit,
    this.trailing,
  });

  final String? title;
  final VoidCallback? onEdit;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final String? t = title;
    final VoidCallback? edit = onEdit;
    final Widget? tr = trailing;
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
          if (t != null)
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(t, style: SvType.h2.copyWith(color: c.primary)),
                  ),
                ),
                ?tr,
                if (edit != null)
                  SvTextAction(
                    label: 'Edit',
                    semanticLabel: 'Edit $t',
                    onPressed: edit,
                  ),
              ],
            ),
          child,
        ],
      ),
    );
  }
}

/// Section heading inside a form step.
class BookingHeading extends StatelessWidget {
  const BookingHeading(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: SvSpace.s24, bottom: SvSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: SvType.h2.copyWith(color: c.primary)),
          ),
          if (subtitle case final String s) ...<Widget>[
            const SizedBox(height: SvSpace.s4),
            Text(s, style: SvType.caption.copyWith(color: c.textSecondaryAa)),
          ],
        ],
      ),
    );
  }
}

/// Label/value rows. A changed value cross-fades so the guest sees it.
class BookingRows extends StatelessWidget {
  const BookingRows(this.rows, {super.key});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final SvMotion m = SvMotion.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (String label, String value) in rows)
          AnimatedSwitcher(
            duration: m.normal,
            child: SvInfoRow(
              key: ValueKey<String>('$label=$value'),
              label: label,
              value: value,
            ),
          ),
      ],
    );
  }
}

/// Tinted note with an icon: what a preference means, what happens next.
class BookingNotice extends StatelessWidget {
  const BookingNotice({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.warning = false,
  });

  final String? title;
  final String message;
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color fg = warning ? c.errorAa : c.gold700;
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.iconTile,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title case final String t) ...<Widget>[
                  Text(t, style: SvType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: SvSpace.s4),
                ],
                Text(
                  message,
                  style: SvType.caption.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Need Assistance?" with the academy number and a call button.
class BookingHelpCard extends StatelessWidget {
  const BookingHelpCard({
    super.key,
    this.title = 'Need Assistance?',
    this.body = 'For questions about your request, contact the academy.',
    this.callLabel = 'Call Academy',
  });

  final String title;
  final String body;
  final String callLabel;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BookingCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: SvSpace.s4),
          Text(body, style: SvType.caption.copyWith(color: c.textSecondaryAa)),
          const SizedBox(height: SvSpace.s12),
          Text(
            AcademyChannels.phone,
            style: SvType.title.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: callLabel,
            icon: Icons.call_outlined,
            style: SvPillStyle.outlined,
            onPressed: () => callAcademy(context),
          ),
        ],
      ),
    );
  }
}

/// Countries offered to international online learners (Stitch G35b).
const List<(String, String)> bookingCountries = <(String, String)>[
  ('US', 'United States'),
  ('GB', 'United Kingdom'),
  ('CA', 'Canada'),
  ('AU', 'Australia'),
  ('SG', 'Singapore'),
  ('AE', 'United Arab Emirates'),
];

/// Time zones (Stitch G35b) with their UTC offset in minutes.
const List<(String, String, int)> bookingTimeZones = <(String, String, int)>[
  ('ET', 'Eastern Time (ET) — UTC−5', -300),
  ('PT', 'Pacific Time (PT) — UTC−8', -480),
  ('GMT', 'Greenwich Mean Time (GMT) — UTC+0', 0),
  ('SGT', 'Singapore Time (SGT) — UTC+8', 480),
  ('AEST', 'Australian Eastern Time (AEST) — UTC+10', 600),
];

/// Dial codes for the mobile field (Stitch G36).
const List<(String, String)> bookingDialCodes = <(String, String)>[
  ('+91', '+91 (IN)'),
  ('+1', '+1 (US/CA)'),
  ('+44', '+44 (UK)'),
  ('+61', '+61 (AU)'),
  ('+65', '+65 (SG)'),
  ('+971', '+971 (UAE)'),
  ('+49', '+49 (DE)'),
  ('+81', '+81 (JP)'),
];

/// "Evening ET ≈ 3:30 AM–7:30 AM IST next day": the learner's part of the
/// day in India time.
///
/// ponytail: fixed standard offsets; daylight saving shifts this by an
/// hour. Use a time-zone database if the academy needs exact conversions.
String istHint(PreferredTime t, String zone) {
  final int offset = bookingTimeZones.firstWhere((z) => z.$1 == zone).$3;
  final int delta = 330 - offset;
  final int start = t.from * 60 + delta;
  final int end = t.to * 60 + delta;
  String clock(int minutes) {
    final int m = minutes % 1440;
    final int h = m ~/ 60;
    final String mm = (m % 60).toString().padLeft(2, '0');
    return '${h % 12 == 0 ? 12 : h % 12}:$mm ${h < 12 ? 'AM' : 'PM'}';
  }

  final String day = start >= 1440
      ? ' next day'
      : start < 0
      ? ' previous day'
      : '';
  return '${t.label} $zone ≈ ${clock(start)}–${clock(end)} IST$day';
}

String _joiningFrom(DemoRequest r) {
  final String? country = r.country;
  if (country == null || country == 'IN') return 'India (IST)';
  final String name = bookingCountries
      .firstWhere((x) => x.$1 == country, orElse: () => (country, country))
      .$2;
  return r.timeZone == null ? name : '$name (${r.timeZone})';
}

/// Choices from step 1, as shown in the summaries.
List<(String, String)> choiceRows(DemoRequest r) {
  final String? branchId = r.branchId;
  final String? pref = preferenceLine(r);
  return <(String, String)>[
    ('Learning offering', CourseCatalog.byId(r.courseId)?.name ?? r.courseId),
    ('Who is learning', r.bookingFor.label),
    if (r.mode == LearningMode.online) ...<(String, String)>[
      ('Mode', 'Online'),
      ('Joining from', _joiningFrom(r)),
    ] else if (branchId != null)
      ('Preferred branch', BranchStitchContent.of(branchId)?.name ?? branchId),
    ?_split(
      pref,
      0,
      r.mode == LearningMode.online ? 'Preferred days' : 'Preferred day',
    ),
    ?_split(pref, 1, 'Preferred time'),
  ];
}

(String, String)? _split(String? line, int i, String label) {
  final List<String> parts = (line ?? '').split(' · ');
  return parts.length == 2 ? (label, parts[i]) : null;
}

/// The learner and contact, as shown on review and results.
String mobileLabel(DemoRequest r) =>
    r.dialCode == '+91' && r.mobile.length == 10
    ? '+91 ${r.mobile.substring(0, 5)} ${r.mobile.substring(5)}'
    : '${r.dialCode} ${r.mobile}';
