import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_payment.dart';
import 'bp_shell.dart';

/// Blueprint section 3 — Membership & Plans (22 frames). All plan names,
/// prices and dates are the blueprint's synthetic sample (preview only).

enum MembershipState { active, expiring, expired, none }

/// `MembershipCard`: maroon, radius 16, gold dot + SAAMAVEDA, STUDENT ID,
/// mandala watermark at 15 %, name and two facts.
class MembershipCard extends StatelessWidget {
  const MembershipCard({
    super.key,
    required this.title,
    this.subtitle,
    this.facts = const <(String, String)>[],
    this.badge,
    this.corner = 'STUDENT ID',
  });

  final String title;
  final String? subtitle;
  final List<(String, String)> facts;
  final String? badge;
  final String corner;

  @override
  Widget build(BuildContext context) {
    final String? sub = subtitle;
    final String? b = badge;
    return Container(
      decoration: BoxDecoration(
        color: Bp.maroon,
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -40,
            top: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.15,
              child: Image.asset(
                'assets/student/membership_watermark.jpg',
                fit: BoxFit.cover,
                width: 275,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SvSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Bp.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: SvSpace.s8),
                    Flexible(
                      child: Text(
                        'SaMaVeDa',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Bp.serif(14, color: Bp.white),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s12),
                    const Spacer(),
                    // Large text: the badge shrinks instead of overflowing.
                    Flexible(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: b != null
                              ? BpBadge(b, fill: Bp.gold, color: Bp.white)
                              : Text(
                                  corner,
                                  style: Bp.sans(
                                    10,
                                    weight: Bp.bold,
                                    color: Bp.gold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SvSpace.s32),
                Text(title, style: Bp.serif(22, color: Bp.white)),
                if (sub != null) ...<Widget>[
                  const SizedBox(height: SvSpace.s4),
                  Text(sub, style: Bp.sans(12, color: Bp.white)),
                ],
                if (facts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: SvSpace.s8),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final (String k, String v) in facts)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(k, style: Bp.sans(10, color: Bp.gold)),
                            const SizedBox(height: SvSpace.s4),
                            Text(
                              v,
                              style: Bp.sans(
                                12,
                                weight: Bp.semi,
                                color: Bp.white,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.text, {this.locked = false});
  final String text;
  final bool locked;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Icon(
        locked ? LucideIcons.lock : LucideIcons.check,
        size: 14,
        color: locked ? Bp.muted : Bp.success,
      ),
      const SizedBox(width: SvSpace.s8),
      Expanded(
        child: Text(
          text,
          style: Bp.sans(12, color: locked ? Bp.muted : Bp.ink),
        ),
      ),
    ],
  );
}

/// Figma `Membership / Overview`, `Expiring`, `Expired`, `No Membership`.
class MembershipOverview extends StatefulWidget {
  const MembershipOverview({super.key});

  @override
  State<MembershipOverview> createState() => _MembershipOverviewState();
}

class _MembershipOverviewState extends State<MembershipOverview> {
  MembershipState _state = MembershipState.active;

  @override
  Widget build(BuildContext context) {
    final bool synthetic = StudentScope.of(context).data.synthetic;
    final MembershipState s = synthetic ? _state : MembershipState.none;
    return BpPage(
      title: 'Membership',
      trailing: s == MembershipState.none
          ? null
          : PopupMenuButton<Widget>(
              tooltip: 'More membership options',
              icon: const Icon(LucideIcons.ellipsisVertical, color: Bp.maroon),
              color: Bp.white,
              onSelected: (Widget p) => bpOpen(context, p),
              itemBuilder: (_) => <PopupMenuEntry<Widget>>[
                for (final (String l, Widget p) in <(String, Widget)>[
                  ('Compare Plans', const ComparePlans()),
                  ('Renew Membership', const MembershipRenewal()),
                  ('Membership History', const MembershipHistory()),
                ])
                  PopupMenuItem<Widget>(value: p, child: Text(l)),
              ],
            ),
      children: <Widget>[
        if (synthetic)
          PreviewStateChips(
            labels: const <String>['Active', 'Expiring', 'Expired', 'None'],
            selected: _state.index,
            onSelected: (int i) =>
                setState(() => _state = MembershipState.values[i]),
          ),
        ...switch (s) {
          MembershipState.active => _active(context),
          MembershipState.expiring => _lapsing(context, expired: false),
          MembershipState.expired => _lapsing(context, expired: true),
          MembershipState.none => <Widget>[
            BpEmpty(
              icon: LucideIcons.idCard,
              title: 'No Active Membership',
              message:
                  "You don't have an active membership plan yet. Browse "
                  'available plans to start your musical journey with '
                  'SaMaVeDa Music Academy.',
              primary: 'Browse Plans',
              onPrimary: () => bpAct(
                context,
                action: 'Browsing plans',
                simulate: () => bpOpen(context, const ComparePlans()),
              ),
              link: 'Contact Support',
              onLink: () => openModule(context, BpModule.support),
            ),
          ],
        },
      ],
    );
  }

  List<Widget> _active(BuildContext context) => <Widget>[
    const MembershipCard(
      title: 'Testchild Five',
      facts: <(String, String)>[
        ('COURSE', 'Carnatic Vocal'),
        ('VALID THROUGH', 'Aug 2025'),
      ],
    ),
    const BpTitledCard(
      title: 'Plan Details',
      children: <Widget>[
        BpKeyValue('Enrollment Date', 'Jan 15, 2024'),
        BpKeyValue('Course Plan', 'Vocal Foundation'),
        BpKeyValue('Batch timing', 'Mon/Wed/Fri, 4-5 PM'),
        BpKeyValue('Current Branch', 'Gachibowli'),
      ],
    ),
    BpCard(
      sand: true,
      onTap: () => bpOpen(context, const BenefitsDetail()),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BpSectionTitle('Membership Benefits'),
          SizedBox(height: SvSpace.s12),
          _Check('Unlimited Classes & Remedial Sessions'),
          SizedBox(height: SvSpace.s8),
          _Check('Practice Studio Access (By Reservation)'),
          SizedBox(height: SvSpace.s8),
          _Check('Workshop & Concert Ticket Discounts'),
          SizedBox(height: SvSpace.s8),
          _Check('Prameya Certificate Level Eligibility'),
          SizedBox(height: SvSpace.s8),
          _Check('SaMaVeDa Music Academy Community Access'),
        ],
      ),
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const BpSectionTitle('Enrollment History'),
        const SizedBox(height: SvSpace.s8),
        BpCard(
          radius: 12,
          onTap: () => bpOpen(context, const MembershipHistory()),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Enrolled - Vocal Foundation',
                      style: Bp.sans(12, weight: Bp.bold),
                    ),
                    const SizedBox(height: SvSpace.s4),
                    Text('Jan 15, 2024', style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
              ),
              Text(
                'Active',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.success),
              ),
            ],
          ),
        ),
      ],
    ),
    Container(
      padding: const EdgeInsets.all(SvSpace.s12),
      decoration: BoxDecoration(
        color: Bp.white,
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: Bp.gold),
      ),
      child: Row(
        children: <Widget>[
          const Icon(LucideIcons.info, size: 16, color: Bp.goldInk),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Text(
              'Next scheduled renewal review: January 15, 2025',
              style: Bp.sans(12),
            ),
          ),
        ],
      ),
    ),
  ];

  List<Widget> _lapsing(BuildContext context, {required bool expired}) =>
      <Widget>[
        MembershipCard(
          title: 'Testchild Five',
          badge: expired ? 'Expired' : 'Expiring in 7 days',
          facts: const <(String, String)>[
            ('COURSE', 'Carnatic Vocal'),
            ('VALID THROUGH', 'Jan 15, 2025'),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(SvSpace.s12),
          decoration: BoxDecoration(
            color: expired ? Bp.dangerFill : Bp.lateFill,
            borderRadius: BorderRadius.circular(SvRadius.lg),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                LucideIcons.triangleAlert,
                size: 16,
                color: expired ? Bp.danger : Bp.late,
              ),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Text(
                  expired
                      ? 'Your membership expired on January 15, 2025. Some '
                            'benefits are no longer available.'
                      : 'Your membership expires on January 15, 2025. '
                            'Renew now to avoid interruption.',
                  style: Bp.sans(12),
                ),
              ),
            ],
          ),
        ),
        BpTitledCard(
          title: 'Plan Details',
          children: <Widget>[
            const BpKeyValue('Course Plan', 'Vocal Foundation'),
            if (expired)
              const BpKeyValue('Status', 'Inactive', valueColor: Bp.danger)
            else
              const BpKeyValue('Batch Timing', 'Mon/Wed/Fri, 4-5 PM'),
          ],
        ),
        BpTitledCard(
          title: expired
              ? 'Membership Benefits (Locked)'
              : 'Membership Benefits Retained',
          sand: true,
          gap: 8,
          children: <Widget>[
            _Check('Unlimited Classes & Remedial Sessions', locked: expired),
            _Check('Practice Studio Access', locked: expired),
          ],
        ),
        BpButton(
          expired ? 'Reactivate Membership' : 'Renew Now',
          onPressed: () => bpAct(
            context,
            action: 'Renewing a membership',
            simulate: () => bpOpen(context, const MembershipRenewal()),
          ),
        ),
      ];
}

