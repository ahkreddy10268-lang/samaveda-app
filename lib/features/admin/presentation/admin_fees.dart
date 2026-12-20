import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/section_header.dart';
import '../../family/family_fees.dart' show monthLabel, payMethods;
import '../../family/family_repository.dart' show Fee, rupees;
import '../../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel;
import '../data/academy_records.dart';
import 'admin_common.dart';
import 'admin_shell.dart' show AdminContext;

/// Figma AE06/AE07 with real records (D90 step 5, payments option D): what
/// is due at the branch, record a desk payment, and undo it the same day.
/// No money moves through the app.
class FeesTab extends StatelessWidget {
  const FeesTab({super.key, required this.ctx, this.today});

  final AdminContext ctx;

  /// Overrides the clock (tests).
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final String now = dayKey(today ?? DateTime.now());
    return BrandPage(
      title: 'Fees',
      subtitle: ctx.isAdmin
          ? 'All branches'
          : ctx.session.branches.map(branchName).join(', '),
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        SvPill(
          label: 'Add a fee',
          onPressed: () => openPage(context, FeeForm(ctx: ctx)),
        ),
        const SizedBox(height: SvSpace.s16),
        RecordStream<Fee>(
          stream: ctx.repository.fees(ctx.session),
          empty: 'No fees added yet.',
          builder: (BuildContext context, List<Fee> all) {
            final List<Fee> claims = all.where((Fee f) => f.submitted).toList()
              ..sort(
                (Fee a, Fee b) =>
                    (a.claimPaidOn ?? '').compareTo(b.claimPaidOn ?? ''),
              );
            final List<Fee> due =
                all.where((Fee f) => !f.paid && !f.submitted).toList()
                  ..sort((Fee a, Fee b) => a.dueDate.compareTo(b.dueDate));
            final List<Fee> paid = all.where((Fee f) => f.paid).toList()
              ..sort(
                (Fee a, Fee b) => (b.paidOn ?? '').compareTo(a.paidOn ?? ''),
              );
            final int overdue = due
                .where((Fee f) => f.dueDate.compareTo(now) < 0)
                .length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Stitch Payments & Verification overview.
                SummaryStrip(
                  items: <(int, String)>[
                    (claims.length, 'Awaiting verification'),
                    (paid.length, 'Confirmed'),
                    (all.where((Fee f) => f.rejected).length, 'Not accepted'),
                  ],
                ),
                const SizedBox(height: SvSpace.s16),
                if (claims.isNotEmpty) ...<Widget>[
                  SectionHeader(
                    title: 'Payment verification · ${claims.length} to check',
                  ),
                  const SizedBox(height: SvSpace.s12),
                  for (final Fee f in claims)
                    _FeeCard(
                      fee: f,
                      action: ctx.isAdmin
                          ? Wrap(
                              spacing: SvSpace.s8,
                              runSpacing: SvSpace.s8,
                              children: <Widget>[
                                SvPill(
                                  label: 'Confirm payment',
                                  onPressed: () => _accept(context, f),
                                  expand: false,
                                ),
                                SvPill(
                                  label: 'Not accepted',
                                  onPressed: () => _reject(context, f),
                                  style: SvPillStyle.outlined,
                                  expand: false,
                                ),
                              ],
                            )
                          : Text(
                              'Only an admin can verify this payment.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                    ),
                  const SizedBox(height: SvSpace.s16),
                ],
                SectionHeader(
                  title: due.isEmpty
                      ? 'Nothing due'
                      : '${due.length} due · $overdue overdue',
                ),
                const SizedBox(height: SvSpace.s12),
                for (final Fee f in due)
                  _FeeCard(
                    fee: f,
                    overdue: f.dueDate.compareTo(now) < 0,
                    action: SvPill(
                      label: 'Record payment',
                      onPressed: () => _record(context, f),
                      expand: false,
                    ),
                  ),
                if (paid.isNotEmpty) ...<Widget>[
                  const SizedBox(height: SvSpace.s16),
                  const SectionHeader(title: 'Paid'),
                  const SizedBox(height: SvSpace.s12),
                  for (final Fee f in paid.take(30))
                    _FeeCard(
                      fee: f,
                      action: f.paidOn == now && f.paymentId != null
                          ? SvPill(
                              label: 'Undo payment',
                              onPressed: () => _undo(context, f),
                              style: SvPillStyle.outlined,
                              expand: false,
                            )
                          : null,
                    ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _record(BuildContext context, Fee f) async {
    final ({String method, String? paidBy, String? upiRef})? p =
        await showModalBottomSheet<
          ({String method, String? paidBy, String? upiRef})
        >(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _PaymentSheet(fee: f),
        );
    if (p == null || !context.mounted) return;
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.recordDeskPayment(
        f.id,
        method: p.method,
        paidBy: p.paidBy,
        upiRef: p.upiRef,
      ),
      success: 'Payment recorded. The receipt is in the family’s app.',
    );
  }

  /// P10: the money is in the academy account; issue the receipt.
  Future<void> _accept(BuildContext context, Fee f) async {
    final bool yes = await confirm(
      context,
      title: 'Confirm this payment?',
      message:
          'Only confirm after you find ${rupees(f.amountPaise)} with '
          'reference ${f.claimReference ?? ''} in the academy account. '
          'A receipt is issued to the family.',
      action: 'Confirm payment',
    );
    if (!yes || !context.mounted) return;
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.decidePaymentClaim(f.id, accept: true),
      success: 'Payment confirmed. The receipt is in the family’s app.',
    );
  }

  /// P12: not found or wrong amount; the family sees the reason.
  Future<void> _reject(BuildContext context, Fee f) async {
    final String? reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(),
    );
    if (reason == null || !context.mounted) return;
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.decidePaymentClaim(
        f.id,
        accept: false,
        reason: reason,
      ),
      success: 'Marked not accepted. The family sees your reason.',
    );
  }

  Future<void> _undo(BuildContext context, Fee f) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext c) => AlertDialog(
        title: const Text('Undo this payment?'),
        content: Text(
          'The receipt ${f.receiptNumber ?? ''} is withdrawn and '
          '${rupees(f.amountPaise)} shows as due again.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Undo payment'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.undoPayment(f.paymentId!),
      success: 'Payment undone. The receipt is withdrawn.',
    );
  }
}

class _FeeCard extends StatelessWidget {
  const _FeeCard({required this.fee, this.overdue = false, this.action});

  final Fee fee;
  final bool overdue;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget? a = action;
    return Card(
      margin: const EdgeInsets.only(bottom: SvSpace.s12),
      child: Padding(
        padding: const EdgeInsets.all(SvSpace.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(fee.studentName, style: text.titleMedium)),
                Text(rupees(fee.amountPaise), style: text.titleMedium),
              ],
            ),
            Text('${fee.label} · ${monthLabel(fee.period)}'),
            if (fee.submitted)
              Text(
                'Family says paid by ${payMethods[fee.claimMethod] ?? '-'} on '
                '${dayLabel(fee.claimPaidOn ?? '')} · ref '
                '${fee.claimReference ?? ''}',
              ),
            if (fee.rejected)
              Text('Not accepted: ${fee.rejectionReason ?? ''}'),
            Text(
              fee.paid
                  ? 'Paid ${dayLabel(fee.paidOn ?? '')} · ${fee.receiptNumber ?? ''}'
                  : (overdue
                        ? 'Overdue since ${dayLabel(fee.dueDate)}'
                        : 'Due ${dayLabel(fee.dueDate)}'),
              style: text.bodySmall?.copyWith(
                color: overdue ? scheme.error : null,
                fontWeight: overdue ? FontWeight.w600 : null,
              ),
            ),
            if (a != null) ...<Widget>[const SizedBox(height: SvSpace.s8), a],
          ],
        ),
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final TextEditingController _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Why isn’t it accepted?'),
    content: TextField(
      controller: _c,
      maxLength: 280,
      maxLines: 3,
      decoration: brandInputDecoration(
        context,
        'Shown to the family, e.g. not found in the account',
      ).copyWith(errorText: _error),
    ),
    actions: <Widget>[
      SvTextAction(label: 'Cancel', onPressed: () => Navigator.pop(context)),
      SvPill(
        label: 'Not accepted',
        expand: false,
        onPressed: () {
          final String r = _c.text.trim();
          if (r.length < 3) {
            setState(() => _error = 'Give the family a reason.');
            return;
          }
          Navigator.pop(context, r);
        },
      ),
    ],
  );
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.fee});
  final Fee fee;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  String _method = 'cash';
  final TextEditingController _paidBy = TextEditingController();
  final TextEditingController _ref = TextEditingController();

  @override
  void dispose() {
    _paidBy.dispose();
    _ref.dispose();
    super.dispose();
  }

  String? _opt(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      SvSpace.s16,
      0,
      SvSpace.s16,
      SvSpace.s16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Record ${rupees(widget.fee.amountPaise)}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('${widget.fee.studentName} · ${monthLabel(widget.fee.period)}'),
          const SizedBox(height: SvSpace.s16),
          Wrap(
            spacing: SvSpace.s8,
            children: <Widget>[
              for (final MapEntry<String, String> m in payMethods.entries)
                ChoiceChip(
                  label: Text(m.value),
                  selected: _method == m.key,
                  onSelected: (_) => setState(() => _method = m.key),
                ),
            ],
          ),
          const SizedBox(height: SvSpace.s16),
          TextField(
            controller: _paidBy,
            maxLength: 80,
            decoration: brandInputDecoration(
              context,
              'Paid by (optional, e.g. grandparent)',
            ),
          ),
          if (_method == 'upiAtDesk')
            TextField(
              controller: _ref,
              maxLength: 40,
              decoration: brandInputDecoration(
                context,
                'UPI reference (optional)',
              ),
            ),
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: 'Record payment',
            onPressed: () => Navigator.of(context).pop((
              method: _method,
              paidBy: _opt(_paidBy),
              upiRef: _method == 'upiAtDesk' ? _opt(_ref) : null,
            )),
          ),
        ],
      ),
    ),
  );
}

