import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_kit.dart';
import 'bp_membership.dart';
import 'bp_payment.dart';
import 'bp_shell.dart';

/// Blueprint section 5 — Fee Management (15 frames). Amounts are the
/// blueprint's synthetic sample, shown only in preview builds (D65).

enum FeeState { normal, overdue, partial, pending, cleared }

/// Figma `Fees / Overview` (`12475:15783`) and its variants `Overdue`,
/// `Partially Paid`, `Pending Payment`, `No Outstanding`.
class FeeStatus extends StatefulWidget {
  const FeeStatus({super.key});

  @override
  State<FeeStatus> createState() => _FeeStatusState();
}

class _FeeStatusState extends State<FeeStatus> {
  FeeState _s = FeeState.normal;

  @override
  Widget build(BuildContext context) {
    if (!StudentScope.of(context).data.synthetic) {
      return const BpPage(
        title: 'Fee Status',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.creditCard,
            title: 'Fee details not in the app yet',
            message:
                'Your fee status, payments and receipts will appear here. '
                'Until then, your branch can tell you your fee status.',
          ),
        ],
      );
    }
    final (
      String banner,
      Color tone,
      String paid,
      String outstanding,
      String inst,
    ) = switch (_s) {
      FeeState.normal => (
        'All fees paid. Next due: August 1, 2024',
        Bp.success,
        '₹20,000',
        '₹40,000',
        '4 of 12 paid',
      ),
      FeeState.overdue => (
        'Payment overdue! ₹5,000 was due July 1, 2024.',
        Bp.danger,
        '₹15,000',
        '₹45,000',
        '3 of 12 paid',
      ),
      FeeState.partial => (
        'Partial payment received. ₹2,500 of ₹5,000 remaining.',
        Bp.late,
        '₹22,500',
        '₹37,500',
        '4 of 12 (partial)',
      ),
      FeeState.pending => (
        '1 pending payment awaiting confirmation.',
        Bp.late,
        '₹20,000',
        '₹40,000 (₹5k pending)',
        '4 of 12 paid',
      ),
      FeeState.cleared => (
        'All fees cleared! No outstanding balance.',
        Bp.success,
        '₹60,000',
        '₹0',
        '12 of 12 paid',
      ),
    };
    return BpPage(
      title: 'Fee Status',
      children: <Widget>[
        PreviewStateChips(
          labels: const <String>[
            'Normal',
            'Overdue',
            'Partial',
            'Pending',
            'Cleared',
          ],
          selected: _s.index,
          onSelected: (int i) => setState(() => _s = FeeState.values[i]),
        ),
        Container(
          padding: const EdgeInsets.all(SvSpace.s12),
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(SvRadius.lg),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                tone == Bp.success
                    ? LucideIcons.circleCheck
                    : LucideIcons.circleAlert,
                size: 16,
                color: tone,
              ),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Text(
                  banner,
                  style: Bp.sans(12, weight: Bp.semi, color: tone),
                ),
              ),
            ],
          ),
        ),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const BpKeyValue(
                'Total Course Fee',
                '₹60,000',
                size: 14,
                valueWeight: Bp.bold,
              ),
              const SizedBox(height: SvSpace.s12),
              BpKeyValue('Paid', paid, size: 14, valueColor: Bp.success),
              const SizedBox(height: SvSpace.s12),
              BpKeyValue(
                'Outstanding',
                outstanding,
                size: 14,
                valueColor: Bp.danger,
              ),
              const SizedBox(height: SvSpace.s12),
              BpKeyValue('Installments', inst, size: 14),
              if (_s != FeeState.overdue && _s != FeeState.cleared) ...<Widget>[
                const SizedBox(height: SvSpace.s12),
                Text(
                  'Academic Session: 2024-25 • Course: Vocal Foundation',
                  style: Bp.sans(12, color: Bp.muted),
                ),
              ],
            ],
          ),
        ),
        ..._dueCard(context),
        if (_s != FeeState.cleared) ...<Widget>[
          BpSectionTitle(
            'Payment History',
            action: 'View All',
            onAction: () => bpOpen(context, const PaymentHistory()),
          ),
          for (final (String m, String d, String s) in _history)
            _TxnRow(month: m, detail: d, status: s),
        ],
        if (_s == FeeState.normal) ...<Widget>[
          const BpTitledCard(
            title: 'Saved Payment Methods',
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(LucideIcons.smartphone, size: 16, color: Bp.maroon),
                  SizedBox(width: SvSpace.s12),
                  Expanded(child: Text('UPI (****1234)')),
                  BpBadge('Primary', fill: Bp.sand, color: Bp.goldInk),
                ],
              ),
            ],
          ),
          BpTitledCard(
            title: 'Installment Schedule',
            sand: true,
            children: <Widget>[
              const BpKeyValue('Aug 2024', '₹5,000 • Upcoming'),
              const BpKeyValue('Sep 2024', '₹5,000 • Upcoming'),
              BpButton(
                'View Full Schedule',
                outlined: true,
                onPressed: () => bpOpen(context, const InstallmentSchedule()),
              ),
            ],
          ),
          BpMenuItem(
            icon: LucideIcons.fileDown,
            label: 'Download latest detailed invoice PDF',
            onTap: () => showShareSheet(
              context,
              title: 'Download & Share',
              actions: receiptActions,
            ),
          ),
          Text(
            'Coming Soon: Set up Auto-Pay via UPI Mandate',
            textAlign: TextAlign.center,
            style: Bp.sans(12, color: Bp.muted),
          ),
        ],
      ],
    );
  }

  List<(String, String, String)> get _history => switch (_s) {
    FeeState.overdue => const <(String, String, String)>[
      ('July 2024', 'Jul 1, 2024 • ₹5,000', 'Overdue'),
      ('June 2024', 'Jun 1, 2024 • ₹5,000', 'Paid'),
      ('May 2024', 'May 1, 2024 • ₹5,000', 'Paid'),
      ('April 2024', 'Apr 1, 2024 • ₹5,000', 'Paid'),
    ],
    FeeState.partial => const <(String, String, String)>[
      ('July 2024', 'Jul 1, 2024 • ₹5,000 (Full)', 'Paid'),
      ('June 2024', 'Jun 1, 2024 • ₹5,000 (Full)', 'Paid'),
      ('May 2024', 'May 1, 2024 • ₹5,000 (Full)', 'Paid'),
    ],
    FeeState.pending => const <(String, String, String)>[
      ('August 2024', 'Aug 1, 2024 • ₹5,000', 'Pending'),
      ('July 2024', 'Jul 1, 2024 • ₹5,000', 'Paid'),
      ('June 2024', 'Jun 1, 2024 • ₹5,000', 'Paid'),
    ],
    _ => const <(String, String, String)>[
      ('July 2024', 'Jul 1, 2024 • ₹5,000', 'Paid'),
      ('June 2024', 'Jun 1, 2024 • ₹5,000', 'Paid'),
      ('May 2024', 'May 1, 2024 • ₹5,000', 'Paid'),
      ('April 2024', 'Apr 1, 2024 • ₹5,000', 'Paid'),
    ],
  };

  List<Widget> _dueCard(BuildContext context) {
    void pay(String total) => bpAct(
      context,
      action: 'Paying fees',
      simulate: () => bpOpen(context, PaymentReview(total: total)),
    );
    return switch (_s) {
      FeeState.normal => <Widget>[
        _DueCard(
          label: 'UPCOMING DUE',
          amount: '₹5,000',
          rows: const <(String, String)>[
            ('DUE DATE', 'Aug 1, 2024'),
            ('Course Plan', 'Vocal Foundation'),
          ],
          action: 'Pay Now',
          onAction: () => pay('₹5,900'),
        ),
      ],
      FeeState.overdue => <Widget>[
        _DueCard(
          label: 'OVERDUE INSTALLMENT',
          amount: '₹5,000',
          danger: true,
          rows: const <(String, String)>[
            ('DUE DATE', 'Jul 1, 2024'),
            ('Late Fee Interest', '₹250'),
            ('Course Plan', 'Vocal Foundation'),
          ],
          action: 'Pay Now — ₹5,250',
          onAction: () => pay('₹5,250'),
        ),
      ],
      FeeState.partial => <Widget>[
        _DueCard(
          label: 'PARTIALLY PAID',
          amount: 'August 2024',
          rows: const <(String, String)>[
            ('DUE DATE', 'Aug 1, 2024'),
            ('Installment Amount', '₹5,000'),
            ('Amount Paid', '₹2,500'),
            ('Remaining Due', '₹2,500'),
          ],
          action: 'Pay Remaining — ₹2,500',
          onAction: () => pay('₹2,500'),
        ),
      ],
      FeeState.pending => <Widget>[
        BpCard(
          borderColor: Bp.late,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'PENDING CONFIRMATION',
                style: Bp.sans(10, weight: Bp.bold, color: Bp.late),
              ),
              const SizedBox(height: SvSpace.s4),
              Text('August 2024', style: Bp.serif(20)),
              const SizedBox(height: SvSpace.s8),
              const BpKeyValue('AMOUNT', '₹5,000'),
              const SizedBox(height: SvSpace.s8),
              Text('Payment initiated via UPI', style: Bp.sans(12)),
              Text(
                'If not confirmed within 24 hours, please retry.',
                style: Bp.sans(12, color: Bp.muted),
              ),
              const SizedBox(height: SvSpace.s12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: BpButton(
                      'Check Status',
                      outlined: true,
                      onPressed: () => showSvToast(
                        context,
                        'Preview: still awaiting confirmation.',
                      ),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s12),
                  Expanded(
                    child: BpButton(
                      'Retry Payment',
                      onPressed: () => pay('₹5,900'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
      FeeState.cleared => <Widget>[
        BpEmpty(
          icon: LucideIcons.partyPopper,
          title: "You're all caught up!",
          message:
              'All 12 installments for Vocal Foundation 2024-25 have been '
              'paid. Your next enrollment period begins January 2025.',
          primary: 'Download Complete Statement',
          onPrimary: () => showShareSheet(
            context,
            title: 'Download & Share',
            actions: receiptActions,
          ),
        ),
        BpSectionTitle(
          'Recent Transactions',
          action: 'View All',
          onAction: () => bpOpen(context, const PaymentHistory()),
        ),
        for (final (String m, String d, String s) in _history.take(3))
          _TxnRow(month: m, detail: d, status: s),
      ],
    };
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({
    required this.label,
    required this.amount,
    required this.rows,
    required this.action,
    required this.onAction,
    this.danger = false,
  });

  final String label;
  final String amount;
  final List<(String, String)> rows;
  final String action;
  final VoidCallback onAction;
  final bool danger;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: !danger,
    borderColor: danger ? Bp.danger : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label,
          style: Bp.sans(
            10,
            weight: Bp.bold,
            color: danger ? Bp.danger : Bp.goldInk,
          ),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(amount, style: Bp.serif(28)),
        const SizedBox(height: SvSpace.s12),
        for (final (String k, String v) in rows) ...<Widget>[
          BpKeyValue(k, v),
          const SizedBox(height: SvSpace.s8),
        ],
        const SizedBox(height: SvSpace.s4),
        BpButton(
          action,
          onPressed: onAction,
          color: danger ? Bp.danger : Bp.maroon,
        ),
      ],
    ),
  );
}

class _TxnRow extends StatelessWidget {
  const _TxnRow({
    required this.month,
    required this.detail,
    required this.status,
  });

  final String month;
  final String detail;
  final String status;

  @override
  Widget build(BuildContext context) => BpCard(
    radius: 12,
    onTap: status == 'Paid'
        ? () => bpOpen(context, const PaymentDetail())
        : null,
    child: Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(month, style: Bp.sans(14, weight: Bp.semi)),
              const SizedBox(height: SvSpace.s4),
              Text(detail, style: Bp.sans(12, color: Bp.muted)),
            ],
          ),
        ),
        BpBadge.status(status),
      ],
    ),
  );
}