/// Figma `Membership / Benefits Detail` (`12512:73335`).
class BenefitsDetail extends StatelessWidget {
  const BenefitsDetail({super.key});

  @override
  Widget build(BuildContext context) => const BpPage(
    title: 'Benefits',
    children: <Widget>[
      BpTitledCard(
        title: 'Learning Benefits',
        gap: 8,
        children: <Widget>[
          _Check('Unlimited Classes & Remedial Sessions'),
          _Check('Practice Studio Access (By Reservation)'),
          _Check('3 Core Intensive Sessions Per Week'),
        ],
      ),
      BpTitledCard(
        title: 'Events & Community',
        gap: 8,
        children: <Widget>[
          _Check('Workshop & Concert Ticket Discounts (15% off)'),
          _Check('SaMaVeDa Music Academy Community Access'),
          _Check('Annual Recital & Stage Participation'),
        ],
      ),
      BpTitledCard(
        title: 'Certifications',
        gap: 8,
        children: <Widget>[
          _Check('Prameya Certification Level Eligibility'),
          _Check('Digital Verified Certificate on Completion'),
          _Check('Personalized Progress Reports (Quarterly)'),
        ],
      ),
    ],
  );
}

/// Figma `Membership / Compare Plans` (`12512:72164`).
class ComparePlans extends StatelessWidget {
  const ComparePlans({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Compare Plans',
    children: <Widget>[
      for (final (String name, String price, List<String> items, bool current)
          in const <(String, String, List<String>, bool)>[
            (
              'Vocal Foundation',
              '₹5,000 / month',
              <String>[
                '3 sessions / week',
                'Basic Vocal Techniques & Swaras',
                'Group Theory Lessons',
                'Weekly Practice Studio Access (1 hr)',
              ],
              true,
            ),
            (
              'Vocal Advanced',
              '₹8,000 / month',
              <String>[
                '5 sessions / week',
                'Advanced Ragas & Manodharma',
                'Recording Studio Access (2 hrs/mo)',
                'Complimentary Guest Concert Tickets',
                'Personalized Mentor Feedback',
              ],
              false,
            ),
            (
              'Vocal Professional',
              '₹12,000 / month',
              <String>[
                '7 sessions / week',
                'Professional Concert Training & Slokas',
                'Unlimited Studio & Tech Access',
                '1-on-1 Masterclasses with Teachers',
                'Global Performance Platform Exposure',
              ],
              false,
            ),
          ])
        BpCard(
          borderColor: current ? Bp.maroon : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(name, style: Bp.serif(20))),
                  if (current) const BpBadge('CURRENT PLAN'),
                ],
              ),
              const SizedBox(height: SvSpace.s4),
              Text(
                price,
                style: Bp.sans(14, weight: Bp.bold, color: Bp.goldInk),
              ),
              const SizedBox(height: SvSpace.s12),
              for (final String i in items) ...<Widget>[
                _Check(i),
                const SizedBox(height: SvSpace.s8),
              ],
              if (!current) ...<Widget>[
                const SizedBox(height: SvSpace.s4),
                BpButton(
                  'Select Plan',
                  onPressed: () => bpAct(
                    context,
                    action: 'Changing plans',
                    simulate: () =>
                        bpOpen(context, UpgradePlan(plan: name, price: price)),
                  ),
                ),
              ],
            ],
          ),
        ),
    ],
  );
}

