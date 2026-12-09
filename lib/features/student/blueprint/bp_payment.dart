import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import 'bp_kit.dart';
import 'bp_shell.dart';

/// Shared payment pieces of the Membership and Fees flows. Payments exist
/// only as a preview simulation (D65): real builds stop at [bpAct].

/// Preview rule: Net Banking simulates the blueprint's failure screens.
const String failingMethod = 'Net Banking';

/// Figma `Membership / Sheet — Payment Method` (`12512:73816`).
Future<String?> showPaymentMethodSheet(BuildContext context, String current) =>
    showBpSheet<String>(
      context,
      title: 'Choose Payment Method',
      children: (BuildContext sheet) {
        String picked = current;
        return <Widget>[
          StatefulBuilder(
            builder: (BuildContext c, StateSetter set) => Column(
              children: <Widget>[
                for (final (String m, String sub) in const <(String, String)>[
                  ('UPI (Google Pay)', 'ananya@okaxis • Linked'),
                  ('UPI (PhonePe)', 'ananyasharma@ybl'),
                  ('Credit Card', 'Visa ending in •••• 4521'),
                  ('Debit Card', 'Mastercard ending in •••• 8834'),
                  (failingMethod, 'All major Indian banks supported'),
                ]) ...<Widget>[
                  BpOptionCard(
                    title: m,
                    subtitle: sub,
                    selected: picked == m,
                    onTap: () => set(() => picked = m),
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
        ];
      },
    );

/// Figma `Membership / Sheet — Apply Coupon` (`12512:73907`). Returns the
/// applied code.
Future<String?> showCouponSheet(BuildContext context, String? applied) =>
    showBpSheet<String>(
      context,
      title: 'Apply Coupon',
      children: (BuildContext sheet) {
        final TextEditingController code = TextEditingController();
        return <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code',
                    hintStyle: Bp.sans(14, color: Bp.chevron),
                    filled: true,
                    fillColor: Bp.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      borderSide: const BorderSide(color: Bp.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SvSpace.s12),
              SizedBox(
                width: 96,
                child: BpButton(
                  'Apply',
                  onPressed: () =>
                      Navigator.pop(sheet, code.text.trim().toUpperCase()),
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s20),
          Text('Available Offers', style: Bp.serif(18)),
          const SizedBox(height: SvSpace.s12),
          for (final (String c, String d, String v)
              in const <(String, String, String)>[
                ('RENEW10', '10% off on renewal', 'Valid until Jan 15, 2025'),
                (
                  'LOYALTY20',
                  '20% loyalty discount',
                  'Valid until Dec 31, 2024',
                ),
              ]) ...<Widget>[
            BpCard(
              radius: 12,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          c,
                          style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                        ),
                        Text(d, style: Bp.sans(12)),
                        Text(v, style: Bp.sans(10, color: Bp.muted)),
                      ],
                    ),
                  ),
                  if (applied == c)
                    const BpBadge(
                      'Applied',
                      fill: Bp.successFill,
                      color: Bp.success,
                    )
                  else
                    TextButton(
                      onPressed: () => Navigator.pop(sheet, c),
                      child: Text(
                        'Apply',
                        style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: SvSpace.s12),
          ],
        ];
      },
    );

/// Figma `… / Payment Processing` (`12512:72648`, `12520:73734`): a short
/// processing screen, then success or failure (preview only).
class PaymentProcessing extends StatefulWidget {
  const PaymentProcessing({
    super.key,
    required this.method,
    required this.details,
    required this.success,
    required this.failure,
  });

  final String method;
  final List<(String, String)> details;
  final WidgetBuilder success;
  final WidgetBuilder failure;

  @override
  State<PaymentProcessing> createState() => _PaymentProcessingState();
}

class _PaymentProcessingState extends State<PaymentProcessing> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: widget.method == failingMethod
              ? widget.failure
              : widget.success,
        ),
      );
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: BpPage(
      title: 'Payment',
      back: false,
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        const Center(
          child: SizedBox(
            width: SvSpace.s64,
            height: 64,
            child: CircularProgressIndicator(color: Bp.maroon, strokeWidth: 4),
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            'Processing Payment...',
            textAlign: TextAlign.center,
            style: Bp.serif(24),
          ),
        ),
        Text(
          'Please do not close this screen or press back.',
          textAlign: TextAlign.center,
          style: Bp.sans(14, color: Bp.muted),
        ),
        if (widget.details.isNotEmpty)
          BpTitledCard(
            title: 'Transaction Details',
            children: <Widget>[
              for (final (String k, String v) in widget.details)
                BpKeyValue(k, v, size: 14),
            ],
          ),
      ],
    ),
  );
}

/// Figma `… / Sheet — Download Receipt` and `Sheet — Share Invoice`.
Future<void> showShareSheet(
  BuildContext context, {
  required String title,
  required List<(IconData, String)> actions,
}) => showBpSheet<void>(
  context,
  title: title,
  children: (BuildContext sheet) => <Widget>[
    for (final (IconData i, String l) in actions)
      BpSheetAction(
        icon: i,
        label: l,
        onTap: () {
          Navigator.pop(sheet);
          bpAct(
            context,
            action: l,
            simulate: () =>
                showSvToast(context, 'Preview: $l — nothing is sent or saved.'),
          );
        },
      ),
  ],
);

const List<(IconData, String)> invoiceShareActions = <(IconData, String)>[
  (LucideIcons.messageCircle, 'WhatsApp'),
  (LucideIcons.mail, 'Email'),
  (LucideIcons.download, 'Download PDF'),
  (LucideIcons.copy, 'Copy Link'),
  (LucideIcons.ellipsis, 'More Options'),
];

const List<(IconData, String)> receiptActions = <(IconData, String)>[
  (LucideIcons.download, 'Download Receipt (PDF)'),
  (LucideIcons.fileText, 'Download Invoice (PDF)'),
  (LucideIcons.messageCircle, 'Share via WhatsApp'),
  (LucideIcons.mail, 'Share via Email'),
  (LucideIcons.copy, 'Copy Transaction Link'),
];

/// Row with a coupon entry (`Apply Coupon / Promo Code`).
class CouponRow extends StatelessWidget {
  const CouponRow({super.key, required this.applied, required this.onTap});

  final String? applied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BpCard(
    radius: 12,
    onTap: onTap,
    child: Row(
      children: <Widget>[
        const Icon(LucideIcons.tag, size: 16, color: Bp.maroon),
        const SizedBox(width: SvSpace.s12),
        Expanded(
          child: Text(
            applied == null
                ? 'Apply Coupon / Promo Code'
                : 'Coupon $applied applied',
            style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
          ),
        ),
        const Icon(LucideIcons.chevronRight, size: 16, color: Bp.chevron),
      ],
    ),
  );
}

/// Preview-only state switch for blueprint frames that are variants of
/// one screen (D67). Never shown with real data.
class PreviewStateChips extends StatelessWidget {
  const PreviewStateChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        'Preview state',
        style: Bp.sans(10, weight: Bp.bold, color: Bp.goldInk, spacing: 0.6),
      ),
      const SizedBox(height: 6),
      BpChips(labels: labels, selected: selected, onSelected: onSelected),
    ],
  );
}