/// Figma `Fees / Payment History` (`12514:73035`) with `Sheet — Filter
/// History` (`12514:74351`).
class PaymentHistory extends StatefulWidget {
  const PaymentHistory({super.key});

  @override
  State<PaymentHistory> createState() => _PaymentHistoryState();
}

class _PaymentHistoryState extends State<PaymentHistory> {
  static const List<String> _f = <String>['All', 'Paid', 'Pending', 'Overdue'];
  int _filter = 0;
  bool _newest = true;

  static const List<(String, String, String)> _rows =
      <(String, String, String)>[
        ('July 2024', 'Jul 1, 2024 • ₹5,000', 'Paid'),
        ('June 2024', 'Jun 1, 2024 • ₹5,000', 'Paid'),
        ('May 2024', 'May 1, 2024 • ₹5,000', 'Paid'),
        ('April 2024', 'Apr 1, 2024 • ₹5,000', 'Paid'),
        ('March 2024', 'Mar 1, 2024 • ₹5,000', 'Paid'),
        ('February 2024', 'Feb 1, 2024 • ₹5,000', 'Paid'),
      ];

  @override
  Widget build(BuildContext context) {
    List<(String, String, String)> rows = <(String, String, String)>[
      for (final (String, String, String) r in _rows)
        if (_filter == 0 || r.$3 == _f[_filter]) r,
    ];
    if (!_newest) rows = rows.reversed.toList();
    return BpPage(
      title: 'Payment History',
      gap: 12,
      trailing: IconButton(
        tooltip: 'Filter transactions',
        onPressed: _filterSheet,
        icon: const Icon(LucideIcons.listFilter, color: Bp.maroon),
      ),
      children: <Widget>[
        BpChips(
          labels: _f,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '${rows.length} Transactions',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _newest = !_newest),
              icon: const Icon(
                LucideIcons.arrowUpDown,
                size: 14,
                color: Bp.goldInk,
              ),
              label: Text(
                _newest ? 'Newest First' : 'Oldest First',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
              ),
            ),
          ],
        ),
        if (rows.isEmpty)
          Text('No transactions match.', style: Bp.sans(14, color: Bp.muted)),
        for (final (String m, String d, String s) in rows)
          _TxnRow(month: m, detail: d, status: s),
        Column(
          children: <Widget>[
            Text(
              'Showing 6 of 12 transactions',
              style: Bp.sans(12, color: Bp.muted),
            ),
            TextButton(
              onPressed: () => showSvToast(
                context,
                'Preview: all sample transactions are shown.',
              ),
              child: Text(
                'Load More',
                style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _filterSheet() => showBpSheet<void>(
    context,
    title: 'Filter Transactions',
    children: (BuildContext sheet) {
      int picked = _filter;
      return <Widget>[
        Text(
          'Transaction Status',
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        StatefulBuilder(
          builder: (BuildContext c, StateSetter set) => BpChips(
            labels: _f,
            selected: picked,
            onSelected: (int i) => set(() => picked = i),
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        Text(
          'Date Range',
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        const BpKeyValue('From', '01/01/2024', size: 14),
        const SizedBox(height: SvSpace.s8),
        const BpKeyValue('To', '31/12/2024', size: 14),
        const SizedBox(height: SvSpace.s16),
        Text(
          'Academic Year',
          style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
        ),
        const SizedBox(height: SvSpace.s8),
        Text('Academic Year 2024-25', style: Bp.sans(14, weight: Bp.semi)),
        const SizedBox(height: SvSpace.s20),
        Row(
          children: <Widget>[
            Expanded(
              child: BpButton(
                'Reset',
                outlined: true,
                onPressed: () {
                  setState(() => _filter = 0);
                  Navigator.pop(sheet);
                },
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: BpButton(
                'Apply Filters',
                onPressed: () {
                  setState(() => _filter = picked);
                  Navigator.pop(sheet);
                },
              ),
            ),
          ],
        ),
      ];
    },
  );
}

/// Figma `Fees / Payment Detail` (`12514:72885`).
class PaymentDetail extends StatelessWidget {
  const PaymentDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Transaction Detail',
    children: <Widget>[
      const BpResultView(
        success: true,
        title: 'Payment Successful!',
        message: '₹5,000 received for Vocal Foundation.',
      ),
      const BpTitledCard(
        title: 'Payment Information',
        children: <Widget>[
          BpKeyValue('Transaction ID', 'TXN2024070100', size: 14),
          BpKeyValue('Date', 'July 1, 2024', size: 14),
          BpKeyValue('Amount', '₹5,000', size: 14),
          BpKeyValue('Payment Method', 'UPI - PhonePe', size: 14),
          BpKeyValue('Status', 'Paid', size: 14, valueColor: Bp.success),
          BpKeyValue('Reference Number', 'REF78456123', size: 14),
          BpKeyValue(
            'Description',
            'Monthly Installment - July 2024',
            size: 14,
          ),
          BpKeyValue('Course', 'Vocal Foundation', size: 14),
          BpKeyValue('Academic Session', '2024-25', size: 14),
        ],
      ),
      BpButton(
        'Download Receipt',
        onPressed: () => showShareSheet(
          context,
          title: 'Download & Share',
          actions: receiptActions,
        ),
      ),
      BpButton(
        'View Invoice',
        outlined: true,
        onPressed: () => bpOpen(context, const InvoiceDetail()),
      ),
    ],
  );
}

/// Figma `Fees / Installment Schedule` (`12514:73215`).
class InstallmentSchedule extends StatelessWidget {
  const InstallmentSchedule({super.key});

  static const List<String> _m = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec', //
  ];

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Installment Schedule',
    gap: 12,
    children: <Widget>[
      const MembershipCard(
        corner: '2024-25',
        title: 'Vocal Foundation — 2024-25',
        facts: <(String, String)>[('Total Plan Fee', '₹60,000')],
        subtitle: '12 Monthly Installments of ₹5,000 each',
      ),
      for (int i = 0; i < 12; i++)
        BpCard(
          radius: 12,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 72,
                child: Text(
                  '${_m[i]} 2024',
                  style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '₹5,000 Installment',
                      style: Bp.sans(14, weight: Bp.semi),
                    ),
                    Text(
                      'Due Date: 1st of the month',
                      style: Bp.sans(12, color: Bp.muted),
                    ),
                  ],
                ),
              ),
              BpBadge.status(
                i < 7
                    ? 'Paid'
                    : i == 7
                    ? 'Upcoming'
                    : 'Scheduled',
              ),
            ],
          ),
        ),
    ],
  );
}

/// Figma `Fees / Payment Review` (`12514:73485`) with `Dialog — Confirm
/// Payment` (`12514:74229`), then `Payment Processing` → `Payment
/// Success` / `Payment Failed`.
class PaymentReview extends StatefulWidget {
  const PaymentReview({super.key, this.total = '₹5,900'});