/// Figma `Membership / Upgrade Plan` (`12512:72346`) and `Dialog —
/// Confirm Upgrade` (`12512:73698`).
class UpgradePlan extends StatelessWidget {
  const UpgradePlan({
    super.key,
    this.plan = 'Vocal Advanced',
    this.price = '₹8,000 / month',
  });

  final String plan;
  final String price;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Upgrade Plan',
    children: <Widget>[
      MembershipCard(
        corner: 'UPGRADE AVAILABLE',
        title: '$plan Plan',
        subtitle: '₹8,000/month • 5 sessions/week',
      ),
      const BpTitledCard(
        title: "What's New",
        gap: 8,
        children: <Widget>[
          Text('• 2 Additional sessions per week'),
          Text('• Recording Studio Access (2 hrs/mo)'),
          Text('• Exclusive Masterclass & advanced workshop invitations'),
        ],
      ),
      const BpTitledCard(
        title: 'Billing Summary',
        children: <Widget>[
          BpKeyValue('Current Plan (Foundation)', '₹5,000/mo'),
          BpKeyValue('New Plan (Advanced)', '₹8,000/mo'),
          BpKeyValue('Difference / Month', '+ ₹3,000', valueColor: Bp.maroon),
          BpKeyValue('Prorated amount (Current cycle)', '₹1,200'),
        ],
      ),
      BpButton(
        'Confirm Upgrade',
        onPressed: () async {
          final bool ok = await showBpDialog(
            context,
            icon: LucideIcons.trendingUp,
            title: 'Upgrade Plan',
            message:
                'You are upgrading from Vocal Foundation to Vocal Advanced. '
                'Your monthly fee will increase from ₹5,000 to ₹8,000 '
                'starting next billing cycle.',
            confirm: 'Confirm Upgrade',
          );
          if (ok && context.mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => PaymentProcessing(
                  method: 'UPI',
                  details: const <(String, String)>[('Amount', '₹1,200')],
                  success: (_) => const MembershipPaymentResult(
                    success: true,
                    amount: '₹1,200',
                    purpose: 'Vocal Advanced upgrade',
                  ),
                  failure: (_) => const MembershipPaymentResult(success: false),
                ),
              ),
            );
          }
        },
      ),
    ],
  );
}

