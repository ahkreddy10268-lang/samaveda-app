import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../admin/data/academy_repository.dart' show AcademyFailure;
import '../admin/presentation/admin_common.dart' show branchName;
import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayKey, dayLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "December 2026" from "2026-12".
String monthLabel(String period) {
  final List<String> p = period.split('-');
  final int m = p.length == 2 ? int.tryParse(p[1]) ?? 0 : 0;
  return m < 1 || m > 12 ? period : '${_months[m - 1]} ${p[0]}';
}

const Map<String, String> payMethods = <String, String>{
  'cash': 'Cash',
  'card': 'Card',
  'upiAtDesk': 'UPI at the desk',
  'upi': 'UPI',
  'bankTransfer': 'Bank transfer',
};

/// PF01/PF06 with real records (D90 step 5, payments option D): what is due
/// for each child and the receipts the desk issued. Guardians only.
class FamilyFees extends StatelessWidget {
  const FamilyFees({
    super.key,
    required this.guardianId,
    required this.repository,
    this.today,
  });

  final String guardianId;
  final FamilyRepository repository;

  /// Overrides the clock (tests).
  final DateTime? today;

  Widget _note(String text) => BpCard(
    sand: true,
    child: Text(text, style: Bp.sans(14, color: Bp.muted)),
  );

  static const String _loadError =
      "This couldn't be loaded. Check your connection and try again.";

  @override
  Widget build(BuildContext context) {
    final String now = dayKey(today ?? DateTime.now());
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Fees and receipts', size: 30),
        const TpSection('Due'),
        // ponytail: Builder makes a fresh stream when the lazy list rebuilds
        // this row after it scrolled away (streams are single-listen).
        Builder(
          builder: (_) => StreamBuilder<List<Fee>>(
            stream: repository.fees(guardianId),
            builder: (BuildContext context, AsyncSnapshot<List<Fee>> s) {
              if (s.hasError) return _note(_loadError);
              if (!s.hasData) {
                return const SvSkeleton();
              }
              final List<Fee> due = s.data!.where((Fee f) => !f.paid).toList()
                ..sort((Fee a, Fee b) => a.dueDate.compareTo(b.dueDate));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (due.isEmpty) _note('Nothing due right now.'),
                  for (final Fee f in due) ...<Widget>[
                    _DueCard(
                      fee: f,
                      overdue: f.dueDate.compareTo(now) < 0,
                      onShare: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ShareClaimPage(
                            fee: f,
                            repository: repository,
                            today: today,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: SvSpace.s4),
                  Text(
                    'Pay at your branch desk by cash, card or UPI and your '
                    'receipt appears here straight away. Paid by UPI or bank '
                    'transfer yourself? Share the reference and the academy '
                    'will check it. No money moves through the app.',
                    style: Bp.sans(13, color: Bp.muted),
                  ),
                ],
              );
            },
          ),
        ),
        const TpSection('Receipts'),
        Builder(
          builder: (_) => StreamBuilder<List<Receipt>>(
            stream: repository.receipts(guardianId),
            builder: (BuildContext context, AsyncSnapshot<List<Receipt>> s) {
              if (s.hasError) return _note(_loadError);
              if (!s.hasData) {
                return const SvSkeleton();
              }
              final List<Receipt> all =
                  s.data!.where((Receipt r) => !r.voided).toList()..sort(
                    (Receipt a, Receipt b) => b.paidOn.compareTo(a.paidOn),
                  );
              if (all.isEmpty) return _note('No receipts yet.');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final Receipt r in all) ...<Widget>[
                    BpCard(
                      sand: true,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReceiptPage(receipt: r),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${r.studentName} · ${monthLabel(r.period)}',
                                  style: Bp.sans(15, weight: Bp.semi),
                                ),
                                Text(
                                  'Paid ${dayLabel(r.paidOn)} · ${r.number}',
                                  style: Bp.sans(13, color: Bp.muted),
                                ),
                              ],
                            ),
                          ),
                          Text(rupees(r.amountPaise), style: Bp.serif(18)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({
    required this.fee,
    required this.overdue,
    required this.onShare,
  });
  final Fee fee;
  final bool overdue;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    borderColor: overdue ? Bp.danger : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 6,
          children: <Widget>[
            Text(
              '${fee.studentName} · ${monthLabel(fee.period)}',
              style: Bp.sans(15, weight: Bp.semi),
            ),
            Text(rupees(fee.amountPaise), style: Bp.serif(20)),
          ],
        ),
        Text(fee.label, style: Bp.sans(13, color: Bp.muted)),
        const SizedBox(height: 6),
        Text(
          overdue
              ? 'Was due ${dayLabel(fee.dueDate)}'
              : 'Due ${dayLabel(fee.dueDate)}',
          style: Bp.sans(
            13,
            weight: Bp.semi,
            color: overdue ? Bp.danger : Bp.goldInk,
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        if (fee.submitted) ...<Widget>[
          const SvChip(
            label: 'Awaiting Verification',
            tone: SvChipTone.warning,
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'You shared ${payMethods[fee.claimMethod] ?? 'a payment'} '
            'reference ${fee.claimReference ?? ''}, paid '
            '${dayLabel(fee.claimPaidOn ?? '')}. The academy will confirm it.',
            style: Bp.sans(13, color: Bp.muted),
          ),
        ] else ...<Widget>[
          if (fee.rejected) ...<Widget>[
            const SvChip(label: 'Not accepted', tone: SvChipTone.error),
            const SizedBox(height: SvSpace.s4),
            Text(
              "Why it wasn't accepted: ${fee.rejectionReason ?? ''}",
              style: Bp.sans(13, color: Bp.ink),
            ),
          ],
          SvTextAction(
            label: fee.rejected
                ? 'Share Correct Details'
                : 'Already Paid? Share Payment Details',
            onPressed: onShare,
          ),
        ],
      ],
    ),
  );
}

