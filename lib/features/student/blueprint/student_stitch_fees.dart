import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import 'bp_kit.dart';
import 'bp_shell.dart' show bpOpen;
import 'student_stitch_more.dart' show StudentEmpty;

/// Stitch adult-student fee screens (st-fees, st-feedetail, st-submitproof,
/// st-receipts). Students only reach them on the review build's sample
/// student: real accounts keep the "fees not set up" notice (D87) until the
/// academy sets fees up. Nothing here sends anything.
abstract final class StudentFeeSample {
  static const String student = 'Kavya Menon (Sample)';
  static const String amount = '₹ 3,000 (Sample)';

  /// (month, status).
  static const List<(String, String)> term = <(String, String)>[
    ('January 2027', 'Due'),
    ('December 2026', 'Submitted · Awaiting academy check'),
    ('November 2026', 'Paid'),
  ];

  /// (month, how, status, note).
  static const List<(String, String, String, String?)> history =
      <(String, String, String, String?)>[
        (
          'December 2026',
          'UPI · submitted 8 Dec',
          'Awaiting academy check',
          null,
        ),
        ('November 2026', 'Paid at office · 5 Nov', 'Paid', null),
        (
          'October 2026',
          'Bank transfer',
          'Not accepted',
          "Reference didn't match. Please resubmit.",
        ),
        ('September 2026', 'UPI · 6 Sep', 'Paid', null),
      ];
}

SvChipTone _tone(String status) => switch (status) {
  'Paid' => SvChipTone.positive,
  'Not accepted' => SvChipTone.error,
  'Due' => SvChipTone.brand,
  _ => SvChipTone.warning,
};

Widget _eyebrow(BuildContext context, String text) => Text(
  text,
  style: SvType.label.copyWith(color: SvColors.of(context).gold700),
);

/// st-fees.
class StudentFeesScreen extends StatelessWidget {
  const StudentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Fees & Payments',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Me · Fees'),
        Text(
          '${StudentFeeSample.student} · Violin Foundation · Gachibowli',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        Container(
          padding: const EdgeInsets.all(SvSpace.s16),
          decoration: BoxDecoration(
            color: c.brandFill,
            borderRadius: BorderRadius.circular(SvRadius.x2l),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Amount due',
                style: SvType.caption.copyWith(color: c.onBrand),
              ),
              Text(
                StudentFeeSample.amount,
                style: SvType.statNumber.copyWith(color: c.onBrand),
              ),
              Text(
                'Due 10 Jan 2027',
                style: SvType.caption.copyWith(color: c.onBrand),
              ),
              const SizedBox(height: SvSpace.s12),
              SvPill(
                label: 'Pay This Fee',
                style: SvPillStyle.gold,
                onPressed: () => bpOpen(context, const StudentFeeDetail()),
              ),
            ],
          ),
        ),
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'How payments work',
                style: SvType.bodyBold.copyWith(color: c.primary),
              ),
              const SizedBox(height: SvSpace.s4),
              Text(
                'Pay at the Gachibowli reception or transfer online and share '
                'your payment screenshot. The academy office confirms '
                'payments within 1–2 working days.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
        SvSectionHeader(title: 'This term'),
        for (final (String month, String status) in StudentFeeSample.term)
          SvNavRow(
            iconData: Icons.receipt_outlined,
            title: '$month · Monthly class fee',
            subtitle: '${StudentFeeSample.amount} · $status',
            onTap: () => bpOpen(
              context,
              status == 'Due'
                  ? const StudentFeeDetail()
                  : const StudentReceiptsScreen(),
            ),
          ),
        Text(
          "The academy office checks every payment. Once it's confirmed, "
          'your receipt shows up here.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        SvNavRow(
          iconData: Icons.receipt_long_outlined,
          title: 'Payment History & Receipts',
          onTap: () => bpOpen(context, const StudentReceiptsScreen()),
        ),
      ],
    );
  }
}