/// Figma `Membership / Renewal` (`12503:75265`) with `Sheet — Select
/// Duration` and `Dialog — Cancel Renewal`.
class MembershipRenewal extends StatefulWidget {
  const MembershipRenewal({super.key});

  @override
  State<MembershipRenewal> createState() => _MembershipRenewalState();
}

class _MembershipRenewalState extends State<MembershipRenewal> {
  bool _auto = true;

  Future<void> _toggleAuto(bool v) async {
    if (v) return setState(() => _auto = true);
    final bool cancel = await showBpDialog(
      context,
      icon: LucideIcons.refreshCwOff,
      danger: true,
      title: 'Cancel Auto-Renewal?',
      message:
          'Your membership will not auto-renew. You can still use all '
          'benefits until January 15, 2026. You can re-enable auto-renewal '
          'anytime.',
      confirm: 'Cancel Renewal',
      cancel: 'Keep Active',
    );
    if (cancel) setState(() => _auto = false);
  }

  Future<void> _duration() async {
    int picked = 2;
    final int? months = await showBpSheet<int>(
      context,
      title: 'Select Renewal Duration',
      children: (BuildContext sheet) => <Widget>[
        StatefulBuilder(
          builder: (BuildContext c, StateSetter set) => Column(
            children: <Widget>[
              for (final (int i, String t, String s, String? tag, bool green)
                  in const <(int, String, String, String?, bool)>[
                    (0, '3 Months — ₹15,000', '₹5,000 / month', null, false),
                    (
                      1,
                      '6 Months — ₹27,000',
                      '₹4,500 / month',
                      'SAVE 10%',
                      true,
                    ),
                    (
                      2,
                      '12 Months — ₹48,000',
                      '₹4,000 / month',
                      'BEST VALUE',
                      false,
                    ),
                  ]) ...<Widget>[
                BpOptionCard(
                  title: t,
                  subtitle: s,
                  tag: tag,
                  tagFill: green ? Bp.successFill : Bp.maroon,
                  tagColor: green ? Bp.success : Bp.white,
                  selected: picked == i,
                  onTap: () => set(() => picked = i),
                ),
                const SizedBox(height: SvSpace.s12),
              ],
              const SizedBox(height: SvSpace.s8),
              BpButton(
                'Continue',
                onPressed: () => Navigator.pop(sheet, picked),
              ),
            ],
          ),
        ),
      ],
    );
    if (months != null && mounted) bpOpen(context, const MembershipPayment());
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Renew Membership',
    children: <Widget>[
      const MembershipCard(
        corner: 'RENEWAL PORTAL',
        title: 'Vocal Foundation',
        subtitle: 'Testchild Five',
      ),
      const BpTitledCard(
        title: 'Current Plan',
        children: <Widget>[
          BpKeyValue('Current Plan', 'Vocal Foundation', size: 14),
          BpKeyValue('Batch Timing', 'Mon/Wed/Fri, 4-5 PM', size: 14),
          BpKeyValue('Branch', 'Gachibowli', size: 14),
          BpKeyValue(
            'Valid Until',
            'January 15, 2025',
            size: 14,
            valueColor: Bp.maroon,
          ),
        ],
      ),
      const BpTitledCard(
        title: 'Renewal Summary',
        sand: true,
        children: <Widget>[
          BpKeyValue('Renewal Period', 'Jan 2025 — Jan 2026'),
          BpKeyValue('Course Fee', '₹5,000/month'),
          BpKeyValue(
            'Total Due',
            '₹60,000/year',
            valueColor: Bp.maroon,
            valueWeight: Bp.bold,
          ),
        ],
      ),
      const BpTitledCard(
        title: 'Membership Benefits Retained',
        titleSize: 16,
        gap: 8,
        children: <Widget>[
          _Check('Unlimited Classes & Remedial Sessions'),
          _Check('Practice Studio Access'),
          _Check('Workshop & Concert Discounts'),
          _Check('Pramanaa Certification Eligibility'),
        ],
      ),
      BpCard(
        child: BpToggleRow(
          label: 'Enable Auto-Renewal',
          description: 'Secure seamless billing',
          value: _auto,
          onChanged: _toggleAuto,
        ),
      ),
      BpButton('Proceed to Payment', onPressed: _duration),
    ],
  );
}

