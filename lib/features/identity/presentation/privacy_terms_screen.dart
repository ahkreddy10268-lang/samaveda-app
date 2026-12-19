import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart' show callAcademy;
import '../../student/blueprint/bp_kit.dart';

/// Google Stitch GU01 Privacy & Terms, for every role and the guest app.
/// The official policy text is pending academy approval; until then the
/// page states the operational boundaries the app already enforces, and no
/// consent can be recorded.
class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    Widget muted(String s) =>
        Text(s, style: SvType.body.copyWith(color: c.textSecondaryAa));
    Widget card(String title, List<Widget> body, {bool sand = false}) => BpCard(
      sand: sand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: SvType.h3.copyWith(color: c.textPrimary)),
          const SizedBox(height: SvSpace.s8),
          ...body,
        ],
      ),
    );
    const String pending = 'Official policy content pending academy approval.';
    return BpPage(
      title: 'Privacy & Terms',
      gap: 16,
      children: <Widget>[
        Text('Legal & Data', style: SvType.label.copyWith(color: c.gold700)),
        muted(
          'Guardian and child data principles, access boundaries, and policy '
          'status.',
        ),
        card('Policy Notice', <Widget>[
          muted(
            '$pending Plain-language operational boundaries below reflect '
            'current app behaviour.',
          ),
        ], sand: true),
        card('Guardian & Child Data', <Widget>[
          for (final String s in const <String>[
            'A parent can view only children linked to their authorised '
                'account.',
            'Academy verification is used for all family-to-student linking.',
            'Certain consent functions remain unavailable until academy '
                'policy approval.',
            'A parent-submitted payment receipt does not grant or prove '
                'account access.',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s4),
              child: muted('• $s'),
            ),
        ]),
        card('Privacy Information', <Widget>[muted(pending)]),
        card('Terms of Use', <Widget>[muted(pending)]),
        card('Account & Access Guidance', <Widget>[
          muted(
            'Parent accounts are provisioned and linked by SaMaVeDa Academy. '
            'If you have questions about your data or linked records, please '
            'contact the academy directly.',
          ),
        ]),
        card('Guardian Consent', <Widget>[
          const Align(
            alignment: Alignment.centerLeft,
            child: SvChip(label: 'Awaiting Approval', tone: SvChipTone.warning),
          ),
          const SizedBox(height: SvSpace.s8),
          muted(
            "The academy's digital consent process is awaiting policy "
            'approval. No consent has been recorded in this build.',
          ),
          const SizedBox(height: SvSpace.s12),
          const SvPill(
            label: 'Record Consent (Awaiting Policy Approval)',
            onPressed: null,
          ),
        ]),
        card('Privacy Questions', <Widget>[
          muted(
            'For privacy or linking questions, reach SaMaVeDa Academy on '
            '+91 9866513521.',
          ),
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: 'Contact Academy',
            icon: Icons.call_outlined,
            style: SvPillStyle.outlined,
            onPressed: () => callAcademy(context),
          ),
        ]),
      ],
    );
  }
}