  final String total;

  @override
  State<PaymentReview> createState() => _PaymentReviewState();
}

class _PaymentReviewState extends State<PaymentReview> {
  String _method = 'UPI (PhonePe / GPay)';
  String? _coupon;

  Future<void> _pay() async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.creditCard,
      title: 'Confirm Payment',
      message:
          'You are about to pay ${widget.total} for your August 2024 '
          'installment via $_method. This amount includes ₹900 GST.',
      confirm: 'Confirm',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PaymentProcessing(
          method: _method,
          details: <(String, String)>[
            ('Amount', widget.total),
            ('Purpose', 'August 2024 Installment'),
            ('Payment Method', _method),
          ],
          success: (_) => FeePaymentResult(success: true, total: widget.total),
          failure: (_) => const FeePaymentResult(success: false),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Review Payment',
    children: <Widget>[
      BpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'PAYMENT ITEM',
              style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s4),
            Text('Monthly Installment — August 2024', style: Bp.serif(18)),
            Text(
              'Course: Vocal Foundation (2024-25)',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ),
      ),
      BpTitledCard(
        title: 'Summary',
        children: <Widget>[
          const BpKeyValue('Installment Amount', '₹5,000', size: 14),
          const BpKeyValue('Late Fee', '₹0', size: 14),
          const BpKeyValue('GST (18%)', '₹900', size: 14),
          const Divider(height: 1, color: Bp.border),
          BpKeyValue(
            'Total Payable',
            widget.total,
            size: 14,
            valueColor: Bp.maroon,
            valueWeight: Bp.bold,
          ),
        ],
      ),
      BpCard(
        radius: 12,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Selected Payment Method',
                    style: Bp.sans(12, color: Bp.muted),
                  ),
                  Text(_method, style: Bp.sans(14, weight: Bp.semi)),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                final String? m = await showPaymentMethodSheet(
                  context,
                  _method,
                );
                if (m != null) setState(() => _method = m);
              },
              child: Text(
                'Change',
                style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
              ),
            ),
          ],
        ),
      ),
      CouponRow(
        applied: _coupon,
        onTap: () async {
          final String? c = await showCouponSheet(context, _coupon);
          if (c != null && c.isNotEmpty) setState(() => _coupon = c);
        },
      ),
      BpButton('Pay ${widget.total}', onPressed: _pay),
    ],
  );
}