/// Figma `Membership / Payment Method` (`12512:72493`) with the payment
/// method and coupon sheets and `Dialog — Confirm Renewal`.
class MembershipPayment extends StatefulWidget {
  const MembershipPayment({super.key});

  @override
  State<MembershipPayment> createState() => _MembershipPaymentState();
}

class _MembershipPaymentState extends State<MembershipPayment> {
  String _method = 'UPI (PhonePe, GPay, Paytm)';
  String? _coupon;

  Future<void> _pay() async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.refreshCw,
      title: 'Confirm Renewal',
      message:
          'Your Vocal Foundation membership will be renewed for another '
          'year. ₹60,000 will be charged to your payment method.',
      confirm: 'Confirm Renewal',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PaymentProcessing(
          method: _method,
          details: const <(String, String)>[],
          success: (_) => const MembershipPaymentResult(success: true),
          failure: (_) => const MembershipPaymentResult(success: false),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Payment',
    children: <Widget>[
      BpCard(
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'ITEM',
                    style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
                  ),
                ),
                Text(
                  'AMOUNT',
                  style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s8),
            const BpKeyValue(
              'Vocal Foundation Renewal (1 Year)',
              '₹60,000',
              size: 14,
            ),
          ],
        ),
      ),
      const BpSectionTitle('Select Payment Method'),
      for (final (IconData i, String m) in const <(IconData, String)>[
        (LucideIcons.smartphone, 'UPI (PhonePe, GPay, Paytm)'),
        (LucideIcons.creditCard, 'Credit or Debit Card'),
        (LucideIcons.landmark, failingMethod),
      ])
        BpMenuItem(
          icon: i,
          label: m,
          trailing: Icon(
            _method == m ? LucideIcons.circleCheck : LucideIcons.circle,
            size: 18,
            color: _method == m ? Bp.maroon : Bp.chevron,
          ),
          onTap: () async {
            final String? picked = m == 'UPI (PhonePe, GPay, Paytm)'
                ? m
                : await showPaymentMethodSheet(context, m);
            if (picked != null) setState(() => _method = picked);
          },
        ),
      CouponRow(
        applied: _coupon,
        onTap: () async {
          final String? c = await showCouponSheet(context, _coupon);
          if (c != null && c.isNotEmpty) setState(() => _coupon = c);
        },
      ),
      BpTitledCard(
        title: 'Summary',
        children: <Widget>[
          const BpKeyValue('Subtotal', '₹60,000', size: 14),
          const BpKeyValue('GST (18%)', '₹10,800', size: 14),
          BpKeyValue(
            'Discount',
            '- ₹0',
            size: 14,
            valueColor: _coupon == null ? Bp.ink : Bp.success,
          ),
          const Divider(height: 1, color: Bp.border),
          const BpKeyValue(
            'Total Payable',
            '₹70,800',
            size: 14,
            valueColor: Bp.maroon,
            valueWeight: Bp.bold,
          ),
        ],
      ),
      BpButton('Pay ₹70,800', onPressed: _pay),
    ],
  );
}

