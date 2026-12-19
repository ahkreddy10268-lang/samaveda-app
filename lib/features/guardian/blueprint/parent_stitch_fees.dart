import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../student/blueprint/bp_kit.dart';
import 'parent_data.dart';
import 'pp_shell.dart';

/// Google Stitch parent fees: Fees & Financials, Fee Details (due, overdue,
/// rejected and resubmit), Payment Instructions and Payment History.
/// Sample records show on the owner's preview data only. No payment is ever
/// made or sent from here: instructions are placeholders and sharing payment
/// details stays disabled until the academy sets it up (D65, D87).

const String _previewBanner = 'ILLUSTRATIVE PREVIEW — NOT LIVE FINANCIAL DATA';

/// One payment reported against a fee.
typedef FeePayment = ({
  String date,
  int amount,
  String ref,
  String status,
  String note,
  String? verified,
  String? reason,
});

/// One fee record from the Stitch sample.
class ParentFeeSample {
  const ParentFeeSample({
    required this.child,
    required this.title,
    required this.ref,
    required this.due,
    required this.status,
    required this.amount,
    required this.lines,
    this.payments = const <FeePayment>[],
  });

  /// Index into the preview children; -1 is the parent's own fee.
  final int child;
  final String title;
  final String ref;
  final String due;

  /// Overdue, Due, Awaiting Verification, Confirmed or Rejected.
  final String status;
  final int amount;
  final List<(String, int)> lines;
  final List<FeePayment> payments;

  int get confirmed => status == 'Confirmed' ? amount : 0;

  static const List<String> groups = <String>[
    'Overdue',
    'Due',
    'Awaiting Verification',
    'Confirmed',
    'Rejected',
  ];

  static const List<ParentFeeSample> all = <ParentFeeSample>[
    ParentFeeSample(
      child: 1,
      title: 'Tuition Fee — Term 2 (Oct–Dec 2026)',
      ref: 'FEE-2026-612 (Sample)',
      due: '15 Sep 2026',
      status: 'Overdue',
      amount: 10800,
      lines: <(String, int)>[('Tuition Fee (Keyboard · 12 sessions)', 10800)],
    ),
    ParentFeeSample(
      child: 0,
      title: 'Tuition Fee — Term 3 (Jan–Mar 2027)',
      ref: 'FEE-2026-841 (Sample)',
      due: '20 Dec 2026',
      status: 'Due',
      amount: 12500,
      lines: <(String, int)>[
        ('Tuition Fee (Carnatic Vocal · 12 sessions)', 12500),
      ],
    ),
    ParentFeeSample(
      child: 1,
      title: 'Tuition Fee — Term 3 (Jan–Mar 2027)',
      ref: 'FEE-2026-842 (Sample)',
      due: '20 Dec 2026',
      status: 'Awaiting Verification',
      amount: 10800,
      lines: <(String, int)>[('Tuition Fee (Keyboard · 12 sessions)', 10800)],
      payments: <FeePayment>[
        (
          date: '11 Dec 2026',
          amount: 10800,
          ref: 'UTR9918273645 (Sample)',
          status: 'Awaiting Verification',
          note: 'Received by academy; manual verification is in progress.',
          verified: null,
          reason: null,
        ),
      ],
    ),
    ParentFeeSample(
      child: 0,
      title: 'Tuition Fee — Term 2 (Oct–Dec 2026)',
      ref: 'FEE-2026-611 (Sample)',
      due: '15 Sep 2026',
      status: 'Confirmed',
      amount: 12500,
      lines: <(String, int)>[
        ('Tuition Fee (Carnatic Vocal · 12 sessions)', 12500),
      ],
      payments: <FeePayment>[
        (
          date: '12 Sep 2026',
          amount: 12500,
          ref: 'UTR4092817263 (Sample)',
          status: 'Confirmed',
          note: 'Payment Confirmed',
          verified: '14 Sep 2026',
          reason: null,
        ),
      ],
    ),
    ParentFeeSample(
      child: 1,
      title: 'Practice Workshop Fee (Approved Category)',
      ref: 'FEE-2026-790 (Sample)',
      due: '10 Nov 2026',
      status: 'Rejected',
      amount: 2400,
      lines: <(String, int)>[('Practice Workshop Fee', 2400)],
      payments: <FeePayment>[
        (
          date: '08 Nov 2026',
          amount: 2400,
          ref: 'UTR1122334455 (Sample)',
          status: 'Rejected',
          note: 'Submission rejected by academy.',
          verified: '09 Nov 2026',
          reason:
              'Transaction reference could not be matched to an incoming '
              'transfer.',
        ),
      ],
    ),
  ];
}

