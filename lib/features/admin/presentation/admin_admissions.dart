import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/form_page.dart';
import '../../branches/data/branch_catalog.dart';
import '../../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel;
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
      header: AdminHero(
        scope: ctx.scope,
        section: 'Admissions',
        title: ctx.isAdmin ? 'Admissions' : 'Branch Admissions',
        subtitle: ctx.isAdmin
            ? 'From demo enquiry to admitted student'
            : 'Branch scope: ${ctx.scope} only',
      ),
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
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
        const SizedBox(height: SvSpace.s24),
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
                      horizontal: SvSpace.s12,
                      vertical: SvSpace.s4,
                    ),
                    decoration: BoxDecoration(
                      color: SvColors.of(c).gold300,
                      borderRadius: BorderRadius.circular(SvRadius.x2l),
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
        const SizedBox(height: SvSpace.s8),
        RecordStream<EnquiryRecord>(
          stream: ctx.repository.enquiries(ctx.session),
          empty: 'No new enquiries. Demo requests from guests appear here.',
          builder: (BuildContext context, List<EnquiryRecord> list) => Column(
            children: <Widget>[
              for (final EnquiryRecord e in list)
                _EnquiryCard(
                  enquiry: e,
                  onStart: () => _startFromEnquiry(context, ctx, e),
                  onDetails: () => openPage(
                    context,
                    EnquiryDetail(enquiry: e, staff: !ctx.isAdmin, ctx: ctx),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Admissions'),
        const SizedBox(height: SvSpace.s8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final AdmissionStatus? s in <AdmissionStatus?>[
                null,
                ...AdmissionStatus.values,
              ])
                Padding(
                  padding: const EdgeInsets.only(right: SvSpace.s8),
                  child: ChoiceChip(
                    label: Text(s?.label ?? 'All'),
                    selected: _filter == s,
                    onSelected: (_) => setState(() => _filter = s),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: SvSpace.s8),
      child: Container(
        padding: const EdgeInsets.all(SvSpace.s16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(SvRadius.xl + 4),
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
                        color: SvColors.of(context).gold300,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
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
            const SizedBox(height: SvSpace.s8),
            Wrap(
              spacing: SvSpace.s8,
              runSpacing: SvSpace.s4,
              children: <Widget>[
                HomeTag(courseName(e.courseId)),
                HomeTag(branchName(e.branchId)),
              ],
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              '${maskedMobile(e.mobile)} · Asked for a free demo class',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: SvSpace.s12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    label: 'Start admission for $who',
                    excludeSemantics: true,
                    child: SvPill(label: 'Start admission', onPressed: onStart),
                  ),
                ),
                const SizedBox(width: SvSpace.s8),
                Semantics(
                  label: 'Details for $who',
                  excludeSemantics: true,
                  child: SvPill(
                    label: 'Details',
                    onPressed: onDetails,
                    style: SvPillStyle.outlined,
                    expand: false,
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
  const EnquiryDetail({
    super.key,
    required this.enquiry,
    this.staff = false,
    this.ctx,
  });

  final EnquiryRecord enquiry;

  /// Branch staff see who makes the final decisions.
  final bool staff;

  /// When set, the visit can be confirmed and closed here (A02b).
  final AdminContext? ctx;

  @override
  Widget build(BuildContext context) {
    final AdminContext? x = ctx;
    if (x == null) return _body(context, enquiry, null);
    return StreamBuilder<List<EnquiryRecord>>(
      stream: x.repository.enquiries(x.session),
      builder: (BuildContext context, AsyncSnapshot<List<EnquiryRecord>> s) =>
          _body(
            context,
            s.data
                    ?.where((EnquiryRecord r) => r.id == enquiry.id)
                    .firstOrNull ??
                enquiry,
            x,
          ),
    );
  }

  Widget _body(BuildContext context, EnquiryRecord e, AdminContext? x) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? v = e.visitStatus;
    Future<void> mark(String status, String done) async {
      final bool ok = await confirm(
        context,
        title: status == 'completed'
            ? 'Mark the demo visit completed?'
            : 'Mark the demo visit cancelled?',
        message: status == 'completed'
            ? 'The family can then send an admission request from their '
                  'journey.'
            : 'The family sees that the visit was cancelled.',
        action: status == 'completed' ? 'Mark completed' : 'Mark cancelled',
        destructive: status == 'cancelled',
      );
      if (!ok || !context.mounted) return;
      await runPrivileged(
        context,
        x!.identity,
        () => x.repository.setDemoVisitStatus(e.id, status),
        success: done,
      );
    }

    return DetailPage(
      title: e.reference ?? e.contactName,
      subtitle: 'Demo enquiry',
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        InfoCard(<(String, String)>[
          ('Course', courseName(e.courseId)),
          ('Branch', e.branchId.isEmpty ? 'Online' : branchName(e.branchId)),
          ('Booking for', e.learnerFirstName ?? 'Themselves'),
          ('Contact', e.contactName),
          ('Mobile', '+91 ${e.mobile}'),
          ('Status', e.status == 'new' ? 'New' : e.status),
          if (v != null)
            (
              'Demo visit',
              '${capitalised(v)} · ${dayLabel(e.visitDate ?? '')}, '
                  '${e.visitTime ?? ''} · ${branchName(e.visitBranchId ?? '')}',
            ),
          if (e.change case final String c)
            (
              'Family asks to',
              c == 'cancel' ? 'Cancel the visit' : 'Reschedule',
            ),
        ]),
        const SizedBox(height: SvSpace.s12),
        Text(
          'A demo request is not a confirmed class. Confirm the visit, then '
          'mark it completed so the family can request admission.',
          style: text.bodySmall,
        ),
        if (x != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          if (e.branchId.isEmpty && v == null)
            Text(
              'Online enquiry: arrange the video call with the family by '
              'phone, then confirm it here with the office branch.',
              style: text.bodySmall,
            ),
          if (v == null || v == 'cancelled' || e.change == 'reschedule')
            SvPill(
              label: v == null ? 'Confirm Demo Visit' : 'Set New Visit Details',
              onPressed: () =>
                  openPage(context, ConfirmVisitScreen(ctx: x, enquiry: e)),
            ),
          if (v == 'confirmed') ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            SvPill(
              label: 'Mark Visit Completed',
              onPressed: () => mark(
                'completed',
                'Visit marked completed. The family can now request admission.',
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            SvPill(
              label: 'Mark Visit Cancelled',
              style: SvPillStyle.outlined,
              onPressed: () => mark('cancelled', 'Visit marked cancelled.'),
            ),
          ],
        ],
        if (staff) ...<Widget>[
          const SizedBox(height: SvSpace.s8),
          Text(
            'Final admission approval and fee verification are performed by '
            'Academy Admin.',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Stitch A02b: set the demo visit's branch, date and time. The family sees
/// it as "Your Demo Visit Is Confirmed" (G47).
class ConfirmVisitScreen extends StatefulWidget {
  const ConfirmVisitScreen({
    super.key,
    required this.ctx,
    required this.enquiry,
    this.today,
  });

  final AdminContext ctx;
  final EnquiryRecord enquiry;
  final DateTime? today;

  static const List<String> times = <String>[
    '10:00 AM',
    '11:30 AM',
    '3:00 PM',
    '5:00 PM',
  ];

  @override
  State<ConfirmVisitScreen> createState() => _ConfirmVisitScreenState();
}

class _ConfirmVisitScreenState extends State<ConfirmVisitScreen> {
  late final DateTime _now = widget.today ?? DateTime.now();
  late final List<String> _branches = <String>[
    for (final b in BranchCatalog.branches)
      if (widget.ctx.isAdmin || widget.ctx.session.branches.contains(b.id))
        b.id,
  ];
  late String? _branch = _branches.contains(widget.enquiry.branchId)
      ? widget.enquiry.branchId
      : (_branches.length == 1 ? _branches.single : null);
  DateTime? _date;
  String? _time;
  bool _busy = false;
  String? _error;

  Future<void> _pickDate() async {
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _date ?? _now,
      firstDate: _now,
      lastDate: _now.add(const Duration(days: 59)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    final String? e = _branch == null
        ? 'Choose a branch.'
        : _date == null
        ? 'Choose a date.'
        : _time == null
        ? 'Choose a time.'
        : null;
    setState(() => _error = e);
    if (e != null) return;
    setState(() => _busy = true);
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () => widget.ctx.repository.scheduleDemoVisit(
        widget.enquiry.id,
        branchId: _branch!,
        date: dayKey(_date!),
        time: _time!,
      ),
      success: 'Visit confirmed. The family sees it in their journey.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final EnquiryRecord q = widget.enquiry;
    final String? d = _date == null ? null : dayLabel(dayKey(_date!));
    return FormPage(
      title: 'Confirm Demo Visit',
      subtitle:
          '${q.learnerFirstName ?? q.contactName} · '
          '${courseName(q.courseId)}',
      ctaLabel: 'Confirm Visit',
      busyLabel: 'Saving…',
      busy: _busy,
      onCta: _save,
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Branch'),
        const SizedBox(height: SvSpace.s8),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final String b in _branches)
              SvChoice(
                label: branchName(b),
                selected: _branch == b,
                onTap: () => setState(() => _branch = b),
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Date'),
        const SizedBox(height: SvSpace.s8),
        SvNavRow(
          iconData: Icons.event_outlined,
          title: d ?? 'Choose a date',
          subtitle: 'Within the next two months',
          onTap: _pickDate,
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Time'),
        const SizedBox(height: SvSpace.s8),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final String t in ConfirmVisitScreen.times)
              SvChoice(
                label: t,
                selected: _time == t,
                onTap: () => setState(() => _time = t),
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        if (_branch != null && d != null && _time != null)
          InfoCard(<(String, String)>[
            (
              'Family will see',
              'Your demo visit is confirmed for $d at $_time, '
                  '${branchName(_branch!)} branch.',
            ),
          ]),
        if (_error case final String e) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          Semantics(
            liveRegion: true,
            child: Text(
              e,
              style: SvType.bodyBold.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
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
              padding: EdgeInsets.all(SvSpace.s24),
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
          const SizedBox(height: SvSpace.s16),
          InfoCard(<(String, String)>[
            ('Course', courseName(a.courseId)),
            (
              'Branch',
              a.branchId.isEmpty
                  ? 'Online (academy office)'
                  : branchName(a.branchId),
            ),
            ('Status', a.status.label),
          ]),
          if (a.request case final Map<String, Object?> q) ...<Widget>[
            const SizedBox(height: SvSpace.s24),
            const SectionHeader(title: 'Family’s request'),
            const SizedBox(height: SvSpace.s8),
            InfoCard(<(String, String)>[
              ('Learner', '${q['learnerFirstName']} ${q['learnerLastName']}'),
              if (q['learnerAge'] != null) ('Age', '${q['learnerAge']}'),
              ('Contact', '${q['contactName']}'),
              ('Mode', q['mode'] == 'online' ? 'Online' : 'In person'),
              (
                'Preferred days',
                <String>[
                  for (final Object? d
                      in q['preferredDays'] as List? ?? const [])
                    capitalised('$d'),
                ].join(', '),
              ),
              ('Preferred time', capitalised('${q['preferredTime']}')),
              if (q['email'] case final String e) ('Email', e),
              if (q['note'] case final String n) ('Note', n),
            ]),
            const SizedBox(height: SvSpace.s8),
            Text(
              'A preference, not a booking. Call the family before deciding; '
              'their number is on the demo enquiry.',
              style: text.bodySmall,
            ),
          ],
          if (a.studentId != null) ...<Widget>[
            const SizedBox(height: SvSpace.s12),
            PillButton.outlined(
              label: 'Open student record',
              onPressed: () => openPage(
                context,
                StudentDetail(ctx: ctx, studentId: a.studentId!),
              ),
            ),
          ],
          const SizedBox(height: SvSpace.s24),
          SectionHeader(title: a.status.next.isEmpty ? 'Next step' : 'Move to'),
          const SizedBox(height: SvSpace.s8),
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
          const SizedBox(height: SvSpace.s24),
          const SectionHeader(title: 'History'),
          const SizedBox(height: SvSpace.s8),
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
  final bool decision =
      next == AdmissionStatus.admitted ||
      next == AdmissionStatus.followUp ||
      (next == AdmissionStatus.closed &&
          (a.status == AdmissionStatus.applied ||
              a.status == AdmissionStatus.followUp));
  final String? text = decision
      ? await Navigator.of(context).push<String>(
          MaterialPageRoute<String>(
            builder: (_) => ConfirmDecisionScreen(admission: a, decision: next),
          ),
        )
      : await askNote(context, 'Move to “${next.label}”?');
  if (text == null || !context.mounted) return;
  final bool ok = await runPrivileged(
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
  if (ok &&
      context.mounted &&
      (next == AdmissionStatus.admitted ||
          next == AdmissionStatus.followUp ||
          next == AdmissionStatus.closed)) {
    openPage(
      context,
      DecisionRecordedScreen(
        admission: a,
        decision: next,
        note: text.isEmpty ? null : text,
      ),
    );
  }
}

/// Stitch A03 decision confirmation: approving needs the schedule checked;
/// follow-up and not approved need a note the family sees. Pops the note.
class ConfirmDecisionScreen extends StatefulWidget {
  const ConfirmDecisionScreen({
    super.key,
    required this.admission,
    required this.decision,
  });

  final AdmissionRecord admission;
  final AdmissionStatus decision;

  @override
  State<ConfirmDecisionScreen> createState() => _ConfirmDecisionScreenState();
}

class _ConfirmDecisionScreenState extends State<ConfirmDecisionScreen> {
  final TextEditingController _note = TextEditingController();
  bool _checked = false;
  String? _error;

  bool get _approve => widget.decision == AdmissionStatus.admitted;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _confirm() {
    final String n = _note.text.trim();
    final String? e = _approve && !_checked
        ? 'Confirm you checked batch availability first.'
        : !_approve && n.length < 3
        ? 'Write the note the family will see.'
        : null;
    setState(() => _error = e);
    if (e == null) Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final AdmissionRecord a = widget.admission;
    final TextTheme text = Theme.of(context).textTheme;
    final (String title, String body, String cta) = switch (widget.decision) {
      AdmissionStatus.admitted => (
        'Approve Admission',
        'Approval allows the learner to proceed to the first admission '
            'payment step. It is not payment confirmation and does not '
            'activate a member account.',
        'Confirm Admission Approval',
      ),
      AdmissionStatus.followUp => (
        'Request Follow-up',
        'This application needs more information or academy clarification '
            'before a decision. It will not be marked as approved.',
        'Request Follow-up',
      ),
      _ => (
        'Mark Not Approved',
        'Records an unsuccessful admission decision. No payment was taken, '
            'refunded or reversed at this stage.',
        'Mark Not Approved',
      ),
    };
    return FormPage(
      title: 'Confirm Decision',
      subtitle: a.reference ?? a.label ?? 'Admission',
      ctaLabel: cta,
      busyLabel: 'Saving…',
      busy: false,
      onCta: _confirm,
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        InfoCard(<(String, String)>[
          if (a.label case final String l) ('Applicant', l),
          ('Course', courseName(a.courseId)),
          (
            'Branch',
            a.branchId.isEmpty
                ? 'Online (academy office)'
                : branchName(a.branchId),
          ),
        ]),
        const SizedBox(height: SvSpace.s16),
        SectionHeader(title: title),
        const SizedBox(height: SvSpace.s8),
        Text(body, style: text.bodyMedium),
        const SizedBox(height: SvSpace.s16),
        if (_approve)
          SvChecklistItem(
            title:
                'Schedule checked: I verified batch availability with the '
                'applicant and branch.',
            done: _checked,
            onTap: () => setState(() => _checked = !_checked),
          ),
        const SizedBox(height: SvSpace.s12),
        TextField(
          controller: _note,
          maxLength: 280,
          maxLines: 3,
          decoration: brandInputDecoration(
            context,
            _approve
                ? 'Note to the family (optional)'
                : (widget.decision == AdmissionStatus.followUp
                      ? 'Follow-up reason the family sees *'
                      : 'Reason the family sees *'),
          ),
        ),
        if (_error case final String e)
          Semantics(
            liveRegion: true,
            child: Text(
              e,
              style: SvType.bodyBold.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

/// Stitch A03b: what the admin decided and what the family sees next.
class DecisionRecordedScreen extends StatelessWidget {
  const DecisionRecordedScreen({
    super.key,
    required this.admission,
    required this.decision,
    this.note,
  });

  final AdmissionRecord admission;
  final AdmissionStatus decision;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final AdmissionRecord a = admission;
    final (String title, String body, List<String> next) = switch (decision) {
      AdmissionStatus.admitted => (
        'Admission Approved',
        'The family has been told and can now make the first payment.',
        <String>[
          'Family sees “Admission Approved” in their journey',
          'Family pays the first fee (desk, or UPI / bank transfer)',
          'You verify the payment in Fees',
        ],
      ),
      AdmissionStatus.followUp => (
        'Follow-up Requested',
        'The family sees that the academy needs to talk to them.',
        <String>[
          'Family sees “Academy Follow-up Required” with your note',
          'Call the family and clarify',
          'Move the admission back to Applied, or decide',
        ],
      ),
      _ => (
        'Not Approved',
        'The family sees that admission could not proceed.',
        <String>[
          'Family sees the decision with your note',
          'They can call the academy to discuss other options',
        ],
      ),
    };
    return DetailPage(
      title: title,
      subtitle: body,
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        InfoCard(<(String, String)>[
          if (a.reference case final String r) ('Application', r),
          if (a.label case final String l) ('Learner', l),
          ('Course', courseName(a.courseId)),
          (
            'Branch',
            a.branchId.isEmpty
                ? 'Online (academy office)'
                : branchName(a.branchId),
          ),
          if (note case final String n) ('Note sent to family', n),
        ]),
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'What happens next'),
        const SizedBox(height: SvSpace.s8),
        for (int i = 0; i < next.length; i++)
          RecordTile(title: 'Step ${i + 1}', subtitle: next[i]),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Logged in Activity Log.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: SvSpace.s16),
        SvPill(
          label: 'Back to Admissions Queue',
          onPressed: () => Navigator.of(context)
            ..pop()
            ..pop(),
        ),
      ],
    );
  }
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
  // Online admissions have no branch: any student may be linked.
  final List<StudentRecord> options = all
      .where((StudentRecord s) => branchId.isEmpty || s.branchId == branchId)
      .toList();
  if (!context.mounted) return null;
  if (options.isEmpty) {
    showSvToast(
      context,
      'Create the student record first (People › Add student).',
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