/// Figma `Fees / Payment Success` (`12514:73626`) and `Payment Failed`
/// (`12514:73751`).
class FeePaymentResult extends StatelessWidget {
  const FeePaymentResult({
    super.key,
    required this.success,
    this.total = '₹5,900',
  });

  final bool success;
  final String total;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Payment',
    children: <Widget>[
      if (success)
        BpResultView(
          success: true,
          title: 'Payment Successful!',
          message: '$total received for August 2024 installment.',
          details: const <(String, String)>[
            ('Transaction ID', 'TXN2024080100'),
            ('Date', 'August 1, 2024'),
          ],
          primary: 'Download Receipt',
          onPrimary: () => showShareSheet(
            context,
            title: 'Download & Share',
            actions: receiptActions,
          ),
          secondary: 'Return to Fee Status',
          onSecondary: () => Navigator.of(context).maybePop(),
        )
      else
        BpResultView(
          success: false,
          title: 'Payment Failed',
          message: 'Your payment could not be processed. No amount has been deducted.',
          details: const <(String, String)>[('Error Code', 'ERR_TIMEOUT')],
          primary: 'Try Again',
          onPrimary: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const PaymentReview()),
          ),
          secondary: 'Choose Another Method',
          onSecondary: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const PaymentReview()),
          ),
        ),
    ],
  );
}