/// ₹12,500 style, Indian grouping.
String rupees(int n) {
  final String s = '$n';
  if (s.length <= 3) return '₹$s';
  final String last = s.substring(s.length - 3);
  String rest = s.substring(0, s.length - 3);
  final List<String> parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last';
}

SvChipTone _tone(String status) => switch (status) {
  'Confirmed' => SvChipTone.positive,
  'Overdue' || 'Rejected' => SvChipTone.error,
  'Due' || 'Awaiting Verification' || 'Submitted' => SvChipTone.warning,
  _ => SvChipTone.neutral,
};

String _childName(BuildContext context, int i) {
  if (i < 0) return 'Me';
  final List<ParentChild> kids = ParentScope.of(context).data.children;
  return i < kids.length ? kids[i].name : '';
}

Widget _text(BuildContext context, String s, {bool bold = false}) => Text(
  s,
  style: (bold ? SvType.bodyBold : SvType.body).copyWith(
    color: bold
        ? SvColors.of(context).textPrimary
        : SvColors.of(context).textSecondaryAa,
  ),
);

/// Eyebrow, subtitle and (on sample data) the preview banner.
List<Widget> _intro(BuildContext context, String eyebrow, String subtitle) {
  final SvColors c = SvColors.of(context);
  return <Widget>[
    Text(eyebrow, style: SvType.label.copyWith(color: c.gold700)),
    _text(context, subtitle),
    if (ParentScope.of(context).data.synthetic)
      Text(
        _previewBanner,
        style: SvType.overline.copyWith(color: c.textSecondaryAa),
      ),
  ];
}