/// Adds one month's fee for one student.
class FeeForm extends StatefulWidget {
  const FeeForm({super.key, required this.ctx, this.today});

  final AdminContext ctx;
  final DateTime? today;

  @override
  State<FeeForm> createState() => _FeeFormState();
}

class _FeeFormState extends State<FeeForm> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _label = TextEditingController(
    text: 'Monthly fee',
  );
  late final DateTime _now = widget.today ?? DateTime.now();
  late final List<String> _periods = <String>[
    for (int i = 0; i < 3; i++)
      dayKey(DateTime(_now.year, _now.month + i)).substring(0, 7),
  ];
  late String _period = _periods.first;
  StudentRecord? _student;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _label.dispose();
    super.dispose();
  }

  /// The 10th of the chosen month, or today if that has passed.
  String get _due {
    final String tenth = '$_period-10';
    final String today = dayKey(_now);
    return tenth.compareTo(today) < 0 ? today : tenth;
  }

  Future<void> _save() async {
    final int? rupeesIn = int.tryParse(_amount.text.trim());
    final StudentRecord? s = _student;
    final String? error = s == null
        ? 'Choose a student.'
        : (rupeesIn == null || rupeesIn < 1 || rupeesIn > 100000)
        ? 'Enter the amount in rupees, 1 to 1,00,000.'
        : null;
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _busy = true);
    final bool ok = await runPrivileged(
      context,
      widget.ctx.identity,
      () => widget.ctx.repository.createInvoice(
        studentId: s!.id,
        period: _period,
        amountPaise: rupeesIn! * 100,
        dueDate: _due,
        label: _label.text.trim(),
      ),
      success: 'Fee added. The family sees it in their app.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Issue a Fee',
    subtitle: 'One fee for one student. Students 18+ pay their own fees.',
    ctaLabel: 'Add fee',
    busyLabel: 'Saving…',
    busy: _busy,
    onCta: _save,
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      const SyntheticDataBanner(),
      const SizedBox(height: SvSpace.s16),
      StreamBuilder<List<StudentRecord>>(
        stream: widget.ctx.repository.students(widget.ctx.session),
        builder:
            (BuildContext context, AsyncSnapshot<List<StudentRecord>> st) =>
                DropdownButtonFormField<StudentRecord>(
                  initialValue: _student,
                  isExpanded: true,
                  decoration: brandInputDecoration(context, 'Student'),
                  items: <DropdownMenuItem<StudentRecord>>[
                    for (final StudentRecord r
                        in st.data ?? const <StudentRecord>[])
                      DropdownMenuItem<StudentRecord>(
                        value: r,
                        child: Text(
                          '${r.fullName} · ${branchName(r.branchId)}',
                        ),
                      ),
                  ],
                  onChanged: (StudentRecord? r) => setState(() => _student = r),
                ),
      ),
      const SizedBox(height: SvSpace.s16),
      Wrap(
        spacing: SvSpace.s8,
        children: <Widget>[
          for (final String p in _periods)
            ChoiceChip(
              label: Text(monthLabel(p)),
              selected: _period == p,
              onSelected: (_) => setState(() => _period = p),
            ),
        ],
      ),
      const SizedBox(height: SvSpace.s16),
      // Stitch A15 fee types: each sets the label the family sees.
      Wrap(
        spacing: SvSpace.s8,
        runSpacing: SvSpace.s8,
        children: <Widget>[
          for (final String t in const <String>[
            'Monthly fee',
            'Admission fee',
            'Exam / certificate fee',
          ])
            SvChoice(
              label: t,
              selected: _label.text == t,
              onTap: () => setState(() => _label.text = t),
            ),
        ],
      ),
      const SizedBox(height: SvSpace.s16),
      TextField(
        controller: _amount,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: brandInputDecoration(context, 'Amount in rupees'),
      ),
      const SizedBox(height: SvSpace.s16),
      TextField(
        controller: _label,
        maxLength: 60,
        onChanged: (_) => setState(() {}),
        decoration: brandInputDecoration(context, 'Shown to the family as'),
      ),
      Text(
        'Due ${dayLabel(_due)}.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (_error case final String e) ...<Widget>[
        const SizedBox(height: SvSpace.s12),
        Semantics(
          liveRegion: true,
          child: Text(
            e,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ],
  );
}
