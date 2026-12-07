import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section_header.dart';
import '../data/academy_records.dart';
import 'admin_common.dart';
import 'admin_people.dart';
import 'admin_shell.dart';

/// Demo enquiries → admissions, filtered by status.
class AdmissionsTab extends StatefulWidget {
  const AdmissionsTab({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  State<AdmissionsTab> createState() => _AdmissionsTabState();
}

class _AdmissionsTabState extends State<AdmissionsTab> {
  AdmissionStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final AdminContext ctx = widget.ctx;
    return BrandPage(
      title: 'Admissions',
      subtitle: 'From demo enquiry to admitted student',
      children: <Widget>[
        const SizedBox(height: AppSpace.l),
        StreamBuilder<List<EnquiryRecord>>(
          stream: ctx.repository.enquiries(ctx.session),
          builder: (BuildContext c, AsyncSnapshot<List<EnquiryRecord>> q) =>
              StreamBuilder<List<AdmissionRecord>>(
                stream: ctx.repository.admissions(ctx.session),
                builder:
                    (BuildContext c, AsyncSnapshot<List<AdmissionRecord>> a) {
                      final List<AdmissionRecord> all =
                          a.data ?? <AdmissionRecord>[];
                      int n(AdmissionStatus st) => all
                          .where((AdmissionRecord r) => r.status == st)
                          .length;
                      // New demo requests and admissions still at the
                      // enquiry step are the same stage.
                      return SummaryStrip(
                        items: <(int, String)>[
                          for (final AdmissionStatus st
                              in AdmissionStatus.values)
                            (
                              st == AdmissionStatus.enquiry
                                  ? n(st) + (q.data?.length ?? 0)
                                  : n(st),
                              st.label,
                            ),
                        ],
                      );
                    },
              ),
        ),
        const SizedBox(height: AppSpace.xxl),
        StreamBuilder<List<EnquiryRecord>>(
          stream: ctx.repository.enquiries(ctx.session),
          builder: (BuildContext c, AsyncSnapshot<List<EnquiryRecord>> q) {
            final int waiting = (q.data ?? const <EnquiryRecord>[])
                .where((EnquiryRecord e) => e.status == 'new')
                .length;
            return Row(
              children: <Widget>[
                const Expanded(
                  child: SectionHeader(title: 'New demo enquiries'),
                ),
                if (waiting > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.m,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppTokens.of(c).ctaBackground,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Text(
                      '$waiting waiting',
                      style: Theme.of(c).textTheme.labelMedium?.copyWith(
                        color: Theme.of(c).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.s),
        RecordStream<EnquiryRecord>(
          stream: ctx.repository.enquiries(ctx.session),
          empty: 'No new enquiries. Demo requests from guests appear here.',
          builder: (BuildContext context, List<EnquiryRecord> list) => Column(
            children: <Widget>[
              for (final EnquiryRecord e in list)
                _EnquiryCard(
                  enquiry: e,
                  onStart: () => _startFromEnquiry(context, ctx, e),
                  onDetails: () => openPage(context, EnquiryDetail(enquiry: e)),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
        const SectionHeader(title: 'Admissions'),
        const SizedBox(height: AppSpace.s),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final AdmissionStatus? s in <AdmissionStatus?>[
                null,
                ...AdmissionStatus.values,
              ])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpace.s),
                  child: ChoiceChip(
                    label: Text(s?.label ?? 'All'),
                    selected: _filter == s,
                    onSelected: (_) => setState(() => _filter = s),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.m),
        RecordStream<AdmissionRecord>(
          stream: ctx.repository.admissions(ctx.session),
          empty: 'No admissions yet. Start one from an enquiry or a student record.',
          emptyWidget: const BrandEmptyState(
            icon: Icons.how_to_reg_outlined,
            title: 'No admissions yet',
            message:
                'Start one from an enquiry above. Each step is recorded in '
                'the audit history.',
          ),
          builder: (BuildContext context, List<AdmissionRecord> all) {
            final List<AdmissionRecord> shown = <AdmissionRecord>[
              for (final AdmissionRecord a in all)
                if (_filter == null || a.status == _filter) a,
            ];
            if (shown.isEmpty) return const Text('Nothing in this status.');
            return Column(
              children: <Widget>[
                for (final AdmissionRecord a in shown)
                  _AdmissionTile(ctx: ctx, admission: a),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A demo enquiry as a card (Figma A02 refinement `12722:1543`): who asked,
/// for what, and the next step. The number is masked here (D30).
class _EnquiryCard extends StatelessWidget {
  const _EnquiryCard({
    required this.enquiry,
    required this.onStart,
    required this.onDetails,
  });

  final EnquiryRecord enquiry;
  final VoidCallback onStart;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final EnquiryRecord e = enquiry;
    final String who = e.learnerFirstName ?? e.contactName;
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.l),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      who.isEmpty ? '?' : who[0].toUpperCase(),
                      style: text.titleLarge?.copyWith(
                        color: AppTokens.of(context).ctaBackground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        who,
                        style: text.titleMedium?.copyWith(fontSize: 20),
                      ),
                      Text(
                        <String>[
                          if (e.learnerFirstName != null)
                            'Parent: ${e.contactName}',
                          ?e.reference,
                        ].join(' · '),
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s),
            Wrap(
              spacing: AppSpace.s,
              runSpacing: AppSpace.xs,
              children: <Widget>[
                HomeTag(courseName(e.courseId)),
                HomeTag(branchName(e.branchId)),
              ],
            ),
            const SizedBox(height: AppSpace.s),
            Text(
              '${maskedMobile(e.mobile)} · Asked for a free demo class',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpace.m),
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    label: 'Start admission for $who',
                    excludeSemantics: true,
                    child: FilledButton(
                      onPressed: onStart,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: shape,
                      ),
                      child: const Text('Start admission'),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s),
                Semantics(
                  label: 'Details for $who',
                  excludeSemantics: true,
                  child: FilledButton(
                    onPressed: onDetails,
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.surface,
                      foregroundColor: scheme.primary,
                      minimumSize: const Size(96, 48),
                      shape: shape,
                    ),
                    child: const Text('Details'),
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

/// One demo request in full (Figma A03 layout `12706:3038`). A request is
/// not a class: the only next step is starting an admission.
class EnquiryDetail extends StatelessWidget {
  const EnquiryDetail({super.key, required this.enquiry});

  final EnquiryRecord enquiry;

  @override
  Widget build(BuildContext context) {
    final EnquiryRecord e = enquiry;
    return DetailPage(
      title: e.reference ?? e.contactName,
      subtitle: 'Demo enquiry',
      children: <Widget>[
        const SizedBox(height: AppSpace.l),
        InfoCard(<(String, String)>[
          ('Course', courseName(e.courseId)),
          ('Branch', branchName(e.branchId)),
          ('Booking for', e.learnerFirstName ?? 'Themselves'),
          ('Contact', e.contactName),
          ('Mobile', '+91 ${e.mobile}'),
          ('Status', e.status == 'new' ? 'New' : e.status),
        ]),
        const SizedBox(height: AppSpace.m),
        Text(
          'A demo request is not a confirmed class. Start an admission '
          'from the Admissions list to move it forward.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _AdmissionTile extends StatelessWidget {
  const _AdmissionTile({required this.ctx, required this.admission});

  final AdminContext ctx;
  final AdmissionRecord admission;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<StudentRecord>>(
    stream: ctx.repository.students(ctx.session),
    builder: (BuildContext context, AsyncSnapshot<List<StudentRecord>> s) {
      final String name =
          s.data
              ?.where((StudentRecord r) => r.id == admission.studentId)
              .firstOrNull
              ?.fullName ??
          admission.label ??
          'Admission';
      return RecordTile(
        initial: name.isEmpty ? null : name[0],
        title: name,
        subtitle:
            '${courseName(admission.courseId)} · ${branchName(admission.branchId)}',
        chip: StatusChip(
          admission.status.label,
          strong: admission.status == AdmissionStatus.admitted,
        ),
        onTap: () => openPage(
          context,
          AdmissionDetail(ctx: ctx, admissionId: admission.id),
        ),
      );
    },
  );
}

class AdmissionDetail extends StatelessWidget {
  const AdmissionDetail({
    super.key,
    required this.ctx,
    required this.admissionId,
  });

  final AdminContext ctx;
  final String admissionId;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<AdmissionRecord>>(
    stream: ctx.repository.admissions(ctx.session),
    builder: (BuildContext context, AsyncSnapshot<List<AdmissionRecord>> snap) {
      final AdmissionRecord? a = snap.data
          ?.where((AdmissionRecord r) => r.id == admissionId)
          .firstOrNull;
      if (a == null) {
        return const DetailPage(
          title: 'Admission',
          children: <Widget>[
            Padding(
              padding: EdgeInsets.all(AppSpace.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        );
      }
      final TextTheme text = Theme.of(context).textTheme;
      return DetailPage(
        title: a.reference ?? a.label ?? 'Admission',
        subtitle: a.reference == null ? null : a.label ?? 'Admission',
        children: <Widget>[
          const SizedBox(height: AppSpace.l),
          InfoCard(<(String, String)>[
            ('Course', courseName(a.courseId)),
            ('Branch', branchName(a.branchId)),
            ('Status', a.status.label),
          ]),
          if (a.studentId != null) ...<Widget>[
            const SizedBox(height: AppSpace.m),
            PillButton.outlined(
              label: 'Open student record',
              onPressed: () => openPage(
                context,
                StudentDetail(ctx: ctx, studentId: a.studentId!),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.xxl),
          SectionHeader(title: a.status.next.isEmpty ? 'Next step' : 'Move to'),
          const SizedBox(height: AppSpace.s),
          if (a.status.next.isEmpty)
            Text('Admission complete.', style: text.bodyMedium)
          else
            for (final AdmissionStatus next in a.status.next)
              NavRow(
                icon: next == AdmissionStatus.closed
                    ? Icons.close_rounded
                    : Icons.check_rounded,
                title: next.label,
                subtitle: next == AdmissionStatus.closed
                    ? 'Asks for a reason'
                    : 'Records who moved it and when',
                onTap: () => _move(context, ctx, a, next),
              ),
          const SizedBox(height: AppSpace.xxl),
          const SectionHeader(title: 'History'),
          const SizedBox(height: AppSpace.s),
          for (final (String status, String? note, String at)
              in a.history.reversed)
            RecordTile(
              title: AdmissionStatus.parse(status).label,
              subtitle: _localTime(at) + (note == null ? '' : ' · $note'),
            ),
        ],
      );
    },
  );
}

Future<void> _move(
  BuildContext context,
  AdminContext ctx,
  AdmissionRecord a,
  AdmissionStatus next,
) async {
  String? studentId = a.studentId;
  if (studentId == null &&
      (next == AdmissionStatus.applied || next == AdmissionStatus.admitted)) {
    studentId = await _pickStudent(context, ctx, a.branchId);
    if (studentId == null) return;
  }
  if (!context.mounted) return;
  final String? text = await askNote(context, 'Move to “${next.label}”?');
  if (text == null || !context.mounted) return;
  await runPrivileged(
    context,
    ctx.identity,
    () => ctx.repository.moveAdmission(
      a.id,
      next,
      note: text.isEmpty ? null : text,
      studentId: a.studentId == null ? studentId : null,
    ),
    success: 'Admission moved to ${next.label}.',
  );
}

/// Picks an existing student in [branchId] (create one first if needed).
Future<String?> _pickStudent(
  BuildContext context,
  AdminContext ctx,
  String branchId,
) async {
  final List<StudentRecord> all = await ctx.repository
      .students(ctx.session)
      .first;
  final List<StudentRecord> options = all
      .where((StudentRecord s) => s.branchId == branchId)
      .toList();
  if (!context.mounted) return null;
  if (options.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Create the student record first (People › Add student).',
        ),
      ),
    );
    return null;
  }
  return showDialog<String>(
    context: context,
    builder: (BuildContext c) => SimpleDialog(
      title: const Text('Which student is this admission for?'),
      children: <Widget>[
        for (final StudentRecord s in options)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, s.id),
            child: Text(s.fullName),
          ),
      ],
    ),
  );
}

Future<void> _startFromEnquiry(
  BuildContext context,
  AdminContext ctx,
  EnquiryRecord e,
) async {
  final bool ok = await confirm(
    context,
    title: 'Start an admission?',
    message:
        'Creates an admission for ${e.learnerFirstName ?? e.contactName} '
        '(${courseName(e.courseId)}, ${branchName(e.branchId)}).',
    action: 'Start',
  );
  if (ok && context.mounted) {
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.createAdmission(
        courseId: e.courseId,
        branchId: e.branchId,
        demoRequestId: e.id,
      ),
      success: 'Admission started.',
    );
  }
}

Future<void> startAdmissionForStudent(
  BuildContext context,
  AdminContext ctx,
  StudentRecord s,
) async {
  final String? course = s.courseIds.length == 1
      ? s.courseIds.single
      : await showDialog<String>(
          context: context,
          builder: (BuildContext c) => SimpleDialog(
            title: const Text('Which course?'),
            children: <Widget>[
              for (final String id in s.courseIds)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(c, id),
                  child: Text(courseName(id)),
                ),
            ],
          ),
        );
  if (course == null || !context.mounted) return;
  await runPrivileged(
    context,
    ctx.identity,
    () => ctx.repository.createAdmission(
      courseId: course,
      branchId: s.branchId,
      studentId: s.id,
    ),
    success: 'Admission started (Applied).',
  );
}

/// "2026-11-26 23:17" in the device's time zone (history is stored in UTC).
String _localTime(String iso) {
  final DateTime? t = DateTime.tryParse(iso)?.toLocal();
  if (t == null) return iso;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}
