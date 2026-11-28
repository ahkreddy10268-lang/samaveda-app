import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_page.dart';

/// Figma `screen-privacy-terms` is held until the academy supplies the text
/// (academy decision 2). The screen exists so the entry point is real.
class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) => const DetailPage(
    title: 'Privacy and terms',
    children: <Widget>[
      BrandEmptyState(
        icon: Icons.privacy_tip_outlined,
        title: 'Not published yet',
        message:
            "The academy's privacy policy and terms will appear here once "
            'the academy approves them. Until then, only test records are '
            'stored and no consent is collected.',
      ),
    ],
  );
}