/// Figma `Membership / Payment Success` (`12512:72764`) and `Payment
/// Failed` (`12512:72887`).
class MembershipPaymentResult extends StatelessWidget {
  const MembershipPaymentResult({
    super.key,
    required this.success,
    this.amount = '₹70,800',
    this.purpose = 'Vocal Foundation renewal',
  });

  final bool success;
  final String amount;
  final String purpose;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Payment',
    children: <Widget>[
      if (success)
        BpResultView(
          success: true,
          title: 'Payment Successful!',
          message: '$amount received for $purpose.',
          details: const <(String, String)>[
            ('Transaction ID', 'TXN9876543210'),
          ],
          primary: 'Download Receipt',
          onPrimary: () => bpOpen(context, const ReceiptViewer()),
          secondary: 'View Membership',
          onSecondary: () => Navigator.of(context).maybePop(),
        )
      else
        BpResultView(
          success: false,
          title: 'Payment Failed',
          message:
              'Your payment could not be processed. No amount has been '
              'deducted from your account.',
          details: const <(String, String)>[
            ('Error Code', 'ERR_BANK_REJECTED'),
          ],
          primary: 'Try Again',
          onPrimary: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const MembershipPayment()),
          ),
          secondary: 'Choose Another Method',
          onSecondary: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const MembershipPayment()),
          ),
        ),
    ],
  );
}

/// Figma `Membership / Invoice Detail` (`12512:73195`).
class InvoiceDetail extends StatelessWidget {
  const InvoiceDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Invoice',
    children: <Widget>[
      BpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'INVOICE NUMBER',
                    style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
                  ),
                ),
                BpBadge.status('Paid'),
              ],
            ),
            const SizedBox(height: SvSpace.s4),
            Text('#INV-2025-0142', style: Bp.serif(22)),
            const SizedBox(height: SvSpace.s4),
            Text('Date: January 15, 2025', style: Bp.sans(12, color: Bp.muted)),
            Text('Testchild Five', style: Bp.sans(12, weight: Bp.semi)),
          ],
        ),
      ),
      const BpTitledCard(
        title: 'Plan Breakdown',
        children: <Widget>[
          BpKeyValue('Course Fee (Vocal Foundation)', '₹60,000', size: 14),
          BpKeyValue('GST (18%)', '₹10,800', size: 14),
          BpKeyValue(
            'Discount (Early Bird -5%)',
            '-₹3,000',
            size: 14,
            valueColor: Bp.success,
          ),
          Divider(height: 1, color: Bp.border),
          BpKeyValue('Total', '₹67,800', size: 14, valueWeight: Bp.bold),
          BpKeyValue(
            'Amount Paid',
            '₹67,800',
            size: 14,
            valueColor: Bp.success,
            valueWeight: Bp.bold,
          ),
        ],
      ),
      BpButton(
        'Download PDF',
        onPressed: () => bpOpen(context, const ReceiptViewer()),
      ),
      BpButton(
        'Share Invoice',
        outlined: true,
        onPressed: () => showShareSheet(
          context,
          title: 'Share Invoice',
          actions: invoiceShareActions,
        ),
      ),
    ],
  );
}