/// st-feedetail.
class StudentFeeDetail extends StatelessWidget {
  const StudentFeeDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'January 2027 Fee',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Fees'),
        BpCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Breakdown',
                      style: SvType.title.copyWith(color: c.primary),
                    ),
                  ),
                  const SvChip(label: 'Due', tone: SvChipTone.brand),
                ],
              ),
              Text(
                'Due by 10 Jan 2027',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s8),
              const SvInfoRow(label: 'Monthly class fee', value: '₹ 3,000'),
              const SvInfoRow(label: 'Course', value: 'Violin · Foundation'),
              const SvInfoRow(label: 'Branch', value: 'Gachibowli · In person'),
              const SvInfoRow(label: 'Classes this month', value: '8'),
              const SvInfoRow(
                label: 'Total due',
                value: StudentFeeSample.amount,
              ),
            ],
          ),
        ),
        SvSectionHeader(title: 'Ways to pay'),
        SvNavRow(
          iconData: Icons.storefront_outlined,
          title: 'Pay at the academy office',
          subtitle: 'Cash or card at Gachibowli reception',
          onTap: () => callAcademy(context),
        ),
        SvNavRow(
          iconData: Icons.upload_outlined,
          title: 'Pay online and share proof',
          subtitle: 'UPI or bank transfer, then upload the screenshot',
          onTap: () => bpOpen(context, const StudentShareProof()),
        ),
        SvNavRow(
          iconData: Icons.chat_outlined,
          title: 'Get help on WhatsApp',
          subtitle: 'The office will guide you',
          onTap: () => ExternalLinks.open(
            context,
            AcademyChannels.whatsApp(
              'Namaste SaMaVeDa Music Academy, I need help paying my fee.',
            ),
            failure: "Couldn't open WhatsApp. Call ${AcademyChannels.phone}.",
          ),
        ),
        SvPill(
          label: 'Share Payment Details',
          onPressed: () => bpOpen(context, const StudentShareProof()),
        ),
        SvTextAction(
          label: 'Contact the Office',
          onPressed: () => callAcademy(context),
        ),
        Text(
          "Paying for a child? Children's fees are managed from the parent "
          'account.',
          textAlign: TextAlign.center,
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}

/// st-submitproof: form, then "Details Submitted" (sample: nothing sent).
class StudentShareProof extends StatefulWidget {
  const StudentShareProof({super.key});

  static const String submitLabel = 'Submit for Checking';
  static const String referenceError =
      'Enter the reference so the office can match your payment.';

  @override
  State<StudentShareProof> createState() => _StudentShareProofState();
}