/// Stitch P08 "Share Your Payment Details": the guardian records a UPI or
/// bank transfer they made. It is a claim, not a payment: an admin checks it
/// against the academy account before a receipt is issued (P10/P12).
class ShareClaimPage extends StatefulWidget {
  const ShareClaimPage({
    super.key,
    required this.fee,
    required this.repository,
    this.today,
  });

  final Fee fee;
  final FamilyRepository repository;
  final DateTime? today;

  @override
  State<ShareClaimPage> createState() => _ShareClaimPageState();
}

class _ShareClaimPageState extends State<ShareClaimPage> {
  static const List<String> _methods = <String>['upi', 'bankTransfer'];
  final TextEditingController _ref = TextEditingController();
  late final DateTime _today = widget.today ?? DateTime.now();
  late DateTime _paidOn = _today;
  int _method = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _ref.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _paidOn,
      firstDate: _today.subtract(const Duration(days: 90)),
      lastDate: _today,
    );
    if (d != null) setState(() => _paidOn = d);
  }

  Future<void> _send() async {
    final String ref = _ref.text.trim();
    if (!RegExp(r'^[A-Za-z0-9-]{6,40}$').hasMatch(ref)) {
      setState(
        () => _error =
            'Enter the reference from your payment app: 6 to 40 letters or '
            'numbers.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.submitPaymentClaim(
        widget.fee.id,
        method: _methods[_method],
        reference: ref,
        paidOn: dayKey(_paidOn),
      );
      if (!mounted) return;
      SvHaptics.success();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ClaimSharedPage()),
      );
    } on AcademyFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (f.message) {
          'already-paid' => 'This fee is already paid.',
          'already-submitted' =>
            'You have already shared details for this fee. The academy is '
                'checking them.',
          _ => f.message,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Fee f = widget.fee;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Share Your Payment Details', size: 28),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Tell the academy about a UPI or bank transfer you made. Sharing '
          'details does not confirm payment: the academy checks them first.',
          style: Bp.sans(14, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s16),
        BpCard(
          sand: true,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              Text(
                '${f.studentName} · ${monthLabel(f.period)}',
                style: Bp.sans(15, weight: Bp.semi),
              ),
              Text(rupees(f.amountPaise), style: Bp.serif(20)),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        SvSegmented(
          options: const <String>['UPI', 'Bank Transfer'],
          selected: _method,
          onChanged: (int i) => setState(() => _method = i),
        ),
        const SizedBox(height: SvSpace.s16),
        SvField(
          label: _method == 0 ? 'UPI Transaction Reference' : 'UTR Number',
          controller: _ref,
          hint: _method == 0 ? 'e.g. 412345678901' : 'From your bank',
          error: _error,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: SvSpace.s12),
        SvNavRow(
          iconData: Icons.event_outlined,
          title: 'Paid on',
          subtitle: dayLabel(dayKey(_paidOn)),
          onTap: _pickDay,
        ),
        const SizedBox(height: SvSpace.s16),
        SvPill(
          label: 'Share Payment Details',
          busy: _busy,
          onPressed: _busy ? null : _send,
        ),
      ],
    );
  }
}

/// Stitch P09: details shared, waiting for the academy.
class ClaimSharedPage extends StatelessWidget {
  const ClaimSharedPage({super.key});

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      const SizedBox(height: SvSpace.s24),
      const SvIconTile(Icons.hourglass_top_outlined),
      const SizedBox(height: SvSpace.s12),
      const TpHeader(title: 'Payment Details Shared', size: 28),
      const SizedBox(height: SvSpace.s8),
      Text(
        'The academy will check them against its account. Your receipt '
        'appears in Fees once the payment is confirmed. Until then the fee '
        'shows as awaiting verification.',
        style: Bp.sans(14, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s24),
      SvPill(
        label: 'Back to Fees',
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// PF06/AE08: one receipt, as issued by the branch desk.
class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.receipt});
  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    final Receipt r = receipt;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(k, style: Bp.sans(14, color: Bp.muted)),
          ),
          Expanded(
            child: Text(v, style: Bp.sans(14, weight: Bp.semi)),
          ),
        ],
      ),
    );
    return TpPage(
      back: true,
      children: <Widget>[
        TpHeader(title: 'Receipt', subtitle: r.number, size: 30),
        const SizedBox(height: SvSpace.s16),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(rupees(r.amountPaise), style: Bp.serif(32)),
              const SizedBox(height: SvSpace.s8),
              row('Student', r.studentName),
              row('For', '${r.label}, ${monthLabel(r.period)}'),
              row('Paid on', dayLabel(r.paidOn)),
              row('Paid by', r.paidBy),
              row('Method', payMethods[r.method] ?? r.method),
              row(
                'Issued by',
                'SaMaVeDa Music Academy, ${branchName(r.branchId)}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