/// Figma `Membership / Receipt Viewer` (`12512:73487`).
class ReceiptViewer extends StatelessWidget {
  const ReceiptViewer({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Receipt',
    children: <Widget>[
      BpCard(
        padding: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('SaMaVeDa', textAlign: TextAlign.center, style: Bp.serif(22)),
            Text(
              'Music Academy',
              textAlign: TextAlign.center,
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s16),
            const Divider(height: 1, color: Bp.border),
            const SizedBox(height: SvSpace.s16),
            for (final (String k, String v) in const <(String, String)>[
              ('Receipt No', '#RCP-2025-0142'),
              ('Date', 'January 15, 2025'),
              ('Received From', 'Testchild Five'),
              ('Amount', '₹67,800'),
            ]) ...<Widget>[
              BpKeyValue(k, v, size: 14),
              const SizedBox(height: 10),
            ],
            Text(
              'Sixty-Seven Thousand Eight Hundred Only',
              textAlign: TextAlign.end,
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: 10),
            for (final (String k, String v) in const <(String, String)>[
              (
                'For',
                'Vocal Foundation Membership Renewal (Jan 2025 - Jan 2026)',
              ),
              ('Payment Method', 'UPI'),
              ('Transaction ID', 'TXN789456123'),
            ]) ...<Widget>[
              BpKeyValue(k, v, size: 14),
              const SizedBox(height: 10),
            ],
            const Center(child: BpBadge('PAID', fill: Bp.success, size: 14)),
          ],
        ),
      ),
      Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              'Download',
              onPressed: () => showShareSheet(
                context,
                title: 'Download & Share',
                actions: receiptActions,
              ),
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: BpButton(
              'Share',
              outlined: true,
              onPressed: () => showShareSheet(
                context,
                title: 'Share Invoice',
                actions: invoiceShareActions,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Figma `Membership / History` (`12512:73033`).
class MembershipHistory extends StatelessWidget {
  const MembershipHistory({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Membership History',
    gap: 12,
    children: <Widget>[
      for (final (String d, String t, String s, String? badge, bool invoice)
          in const <(String, String, String, String?, bool)>[
            (
              'Jan 2025',
              'Membership Renewed',
              'Vocal Foundation • Mon/Wed/Fri',
              'Active',
              false,
            ),
            (
              'Jan 2025',
              'Payment Received',
              '₹60,000 • Receipt #RCP-2025-0142',
              null,
              true,
            ),
            (
              'Jan 2024',
              'Membership Renewed',
              'Vocal Foundation • Mon/Wed/Fri',
              null,
              false,
            ),
            (
              'Jul 2023',
              'Upgraded to Vocal Foundation',
              'Switched from Carnatic Beginner',
              null,
              false,
            ),
            (
              'Jul 2023',
              'Payment Received',
              '₹36,000 • Upgrade Pro-rata',
              null,
              true,
            ),
            (
              'Jan 2023',
              'Initial Enrollment',
              'Carnatic Beginner Class',
              null,
              false,
            ),
          ])
        BpCard(
          radius: 12,
          onTap: invoice ? () => bpOpen(context, const InvoiceDetail()) : null,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: SvSpace.s64,
                child: Text(
                  d,
                  style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(t, style: Bp.sans(14, weight: Bp.semi)),
                    Text(s, style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
              ),
              if (badge != null) BpBadge.status(badge),
              if (invoice)
                const Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: Bp.chevron,
                ),
            ],
          ),
        ),
    ],
  );
}
