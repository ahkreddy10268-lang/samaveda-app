import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/pill_button.dart';
import '../../booking/domain/contact_validation.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/academy_records.dart';
import 'admin_admissions.dart';
import 'admin_common.dart';
import 'admin_shell.dart';

const List<String> relationships = <String>[
  'mother',
  'father',
  'guardian',
  'other',
];

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Students and guardians: search, lists, details, creation and linking.
/// Stitch A04 layout over live records.
class PeopleTab extends StatefulWidget {
  const PeopleTab({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  State<PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends State<PeopleTab> {
  bool _guardians = false;
  String _query = '';

  bool _matches(String s) => s.toLowerCase().contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final AdminContext ctx = widget.ctx;
    final SvColors c = SvColors.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openPage(
          context,
          _guardians ? GuardianForm(ctx: ctx) : StudentForm(ctx: ctx),
        ),
        icon: const Icon(Icons.add),
        label: Text(_guardians ? 'Add guardian' : 'Add student'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.s20,
            SvSpace.s16,
            SvSpace.s20,
            96,
          ),
          children: <Widget>[
            AdminHero(
              scope: ctx.scope,
              section: ctx.isAdmin ? 'People' : 'Directory',
              title: ctx.isAdmin ? 'People' : 'Branch People',
            ),
            const SizedBox(height: SvSpace.s12),
            const SyntheticDataBanner(),
            if (!ctx.isAdmin) ...<Widget>[
              const SizedBox(height: SvSpace.s12),
              Text(
                'Showing ${ctx.scope} branch students and guardians only. '
                'Cross-branch records are restricted to Academy Admin.',
                style: SvType.support.copyWith(color: c.textSecondaryAa),
              ),
            ],
            const SizedBox(height: SvSpace.s16),
            // Live counts on the segments.
            StreamBuilder<List<StudentRecord>>(
              stream: ctx.repository.students(ctx.session),
              builder:
                  (BuildContext c, AsyncSnapshot<List<StudentRecord>> st) =>
                      StreamBuilder<List<GuardianRecord>>(
                        stream: ctx.repository.guardians(ctx.session),
                        builder:
                            (
                              BuildContext c,
                              AsyncSnapshot<List<GuardianRecord>> g,
                            ) {
                              String n(List<Object>? l) =>
                                  l == null ? '' : '  ${l.length}';
                              return SvSegmented(
                                options: <String>[
                                  'Students${n(st.data)}',
                                  'Guardians${n(g.data)}',
                                ],
                                selected: _guardians ? 1 : 0,
                                onChanged: (int i) =>
                                    setState(() => _guardians = i == 1),
                              );
                            },
                      ),
            ),
            const SizedBox(height: SvSpace.s12),
            TextField(
              decoration: brandInputDecoration(
                context,
                _guardians ? 'Search name or phone' : 'Search name',
              ).copyWith(prefixIcon: const Icon(Icons.search)),
              onChanged: (String v) => setState(() => _query = v.trim()),
            ),
            const SizedBox(height: SvSpace.s12),
            if (_guardians)
              RecordStream<GuardianRecord>(
                stream: ctx.repository.guardians(ctx.session),
                empty: 'No guardians yet.',
                builder: (BuildContext context, List<GuardianRecord> all) => Column(
                  children: <Widget>[
                    for (final GuardianRecord g in all)
                      if (_matches(g.displayName) || g.phone.contains(_query))
                        RecordTile(
                          initial: g.displayName.isEmpty
                              ? null
                              : g.displayName[0],
                          title: g.displayName,
                          subtitle:
                              '${maskedMobile(g.phone)} · '
                              '${g.studentIds.length} '
                              '${g.studentIds.length == 1 ? 'child' : 'children'}',
                          chip: StatusChip(
                            _cap(g.status),
                            strong: g.status == 'active',
                          ),
                          onTap: () => openPage(
                            context,
                            GuardianDetail(ctx: ctx, guardianId: g.id),
                          ),
                        ),
                  ],
                ),
              )
            else
              RecordStream<StudentRecord>(
                stream: ctx.repository.students(ctx.session),
                empty: 'No students yet.',
                builder: (BuildContext context, List<StudentRecord> all) =>
                    Column(
                      children: <Widget>[
                        for (final StudentRecord s
                            in all..sort(
                              (a, b) => a.lastName.compareTo(b.lastName),
                            ))
                          if (_matches(s.fullName))
                            RecordTile(
                              initial: s.fullName.isEmpty
                                  ? null
                                  : s.fullName[0],
                              title: s.fullName,
                              subtitle: '${branchName(s.branchId)} Branch',
                              tags: <String>[
                                s.courseIds.map(courseName).join(' · '),
                                if (s.guardianIds.isEmpty)
                                  'No guardian yet'
                                else
                                  'Guardian linked',
                              ],
                              onTap: () => openPage(
                                context,
                                StudentDetail(ctx: ctx, studentId: s.id),
                              ),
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

const Widget _loading = DetailPage(
  title: 'Loading',
  children: <Widget>[
    Padding(
      padding: EdgeInsets.all(SvSpace.s24),
      child: Center(child: CircularProgressIndicator()),
    ),
  ],
);

// --------------------------------------------------------------- student

/// Stitch A05 over the live student record. Classes, fees and faculty
/// notes wait for their records and say so.
class StudentDetail extends StatelessWidget {
  const StudentDetail({super.key, required this.ctx, required this.studentId});

  final AdminContext ctx;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    final Stream<StudentRecord?> student = ctx.repository
        .students(ctx.session)
        .map(
          (List<StudentRecord> all) =>
              all.where((StudentRecord s) => s.id == studentId).firstOrNull,
        );
    return StreamBuilder<StudentRecord?>(
      stream: student,
      builder: (BuildContext context, AsyncSnapshot<StudentRecord?> snap) {
        final StudentRecord? s = snap.data;
        if (s == null) return _loading;
        return DetailPage(
          title: s.fullName,
          header: AdminHero(
            scope: ctx.scope,
            section: 'Student',
            title: s.fullName,
            status: 'Active',
            initials: true,
            subtitle:
                '${branchName(s.branchId)} Branch'
                '${s.synthetic ? ' · test record' : ''}',
          ),
          children: <Widget>[
            if (!ctx.isAdmin) ...<Widget>[
              const SizedBox(height: SvSpace.s12),
              Text(
                '${ctx.scope} Records — you can see students at your branch '
                'only. Fees and payments are managed by the academy admin.',
                style: SvType.support.copyWith(
                  color: SvColors.of(context).textSecondaryAa,
                ),
              ),
            ],
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Enrolment'),
            const SizedBox(height: SvSpace.s8),
            InfoCard(<(String, String)>[
              ('Course', s.courseIds.map(courseName).join(', ')),
              ('Branch', branchName(s.branchId)),
              ('Status', 'Active'),
            ]),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Linked Parent'),
            const SizedBox(height: SvSpace.s8),
            _GuardiansOf(ctx: ctx, student: s),
            const SizedBox(height: SvSpace.s12),
            PendingFeatureCard(
              icon: Icons.groups_outlined,
              title: 'Teacher and class',
              message: 'Assign ${s.firstName} to a teacher and class.',
              waitingFor: 'Academy decision 5: teaching structure.',
            ),
            const SizedBox(height: SvSpace.s12),
            const PendingFeatureCard(
              icon: Icons.receipt_long_outlined,
              title: 'Attendance, fee ledger and faculty notes',
              message: 'Recent classes, fees and notes for this student.',
              waitingFor: 'Classes and fees records for this student.',
            ),
            const SizedBox(height: SvSpace.s24),
            const SvSectionHeader(title: 'Admission'),
            const SizedBox(height: SvSpace.s8),
            PillButton.filled(
              label: 'Start an admission',
              onPressed: () => startAdmissionForStudent(context, ctx, s),
            ),
          ],
        );
      },
    );
  }
}

class _GuardiansOf extends StatelessWidget {
  const _GuardiansOf({required this.ctx, required this.student});

  final AdminContext ctx;
  final StudentRecord student;

  @override
  Widget build(BuildContext context) => RecordStream<GuardianLink>(
    stream: ctx.repository.linksForStudent(ctx.session, student.id),
    empty: 'No guardian linked yet. Admission needs at least one.',
    // Figma A05: the designed empty card with the one action.
    emptyWidget: BrandEmptyState(
      icon: Icons.family_restroom_outlined,
      title: 'No guardian linked',
      message:
          'Link a guardian so they can see ${student.firstName} in the app.',
      actionLabel: 'Link guardian',
      onAction: () => _linkGuardian(context, ctx, student),
    ),
    builder: (BuildContext context, List<GuardianLink> links) =>
        StreamBuilder<List<GuardianRecord>>(
          stream: ctx.repository.guardians(ctx.session),
          builder: (BuildContext context, AsyncSnapshot<List<GuardianRecord>> g) {
            final Map<String, GuardianRecord> byId = <String, GuardianRecord>{
              for (final GuardianRecord r in g.data ?? const <GuardianRecord>[])
                r.id: r,
            };
            return Column(
              children: <Widget>[
                for (final GuardianLink l in links)
                  RecordTile(
                    initial: (byId[l.guardianId]?.displayName ?? '').isEmpty
                        ? null
                        : byId[l.guardianId]!.displayName[0],
                    title: byId[l.guardianId]?.displayName ?? 'Guardian',
                    subtitle:
                        '${_cap(l.relationship)} · '
                        '${maskedMobile(byId[l.guardianId]?.phone ?? '')}',
                    onTap: byId[l.guardianId] == null
                        ? null
                        : () => openPage(
                            context,
                            GuardianDetail(ctx: ctx, guardianId: l.guardianId),
                          ),
                    chip: IconButton(
                      tooltip: 'Unlink',
                      icon: Icon(
                        Icons.link_off,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () async {
                        final bool ok = await confirm(
                          context,
                          title: 'Unlink guardian?',
                          message:
                              '${byId[l.guardianId]?.displayName ?? 'This guardian'} will no '
                              'longer see ${student.firstName}\'s records.',
                          action: 'Unlink',
                          destructive: true,
                        );
                        if (ok && context.mounted) {
                          await runPrivileged(
                            context,
                            ctx.identity,
                            () => ctx.repository.unlinkGuardian(
                              student.id,
                              l.guardianId,
                            ),
                            success: 'Guardian unlinked.',
                          );
                        }
                      },
                    ),
                  ),
              ],
            );
          },
        ),
  );
}

/// The A07 confirmation line and the one-parent rule.
String linkSummary(String child, String parent) =>
    '$child will be linked to $parent. $parent will see ${child.split(' ').first}'
    "'s classes, fees and messages.";

const String oneParentRule =
    'Each child has one parent account. Both parents can use the same login '
    'on their own phones.';

Future<void> _linkGuardian(
  BuildContext context,
  AdminContext ctx,
  StudentRecord s,
) async {
  final List<GuardianRecord> all = await ctx.repository
      .guardians(ctx.session)
      .first;
  if (!context.mounted) return;
  final List<GuardianRecord> options = all
      .where((GuardianRecord g) => !s.guardianIds.contains(g.id))
      .toList();
  if (options.isEmpty) {
    showSvToast(context, 'No other guardians yet. Add a guardian first.');
    return;
  }
  String guardianId = options.first.id;
  String relationship = relationships.first;
  // Figma A07 "Link guardian — sheet" (`12706:3290`).
  final bool? ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext sheet) => StatefulBuilder(
      builder: (BuildContext c, StateSetter setState) {
        final TextTheme text = Theme.of(c).textTheme;
        final String parent = options
            .firstWhere((GuardianRecord g) => g.id == guardianId)
            .displayName;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            SvSpace.s20,
            0,
            SvSpace.s20,
            SvSpace.s20 + MediaQuery.viewInsetsOf(c).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text('Link a guardian', style: text.headlineSmall),
                ),
                const SizedBox(height: SvSpace.s16),
                DropdownButtonFormField<String>(
                  initialValue: guardianId,
                  isExpanded: true,
                  decoration: brandInputDecoration(c, 'Guardian'),
                  items: <DropdownMenuItem<String>>[
                    for (final GuardianRecord g in options)
                      DropdownMenuItem<String>(
                        value: g.id,
                        child: Text(
                          '${g.displayName} · ${g.phone}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (String? v) =>
                      setState(() => guardianId = v ?? guardianId),
                ),
                const SizedBox(height: SvSpace.s16),
                Text('Relationship', style: text.bodyMedium),
                const SizedBox(height: SvSpace.s8),
                Wrap(
                  spacing: SvSpace.s8,
                  runSpacing: SvSpace.s8,
                  children: <Widget>[
                    for (final String r in relationships)
                      ChoiceChip(
                        label: Text(_cap(r)),
                        selected: relationship == r,
                        onSelected: (_) => setState(() => relationship = r),
                      ),
                  ],
                ),
                const SizedBox(height: SvSpace.s16),
                Text(linkSummary(s.fullName, parent), style: text.bodyMedium),
                const SizedBox(height: SvSpace.s8),
                Text(
                  'Confirm you have verified this person is '
                  "${s.firstName}'s guardian before linking. $oneParentRule",
                  style: text.bodySmall,
                ),
                const SizedBox(height: SvSpace.s20),
                PillButton.filled(
                  label: 'Link guardian',
                  onPressed: () => Navigator.pop(sheet, true),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  if (ok == true && context.mounted) {
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.linkGuardian(s.id, guardianId, relationship),
      success: 'Guardian linked.',
    );
  }
}

// -------------------------------------------------------------- guardian

/// Stitch A06 over the live guardian record.
class GuardianDetail extends StatelessWidget {
  const GuardianDetail({
    super.key,
    required this.ctx,
    required this.guardianId,
  });

  final AdminContext ctx;
  final String guardianId;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<GuardianRecord>>(
    stream: ctx.repository.guardians(ctx.session),
    builder: (BuildContext context, AsyncSnapshot<List<GuardianRecord>> snap) {
      final GuardianRecord? g = snap.data
          ?.where((GuardianRecord r) => r.id == guardianId)
          .firstOrNull;
      if (g == null) return _loading;
      final String? email = g.email;
      return DetailPage(
        title: g.displayName,
        header: AdminHero(
          scope: ctx.scope,
          section: ctx.isAdmin ? 'Guardian' : 'Parent',
          title: g.displayName,
          status: _cap(g.status),
          initials: true,
          subtitle:
              'Parent account · ${maskedMobile(g.phone)}'
              '${g.synthetic ? ' · Test record' : ''}',
        ),
        children: <Widget>[
          const SizedBox(height: SvSpace.s24),
          const SvSectionHeader(title: 'Account'),
          const SizedBox(height: SvSpace.s8),
          InfoCard(<(String, String)>[
            ('Registered mobile', g.phone),
            if (email != null) ('Email', email),
            (
              'Sign-in',
              g.status == 'invited'
                  ? 'Can sign in with this mobile number to claim access.'
                  : 'Signed in and linked.',
            ),
          ]),
          if (ctx.isAdmin) ...<Widget>[
            const SizedBox(height: SvSpace.s12),
            SvToggleRow(
              title: 'Parent is also a student',
              helper:
                  'Shows “Me · My Learning” in their Parent app. Their '
                  'classes appear there once they are enrolled.',
              value: g.learner,
              onChanged: (bool on) => runPrivileged(
                context,
                ctx.identity,
                () => ctx.repository.setGuardianLearner(g.id, learner: on),
                success: on
                    ? 'Marked as a learner. They see My Learning.'
                    : 'No longer marked as a learner.',
              ),
            ),
          ] else if (g.learner) ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            Text(
              'This parent is also a student.',
              style: SvType.caption.copyWith(
                color: SvColors.of(context).textSecondaryAa,
              ),
            ),
          ],
          const SizedBox(height: SvSpace.s24),
          const SvSectionHeader(title: 'Children'),
          const SizedBox(height: SvSpace.s8),
          RecordStream<StudentRecord>(
            stream: ctx.repository
                .students(ctx.session)
                .map(
                  (List<StudentRecord> all) => all
                      .where((StudentRecord s) => g.studentIds.contains(s.id))
                      .toList(),
                ),
            empty: 'No children linked yet.',
            builder: (BuildContext context, List<StudentRecord> kids) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final StudentRecord s in kids)
                  RecordTile(
                    initial: s.fullName.isEmpty ? null : s.fullName[0],
                    title: s.fullName,
                    subtitle:
                        '${s.courseIds.map(courseName).join(' · ')} · '
                        '${branchName(s.branchId)}',
                    onTap: () => openPage(
                      context,
                      StudentDetail(ctx: ctx, studentId: s.id),
                    ),
                  ),
                if (g.studentIds.length > kids.length)
                  Text(
                    '${g.studentIds.length - kids.length} more '
                    '${g.studentIds.length - kids.length == 1 ? 'child' : 'children'} '
                    'at another branch — not shown.',
                    style: SvType.support.copyWith(
                      color: SvColors.of(context).textSecondaryAa,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: SvSpace.s8),
          if (ctx.isAdmin)
            PillButton.outlined(
              label: 'Link Another Child',
              onPressed: () =>
                  openPage(context, LinkChildScreen(ctx: ctx, guardian: g)),
            )
          else
            Text(
              'Fees, payments and account changes are handled by the academy '
              'admin.',
              style: SvType.support.copyWith(
                color: SvColors.of(context).textSecondaryAa,
              ),
            ),
          const SizedBox(height: SvSpace.s12),
          const PendingFeatureCard(
            icon: Icons.receipt_long_outlined,
            title: 'Family fees and recent activity',
            message: 'Payments due and recent sign-ins for this family.',
            waitingFor: 'Fee records for this family.',
          ),
        ],
      );
    },
  );
}

/// Stitch A07 "Link Child to Parent", started from the parent. A child
/// already linked to another parent cannot be picked (one parent per child).
class LinkChildScreen extends StatefulWidget {
  const LinkChildScreen({super.key, required this.ctx, required this.guardian});

  final AdminContext ctx;
  final GuardianRecord guardian;

  @override
  State<LinkChildScreen> createState() => _LinkChildScreenState();
}

class _LinkChildScreenState extends State<LinkChildScreen> {
  late final Stream<List<StudentRecord>> _students = widget.ctx.repository
      .students(widget.ctx.session);
  StudentRecord? _child;
  String _relationship = relationships.first;
  bool _busy = false;

  Future<void> _link() async {
    final StudentRecord? s = _child;
    if (s == null) return;
    setState(() => _busy = true);
    final GuardianRecord g = widget.guardian;
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () => widget.ctx.repository.linkGuardian(s.id, g.id, _relationship),
      success:
          'Linked. ${g.displayName.split(' ').first} can now see '
          '${s.firstName}.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final GuardianRecord g = widget.guardian;
    final SvColors c = SvColors.of(context);
    final StudentRecord? child = _child;
    return DetailPage(
      title: 'Link Child to Parent',
      header: const AdminHero(section: 'Link', title: 'Link Child to Parent'),
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        const SvSectionHeader(title: '1. Parent'),
        const SizedBox(height: SvSpace.s8),
        RecordTile(
          initial: g.displayName.isEmpty ? null : g.displayName[0],
          title: g.displayName,
          subtitle: maskedMobile(g.phone),
        ),
        const SizedBox(height: SvSpace.s16),
        const SvSectionHeader(title: '2. Child'),
        const SizedBox(height: SvSpace.s8),
        RecordStream<StudentRecord>(
          stream: _students,
          empty: 'No students yet. Add a student first.',
          builder: (BuildContext context, List<StudentRecord> all) => Column(
            children: <Widget>[
              for (final StudentRecord s in all)
                if (!g.studentIds.contains(s.id))
                  RecordTile(
                    initial: s.fullName.isEmpty ? null : s.fullName[0],
                    title: s.fullName,
                    subtitle: s.guardianIds.isNotEmpty
                        ? 'Already linked to another parent'
                        : '${s.courseIds.map(courseName).join(' · ')} · '
                              '${branchName(s.branchId)}',
                    chip: Icon(
                      child?.id == s.id
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: s.guardianIds.isNotEmpty
                          ? c.textSecondaryAa
                          : c.primary,
                    ),
                    onTap: s.guardianIds.isNotEmpty
                        ? null
                        : () => setState(() => _child = s),
                  ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        const SvSectionHeader(title: '3. Confirm'),
        const SizedBox(height: SvSpace.s8),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final String r in relationships)
              ChoiceChip(
                label: Text(_cap(r)),
                selected: _relationship == r,
                onSelected: (_) => setState(() => _relationship = r),
              ),
          ],
        ),
        const SizedBox(height: SvSpace.s12),
        Text(
          child == null
              ? 'Choose a child to link.'
              : linkSummary(child.fullName, g.displayName),
          style: SvType.body.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          oneParentRule,
          style: SvType.support.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s20),
        SvPill(
          label: 'Link Child',
          busy: _busy,
          onPressed: child == null || _busy ? null : _link,
        ),
        SvTextAction(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- forms

class StudentForm extends StatefulWidget {
  const StudentForm({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _first = TextEditingController();
  final TextEditingController _last = TextEditingController();
  late String? _branch = branchesFor(widget.ctx.session).firstOrNull;
  final Set<String> _courses = <String>{};
  bool _busy = false;
  bool _tried = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!_form.currentState!.validate() ||
        _branch == null ||
        _courses.isEmpty) {
      return;
    }
    setState(() => _busy = true);
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () => widget.ctx.repository.createStudent(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        branchId: _branch!,
        courseIds: _courses.toList(),
      ),
      success: 'Student record created.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: 'Add a student',
      subtitle: 'Creates a student record. Sign-in access is separate.',
      ctaLabel: 'Create student',
      busyLabel: 'Saving…',
      busy: _busy,
      onCta: _save,
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        const SyntheticDataBanner(),
        const SizedBox(height: SvSpace.s16),
        Form(
          key: _form,
          autovalidateMode: _tried
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            children: <Widget>[
              TextFormField(
                controller: _first,
                decoration: brandInputDecoration(context, 'First name'),
                textCapitalization: TextCapitalization.words,
                validator: (String? v) =>
                    ContactValidation.name(v, field: 'a first name'),
              ),
              const SizedBox(height: SvSpace.s16),
              TextFormField(
                controller: _last,
                decoration: brandInputDecoration(context, 'Last name'),
                textCapitalization: TextCapitalization.words,
                validator: (String? v) =>
                    ContactValidation.name(v, field: 'a last name'),
              ),
            ],
          ),
        ),
        _Label('Branch'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final String b in branchesFor(widget.ctx.session))
              ChoiceChip(
                label: Text(branchName(b)),
                selected: _branch == b,
                onSelected: (_) => setState(() => _branch = b),
              ),
          ],
        ),
        _Label('Courses'),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s8,
          children: <Widget>[
            for (final Course c in CourseCatalog.courses)
              FilterChip(
                label: Text(c.name),
                selected: _courses.contains(c.id),
                onSelected: (bool on) => setState(
                  () => on ? _courses.add(c.id) : _courses.remove(c.id),
                ),
              ),
          ],
        ),
        if (_tried && _courses.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              'Choose at least one course',
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class GuardianForm extends StatefulWidget {
  const GuardianForm({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  State<GuardianForm> createState() => _GuardianFormState();
}

class _GuardianFormState extends State<GuardianForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  bool _busy = false;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final String email = _email.text.trim();
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () => widget.ctx.repository.createGuardian(
        displayName: _name.text.trim(),
        phoneE164: '+91${ContactValidation.normaliseMobile(_phone.text)}',
        email: email.isEmpty ? null : email,
      ),
      success: 'Guardian added. They can now sign in with this number.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Add a guardian',
    subtitle: 'The guardian signs in with this mobile number to claim access.',
    ctaLabel: 'Add guardian',
    busyLabel: 'Saving…',
    busy: _busy,
    onCta: _save,
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      const SyntheticDataBanner(),
      const SizedBox(height: SvSpace.s16),
      Form(
        key: _form,
        autovalidateMode: _tried
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          children: <Widget>[
            TextFormField(
              controller: _name,
              decoration: brandInputDecoration(context, 'Full name'),
              textCapitalization: TextCapitalization.words,
              validator: (String? v) =>
                  ContactValidation.name(v, field: 'a name'),
            ),
            const SizedBox(height: SvSpace.s16),
            TextFormField(
              controller: _phone,
              decoration: brandInputDecoration(
                context,
                'Mobile number',
              ).copyWith(prefixText: '+91 '),
              keyboardType: TextInputType.phone,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                LengthLimitingTextInputFormatter(12),
              ],
              validator: ContactValidation.mobile,
            ),
            const SizedBox(height: SvSpace.s16),
            TextFormField(
              controller: _email,
              decoration: brandInputDecoration(context, 'Email (optional)'),
              keyboardType: TextInputType.emailAddress,
              validator: (String? v) =>
                  (v ?? '').trim().isEmpty ||
                      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v!.trim())
                  ? null
                  : 'Enter a valid email address',
            ),
          ],
        ),
      ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: SvSpace.s20, bottom: SvSpace.s8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
