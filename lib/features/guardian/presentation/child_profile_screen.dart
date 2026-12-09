import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/detail_page.dart';
import '../../../core/widgets/home_widgets.dart';
import '../../../core/widgets/pending_feature_card.dart';
import '../../../core/widgets/pill_button.dart';

/// Blueprint v2 P09 "Consent" (`12704:2341`): layout for when the academy
/// approves its consent form (decision 2). No legal text is drafted and
/// nothing is collected; the button stays disabled.
class ConsentLayoutScreen extends StatelessWidget {
  const ConsentLayoutScreen({
    super.key,
    required this.childName,
    required this.relationship,
  });

  final String childName;
  final String relationship;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return DetailPage(
      title: 'Consent for $childName',
      subtitle: 'Layout for when the academy approves its consent form',
      children: <Widget>[
        const PendingFeatureCard(
          icon: Icons.shield_outlined,
          title: 'Consent form not approved yet',
          message:
              'The approved wording, its version and date will be shown here '
              'in full. Nothing is collected until then.',
          waitingFor:
              'Academy decision 2: approved consent wording and '
              'verification process.',
        ),
        const SizedBox(height: SvSpace.s12),
        const LayoutPreviewNote(
          'Layout preview: no legal text is drafted here. '
          '[Approved consent text, version, effective date]',
        ),
        const SizedBox(height: SvSpace.s16),
        TextField(
          enabled: false,
          controller: TextEditingController(text: relationship),
          decoration: InputDecoration(
            labelText: 'Your relationship to $childName',
          ),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Ask the academy to correct this if it is wrong.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: SvSpace.s24),
        const PillButton.filled(label: 'Give consent', onPressed: null),
      ],
    );
  }
}