class _StudentShareProofState extends State<StudentShareProof> {
  int _method = 0;
  final TextEditingController _amount = TextEditingController(text: '3000');
  final TextEditingController _date = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    for (final TextEditingController t in <TextEditingController>[
      _amount,
      _date,
      _reference,
      _note,
    ]) {
      t.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (_reference.text.trim().isEmpty) {
      SvHaptics.medium();
      setState(() => _error = StudentShareProof.referenceError);
      return;
    }
    SvHaptics.success();
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    if (_sent) {
      return BpPage(
        title: 'Details Submitted',
        gap: 12,
        children: <Widget>[
          const Center(child: SvIconTile(Icons.check_circle_outline_rounded)),
          Text(
            "We'll let you know once the office confirms your payment.",
            textAlign: TextAlign.center,
            style: SvType.body.copyWith(color: c.textPrimary),
          ),
          Text(
            'Sample walk-through: nothing was sent to the academy.',
            textAlign: TextAlign.center,
            style: SvType.caption.copyWith(color: c.gold700),
          ),
          SvPill(
            label: 'Back to Fees',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SvTextAction(
            label: 'View History',
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const StudentReceiptsScreen(),
              ),
            ),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Share Payment Details',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'January 2027 Fee · ${StudentFeeSample.amount}'),
        Text(
          'Payment method',
          style: SvType.bodyBold.copyWith(color: c.textPrimary),
        ),
        SvSegmented(
          options: const <String>['UPI', 'Bank transfer', 'Other'],
          selected: _method,
          onChanged: (int i) => setState(() => _method = i),
        ),
        SvField(
          label: 'Amount paid',
          controller: _amount,
          prefixText: '₹ ',
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
        ),
        SvField(label: 'Payment date', controller: _date),
        SvField(
          label: 'Transaction / UTR reference',
          controller: _reference,
          helper: 'Found in your payment app',
          error: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        BpCard(
          child: Row(
            children: <Widget>[
              const SvIconTile(Icons.upload_outlined),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Upload screenshot or receipt',
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      'JPG, PNG or PDF, up to 5 MB. Uploading opens when the '
                      'academy sets up file storage.',
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SvField(
          label: 'Note for the office (optional)',
          controller: _note,
          maxLines: 3,
        ),
        SvPill(label: StudentShareProof.submitLabel, onPressed: _submit),
        Text(
          'The academy office checks payments, usually within 1–2 working '
          'days.',
          textAlign: TextAlign.center,
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}

/// st-receipts: history filter and receipt preview.
class StudentReceiptsScreen extends StatefulWidget {
  const StudentReceiptsScreen({super.key, this.empty = false});

  /// Stitch "Empty State Preview".
  final bool empty;

  static const List<String> filters = <String>[
    'All',
    'Paid',
    'Awaiting check',
    'Not accepted',
  ];

  @override
  State<StudentReceiptsScreen> createState() => _StudentReceiptsScreenState();
}

class _StudentReceiptsScreenState extends State<StudentReceiptsScreen> {
  String _filter = 'All';

  bool _matches(String status) => switch (_filter) {
    'All' => true,
    'Awaiting check' => status.startsWith('Awaiting'),
    _ => status == _filter,
  };

  void _receipt(BuildContext context) {
    final SvColors c = SvColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: c.surface,
      builder: (BuildContext sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.s20,
            0,
            SvSpace.s20,
            SvSpace.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Receipt SMV-RCPT-0112 (Sample)',
                style: SvType.h2.copyWith(color: c.primary),
              ),
              const SizedBox(height: SvSpace.s8),
              const SvChip(label: 'Confirmed', tone: SvChipTone.positive),
              const SizedBox(height: SvSpace.s8),
              const SvInfoRow(
                label: 'Student',
                value: StudentFeeSample.student,
              ),
              const SvInfoRow(label: 'Course', value: 'Violin · Foundation'),
              const SvInfoRow(label: 'Branch', value: 'Gachibowli'),
              const SvInfoRow(label: 'Amount', value: StudentFeeSample.amount),
              const SvInfoRow(label: 'Method', value: 'Paid at office'),
              const SvInfoRow(label: 'Date', value: '5 Nov 2026'),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Confirmed by academy office',
                style: SvType.caption.copyWith(color: c.successAa),
              ),
              const SizedBox(height: SvSpace.s8),
              Text(
                'Downloading and sharing receipts open when the academy '
                'issues them in the app.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return BpPage(
      title: 'Payment History',
      gap: 12,
      children: <Widget>[
        _eyebrow(context, 'Fees'),
        if (widget.empty)
          const StudentEmpty(
            Icons.music_note_rounded,
            'No payments yet',
            'Your payments and receipts will appear here.',
          )
        else ...<Widget>[
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s8,
            children: <Widget>[
              for (final String f in StudentReceiptsScreen.filters)
                SvChoice(
                  label: f,
                  selected: _filter == f,
                  onTap: () => setState(() => _filter = f),
                ),
            ],
          ),
          for (final (String month, String how, String status, String? note)
              in StudentFeeSample.history)
            if (_matches(status))
              BpCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$month · ${StudentFeeSample.amount}',
                      style: SvType.bodyBold.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      how,
                      style: SvType.caption.copyWith(color: c.textSecondaryAa),
                    ),
                    const SizedBox(height: SvSpace.s8),
                    SvChip(label: status, tone: _tone(status)),
                    if (note case final String n) ...<Widget>[
                      const SizedBox(height: SvSpace.s4),
                      Text(n, style: SvType.caption.copyWith(color: c.errorAa)),
                    ],
                    if (status == 'Paid')
                      SvTextAction(
                        label: 'View Receipt',
                        onPressed: () => _receipt(context),
                      ),
                    if (status == 'Not accepted')
                      SvTextAction(
                        label: 'Resubmit',
                        onPressed: () =>
                            bpOpen(context, const StudentShareProof()),
                      ),
                  ],
                ),
              ),
        ],
      ],
    );
  }
}