/// Real accounts without fee records: what Stitch shows when fees are off.
class _FeesOff extends StatelessWidget {
  const _FeesOff(this.title, this.body);
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => BpCard(
    child: Column(
      children: <Widget>[
        const SvIconTile(Icons.account_balance_wallet_outlined),
        const SizedBox(height: SvSpace.s8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: SvType.bodyBold.copyWith(
            color: SvColors.of(context).textPrimary,
          ),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(
          body,
          textAlign: TextAlign.center,
          style: SvType.caption.copyWith(
            color: SvColors.of(context).textSecondaryAa,
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        SvPill(
          label: 'Contact Academy',
          icon: Icons.call_outlined,
          style: SvPillStyle.outlined,
          onPressed: () => callAcademy(context),
        ),
      ],
    ),
  );
}

/// A fee row: child, title, status chip, due line.
class _FeeCard extends StatelessWidget {
  const _FeeCard(this.fee);
  final ParentFeeSample fee;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      onTap: () => ppOpen(context, ParentFeeDetail(fee: fee)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _childName(context, fee.child),
            style: SvType.caption.copyWith(color: c.gold700),
          ),
          _text(context, fee.title, bold: true),
          const SizedBox(height: SvSpace.s4),
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              SvChip(label: fee.status, tone: _tone(fee.status)),
              Text(
                fee.status == 'Overdue'
                    ? 'Due date passed · ${rupees(fee.amount)}'
                    : 'Due ${fee.due} · ${rupees(fee.amount)}',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
          if (fee.status == 'Overdue') ...<Widget>[
            const SizedBox(height: SvSpace.s8),
            _text(
              context,
              'Please pay as soon as you can, or contact the academy if you '
              'have already paid.',
            ),
          ],
          SvTextAction(
            label: 'View Fee Details',
            onPressed: () => ppOpen(context, ParentFeeDetail(fee: fee)),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------- fees overview

/// Stitch parent-fees-financials / parent-fees-overdue.
class ParentFeesScreen extends StatefulWidget {
  const ParentFeesScreen({super.key});

  @override
  State<ParentFeesScreen> createState() => _ParentFeesScreenState();
}

class _ParentFeesScreenState extends State<ParentFeesScreen> {
  /// 0 = all children, otherwise child index + 1.
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final ParentData data = ParentScope.of(context).data;
    final List<Widget> intro = _intro(
      context,
      'Parent Account',
      "View your family's fee information and payment history.",
    );
    if (!data.synthetic) {
      return BpPage(
        title: 'Fees & Financials',
        gap: 16,
        children: <Widget>[
          ...intro,
          const _FeesOff(
            'Fee details are not available in the app yet.',
            'Your branch can help you understand your current fee status.',
          ),
        ],
      );
    }
    final List<ParentFeeSample> fees = <ParentFeeSample>[
      for (final ParentFeeSample f in ParentFeeSample.all)
        if (_filter == 0 || f.child == _filter - 1) f,
    ];
    return BpPage(
      title: 'Fees & Financials',
      gap: 16,
      children: <Widget>[
        ...intro,
        _text(
          context,
          'Sample fee amounts and payment statuses below are for '
          'demonstration only, not live balances owed by your family.',
        ),
        if (data.children.length > 1)
          BpChips(
            labels: <String>[
              'All Children',
              for (final ParentChild c in data.children) c.name,
            ],
            selected: _filter,
            onSelected: (int i) => setState(() => _filter = i),
          ),
        const SvSectionHeader(title: 'Financial Summary'),
        BpCard(
          sand: true,
          child: Column(
            children: <Widget>[
              for (final String g in ParentFeeSample.groups)
                SvInfoRow(
                  label: g == 'Awaiting Verification'
                      ? 'Submitted & Awaiting Verification'
                      : g,
                  value: _count(fees.where((f) => f.status == g).length),
                ),
              const SizedBox(height: SvSpace.s8),
              _text(
                context,
                'Payments are marked confirmed only after manual verification '
                'by the academy.',
              ),
            ],
          ),
        ),
        for (final String g in ParentFeeSample.groups)
          if (fees.any((ParentFeeSample f) => f.status == g)) ...<Widget>[
            SvSectionHeader(title: g),
            for (final ParentFeeSample f in fees)
              if (f.status == g) _FeeCard(f),
          ],
        const SvSectionHeader(title: 'History & Receipts'),
        SvNavRow(
          iconData: Icons.receipt_long_outlined,
          title: 'Payment History',
          subtitle:
              'Review reported payments, verification status, and receipts',
          onTap: () => ppOpen(context, const ParentPaymentHistory()),
        ),
      ],
    );
  }

  static String _count(int n) => switch (n) {
    0 => 'None',
    1 => '1 item',
    _ => '$n items',
  };
}

// --------------------------------------------------------- fee details

/// Stitch parent-fee-details-breakdown / parent-payment-rejected-resubmit.
class ParentFeeDetail extends StatelessWidget {
  const ParentFeeDetail({super.key, required this.fee});
  final ParentFeeSample fee;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final FeePayment? rejected = fee.status == 'Rejected'
        ? fee.payments.last
        : null;
    final bool payable = fee.status == 'Due' || fee.status == 'Overdue';
    return BpPage(
      title: 'Fee Details',
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'Fees & Financials',
          rejected == null
              ? 'Approved fee breakdown, ledger summary, and associated '
                    'payments.'
              : 'Review payment verification status and resubmit details if '
                    'needed.',
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _childName(context, fee.child),
                style: SvType.caption.copyWith(color: c.gold700),
              ),
              Text(fee.title, style: SvType.h3.copyWith(color: c.textPrimary)),
              const SizedBox(height: SvSpace.s8),
              SvChip(label: fee.status, tone: _tone(fee.status)),
              const SizedBox(height: SvSpace.s8),
              SvInfoRow(label: 'Fee Reference', value: fee.ref),
              SvInfoRow(label: 'Due Date', value: fee.due),
            ],
          ),
        ),
        if (rejected != null) ...<Widget>[
          BpCard(
            borderColor: c.errorAa,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _text(context, "Why it wasn't accepted", bold: true),
                _text(context, rejected.reason ?? ''),
              ],
            ),
          ),
          const SvSectionHeader(title: 'What you shared'),
          BpCard(
            child: Column(
              children: <Widget>[
                SvInfoRow(label: 'Reference', value: rejected.ref),
                SvInfoRow(label: 'Amount', value: rupees(rejected.amount)),
                SvInfoRow(label: 'Shared on', value: rejected.date),
              ],
            ),
          ),
          _text(
            context,
            'Nothing has been charged twice. Share the correct details and the '
            'academy will check them again.',
          ),
        ],
        if (payable || rejected != null)
          SvPill(
            label: rejected == null ? 'Pay Now' : 'Resubmit Payment Details',
            onPressed: () =>
                ppOpen(context, ParentPaymentInstructions(fee: fee)),
          ),
        if (fee.status == 'Overdue' || rejected != null)
          SvPill(
            label: 'Contact the Academy',
            style: SvPillStyle.outlined,
            onPressed: () => callAcademy(context),
          ),
        const SvSectionHeader(title: 'Fee Summary'),
        BpCard(
          child: Column(
            children: <Widget>[
              SvInfoRow(label: 'Total Fee', value: rupees(fee.amount)),
              SvInfoRow(
                label: 'Confirmed Payments',
                value: rupees(fee.confirmed),
              ),
              SvInfoRow(
                label: 'Remaining Balance',
                value: rupees(fee.amount - fee.confirmed),
              ),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Breakdown'),
        BpCard(
          child: Column(
            children: <Widget>[
              for (final (String label, int n) in fee.lines)
                SvInfoRow(label: label, value: rupees(n)),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Payment History for This Fee'),
        if (fee.payments.isEmpty)
          _text(context, 'No payments reported for this fee yet.')
        else
          for (final FeePayment p in fee.payments)
            _PaymentRow(p, title: fee.title),
      ],
    );
  }
}

// ------------------------------------------------- payment instructions

/// Stitch parent-payment-instructions: placeholders only; nothing can be
/// paid or shared until the academy configures verified credentials.
class ParentPaymentInstructions extends StatefulWidget {
  const ParentPaymentInstructions({super.key, required this.fee});
  final ParentFeeSample fee;

  @override
  State<ParentPaymentInstructions> createState() =>
      _ParentPaymentInstructionsState();
}

class _ParentPaymentInstructionsState extends State<ParentPaymentInstructions> {
  int _method = 0;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final ParentFeeSample fee = widget.fee;
    const String ph = 'SUPPLIED BY ACADEMY';
    return BpPage(
      title: 'Payment Instructions',
      gap: 16,
      children: <Widget>[
        ..._intro(
          context,
          'Fees & Financials',
          'Academy-approved transfer guidance and manual verification notice.',
        ),
        _text(
          context,
          'Credential fields below are placeholders. Live bank, UPI, and QR '
          'details will only appear after academy approval.',
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _childName(context, fee.child),
                style: SvType.caption.copyWith(color: c.gold700),
              ),
              _text(context, fee.title, bold: true),
              _text(context, 'Outstanding: ${rupees(fee.amount)}'),
            ],
          ),
        ),
        const SvSectionHeader(title: 'Approved Payment Method (Placeholder)'),
        SvSegmented(
          options: const <String>['QR', 'UPI', 'Bank Transfer'],
          selected: _method,
          onChanged: (int i) => setState(() => _method = i),
        ),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Placeholder Only — Not Operational',
                style: SvType.overline.copyWith(color: c.errorAa),
              ),
              const SizedBox(height: SvSpace.s8),
              ...switch (_method) {
                0 => <Widget>[
                  _text(context, 'PLACEHOLDER ONLY — NOT A REAL PAYMENT QR'),
                  _text(
                    context,
                    '[OFFICIAL ACADEMY QR — AWAITING CREDENTIALS]',
                  ),
                  _text(
                    context,
                    'Official QR code will appear here only after SaMaVeDa '
                    'Academy configures verified payment credentials.',
                  ),
                ],
                1 => const <Widget>[
                  SvInfoRow(label: 'Verified UPI ID', value: '[UPI ID — $ph]'),
                  SvInfoRow(
                    label: 'Account Holder Name',
                    value: '[ACCOUNT HOLDER — $ph]',
                  ),
                  SvInfoRow(
                    label: 'Payment Reference',
                    value: '[PAYMENT REFERENCE — $ph]',
                  ),
                ],
                _ => const <Widget>[
                  SvInfoRow(
                    label: 'Account Holder Name',
                    value: '[ACCOUNT HOLDER — $ph]',
                  ),
                  SvInfoRow(
                    label: 'Account Number',
                    value: '[BANK ACCOUNT NUMBER — $ph]',
                  ),
                  SvInfoRow(label: 'IFSC Code', value: '[IFSC CODE — $ph]'),
                  SvInfoRow(
                    label: 'Payment Reference',
                    value: '[PAYMENT REFERENCE — $ph]',
                  ),
                ],
              },
            ],
          ),
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _text(context, 'Manual Verification Required', bold: true),
              _text(
                context,
                'Your payment will be marked confirmed only after the academy '
                'verifies it.',
              ),
            ],
          ),
        ),
        Wrap(
          spacing: SvSpace.s8,
          runSpacing: SvSpace.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              'Report Payment Details (Preview Only)',
              style: SvType.h3.copyWith(color: c.textPrimary),
            ),
            const SvChip(label: 'Disabled'),
          ],
        ),
        _text(
          context,
          'Initiating a transfer or entering a transaction reference does not '
          'confirm payment. Secure receipt upload is not active in this build.',
        ),
        const SvField(label: 'Transaction Reference', enabled: false),
        const SvField(label: 'Payment Date', enabled: false),
        const SvField(label: 'Amount', enabled: false),
        const SvField(
          label: 'Receipt attachment (disabled in preview)',
          enabled: false,
        ),
        const SvPill(label: 'Share Payment Details', onPressed: null),
        SvTextAction(
          label: 'Need help? Contact Academy Branch',
          onPressed: () => callAcademy(context),
        ),
      ],
    );
  }
}

