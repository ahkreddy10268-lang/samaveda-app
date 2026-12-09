import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/brand_page.dart';
import '../../../core/widgets/detail_page.dart' show confirm;
import '../../../core/widgets/nav_row.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../discover/discover_routes.dart';
import '../domain/session.dart';
import 'privacy_terms_screen.dart';

/// The account tab of a signed-in role (Parent Account, Student Me,
/// Teacher More): who is signed in, privacy, help and a confirmed sign-out
/// (design decision D8).
class AccountTab extends StatelessWidget {
  const AccountTab({
    super.key,
    required this.session,
    required this.roleLabel,
    required this.signOutMessage,
    required this.onSignOut,
    this.title = 'Account',
    this.extra = const <Widget>[],
  });

  final ActiveSession session;
  final String roleLabel;
  final String signOutMessage;
  final VoidCallback onSignOut;
  final String title;

  /// Role-specific rows shown above Privacy (e.g. Teacher More shortcuts).
  final List<Widget> extra;

  Future<void> _signOut(BuildContext context) async {
    final bool ok = await confirm(
      context,
      title: 'Sign out?',
      message: signOutMessage,
      action: 'Sign out',
    );
    if (ok) onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? label = session.label;
    return BrandPage(
      title: title,
      children: <Widget>[
        const SizedBox(height: SvSpace.s24),
        Container(
          padding: const EdgeInsets.all(SvSpace.s16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(SvRadius.xl),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.verified_user_outlined, color: scheme.secondary),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(roleLabel, style: text.titleMedium),
                    if (label != null)
                      Text(
                        label,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ...extra,
        const SizedBox(height: SvSpace.s24),
        const SectionHeader(title: 'Privacy'),
        const SizedBox(height: SvSpace.s12),
        NavRow(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy and terms',
          subtitle: 'How the academy uses your information',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivacyTermsScreen()),
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        const SectionHeader(title: 'Help'),
        const SizedBox(height: SvSpace.s12),
        NavRow(
          icon: Icons.storefront_outlined,
          title: 'Visit a branch',
          subtitle: 'Find your nearest SaMaVeDa branch',
          onTap: () => DiscoverRoutes.branches(context),
        ),
        const SizedBox(height: SvSpace.s24),
        PillButton.outlined(
          label: 'Sign out',
          onPressed: () => _signOut(context),
        ),
      ],
    );
  }
}
