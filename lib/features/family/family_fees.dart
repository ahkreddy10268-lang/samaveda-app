import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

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
        StreamBuilder<List<Fee>>(
          stream: repository.fees(guardianId),
          builder: (BuildContext context, AsyncSnapshot<List<Fee>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<Fee> due = s.data!.where((Fee f) => !f.paid).toList()
              ..sort((Fee a, Fee b) => a.dueDate.compareTo(b.dueDate));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (due.isEmpty) _note('Nothing due right now.'),
                for (final Fee f in due) ...<Widget>[
                  _DueCard(fee: f, overdue: f.dueDate.compareTo(now) < 0),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Pay at your branch desk by cash, card or UPI. Your receipt '
                  'appears here straight away. Online payment isn’t available '
                  'in the app.',
                  style: Bp.sans(13, color: Bp.muted),
                ),
              ],
            );
          },
        ),
        const TpSection('Receipts'),
        StreamBuilder<List<Receipt>>(
          stream: repository.receipts(guardianId),
          builder: (BuildContext context, AsyncSnapshot<List<Receipt>> s) {
            if (s.hasError) return _note(_loadError);
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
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
      ],
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.fee, required this.overdue});
  final Fee fee;
  final bool overdue;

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
      ],
    ),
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