// ------------------------------------------------------ payment history

class _PaymentRow extends StatelessWidget {
  const _PaymentRow(this.p, {required this.title, this.child});
  final FeePayment p;
  final String title;
  final String? child;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpCard(
      onTap: () => showBpSheet<void>(
        context,
        title: 'Payment Detail',
        children: (BuildContext sheet) => <Widget>[
          _text(sheet, title, bold: true),
          const SizedBox(height: SvSpace.s8),
          SvChip(label: p.status, tone: _tone(p.status)),
          const SizedBox(height: SvSpace.s8),
          if (child != null) SvInfoRow(label: 'Child', value: child!),
          SvInfoRow(label: 'Amount', value: rupees(p.amount)),
          SvInfoRow(label: 'Reported on', value: p.date),
          SvInfoRow(label: 'Reference', value: p.ref),
          if (p.verified != null)
            SvInfoRow(label: 'Checked on', value: p.verified!),
          SvInfoRow(label: 'Status', value: p.note),
          if (p.reason != null) SvInfoRow(label: 'Reason', value: p.reason!),
          const SvInfoRow(
            label: 'Official receipt',
            value: 'Issued by the academy office, not in the app yet',
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (child != null)
            Text(child!, style: SvType.caption.copyWith(color: c.gold700)),
          _text(context, title, bold: true),
          const SizedBox(height: SvSpace.s4),
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              SvChip(label: p.status, tone: _tone(p.status)),
              Text(
                '${p.date} · ${rupees(p.amount)}',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Stitch parent-payment-history-receipts.
class ParentPaymentHistory extends StatefulWidget {
  const ParentPaymentHistory({super.key});

  @override
  State<ParentPaymentHistory> createState() => _ParentPaymentHistoryState();
}

class _ParentPaymentHistoryState extends State<ParentPaymentHistory> {
  int _filter = 0;

  static const List<String> _filters = <String>[
    'All',
    'Submitted',
    'Awaiting Verification',
    'Confirmed',
    'Rejected',
  ];

  @override
  Widget build(BuildContext context) {
    final bool sample = ParentScope.of(context).data.synthetic;
    final List<Widget> intro = _intro(
      context,
      'Fees & Financials',
      'Review payments reported and verified by the academy.',
    );
    if (!sample) {
      return BpPage(
        title: 'Payment History',
        gap: 16,
        children: <Widget>[
          ...intro,
          const _FeesOff(
            'Payment history is not available in the app yet.',
            'Your branch can help you understand your current payment and '
                'receipt status.',
          ),
        ],
      );
    }
    final List<(ParentFeeSample, FeePayment)> rows =
        <(ParentFeeSample, FeePayment)>[
          for (final ParentFeeSample f in ParentFeeSample.all)
            for (final FeePayment p in f.payments)
              if (_filter == 0 || p.status == _filters[_filter]) (f, p),
        ];
    return BpPage(
      title: 'Payment History',
      gap: 16,
      children: <Widget>[
        ...intro,
        _text(
          context,
          'Sample payment records below demonstrate status transitions and '
          'manual verification.',
        ),
        BpChips(
          labels: _filters,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        if (rows.isEmpty)
          _text(context, 'No ${_filters[_filter].toLowerCase()} payments.')
        else
          for (final (ParentFeeSample f, FeePayment p) in rows)
            _PaymentRow(p, title: f.title, child: _childName(context, f.child)),
      ],
    );
  }
}
