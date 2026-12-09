import 'package:material_ui/material_ui.dart';

import 'bp_certificates.dart';
import 'bp_downloads.dart';
import 'bp_profile.dart';
import 'bp_notifications.dart';
import 'bp_settings.dart';
import 'bp_support.dart';
import 'bp_shell.dart';

/// Blueprint modules. Membership, fees and payment screens are absent: no
/// student route reaches them until fees are set up (D87). Downloads,
/// Certificates and Support stay registered but no menu links to them until
/// the owner approves them (D97).
enum BpModule {
  profile('Personal Info'),
  achievements('Achievements'),
  downloads('Downloads'),
  settings('Settings'),
  helpFeedback('Help & Feedback'),
  certificates('Certificates'),
  support('Support Center'),
  storage('Storage'),
  security('Security'),
  rateApp('Rate SaMaVeDa Music Academy'),
  notifications('Notifications');

  const BpModule(this.title);
  final String title;
}

/// Opens [m]'s first blueprint screen.
void openModule(BuildContext context, BpModule m) {
  bpOpen(context, Builder(builder: moduleRoutes[m]!));
}

/// Every module's first blueprint screen.
final Map<BpModule, WidgetBuilder> moduleRoutes = <BpModule, WidgetBuilder>{
  BpModule.profile: (_) => const PersonalInfo(),
  BpModule.achievements: (_) => const AchievementsOverview(),
  BpModule.downloads: (_) => const DownloadsOverview(),
  BpModule.settings: (_) => const SettingsMain(),
  BpModule.helpFeedback: (_) => const HelpFeedback(),
  BpModule.certificates: (_) => const CertificatesOverview(),
  BpModule.support: (_) => const SupportCenter(),
  BpModule.storage: (_) => const StorageManagement(),
  BpModule.security: (_) => const SecurityOverview(),
  BpModule.rateApp: (_) => const RateApp(),
  BpModule.notifications: (_) => const NotificationsCenter(),
};
