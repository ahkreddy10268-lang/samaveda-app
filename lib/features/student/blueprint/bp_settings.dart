import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../identity/presentation/privacy_terms_screen.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_notifications.dart';
import 'bp_profile.dart';
import 'bp_shell.dart';
import '../../sound/sound_screens.dart';

/// Blueprint sections 10 (Settings & Preferences, 20 frames) and 11
/// (Security Center, 27 frames). Device names, locations and codes are
/// synthetic sample data (preview only). Only Log Out acts on the real
/// account; every other account action is simulated in preview and
/// reported as not available in real builds (D65).

void _toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Widget _group(String title, List<Widget> rows) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    Text(
      title.toUpperCase(),
      style: Bp.sans(10, weight: Bp.bold, color: Bp.muted, spacing: 0.8),
    ),
    const SizedBox(height: 8),
    for (int i = 0; i < rows.length; i++) ...<Widget>[
      if (i > 0) const SizedBox(height: 8),
      rows[i],
    ],
  ],
);

/// Sends [page] to a "Saved" result after a confirm, as Figma `Settings /
/// Saved Confirmation` (`12527:76996`).
void _saved(BuildContext context) => bpAct(
  context,
  action: 'Saving settings',
  simulate: () => bpOpen(
    context,
    BpPage(
      title: 'Settings',
      children: <Widget>[
        Builder(
          builder: (BuildContext c) => BpResultView(
            success: true,
            title: 'Settings Saved',
            message: 'Your preferences have been updated successfully.',
            primary: 'Back to Settings',
            onPrimary: () => Navigator.of(c).maybePop(),
          ),
        ),
      ],
    ),
  ),
);

/// Choice sheet (`Sheet — Language`, `Appearance`, `Timezone`).
Future<String?> _choose(
  BuildContext context,
  String title,
  List<(String, String?)> options,
  String current,
) => showBpSheet<String>(
  context,
  title: title,
  children: (BuildContext s) {
    String picked = current;
    return <Widget>[
      StatefulBuilder(
        builder: (BuildContext c, StateSetter set) => Column(
          children: <Widget>[
            for (final (String o, String? sub) in options) ...<Widget>[
              BpOptionCard(
                title: o,
                subtitle: sub,
                selected: picked == o,
                onTap: () => set(() => picked = o),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            BpButton('Apply', onPressed: () => Navigator.pop(s, picked)),
          ],
        ),
      ),
    ];
  },
);

/// Figma `Settings / Main` (`12475:16241`).
class SettingsMain extends StatefulWidget {
  const SettingsMain({super.key});

  @override
  State<SettingsMain> createState() => _SettingsMainState();
}

class _SettingsMainState extends State<SettingsMain> {
  String _lang = 'English';
  String _look = 'Light Mode';
  bool _wifi = true;

  Future<void> _logOut() async {
    final StudentScope scope = StudentScope.of(context);
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.logOut,
      title: 'Log Out?',
      message: 'You will need to sign in again to access your account, courses, and practice materials.',
      confirm: 'Log Out',
    );
    if (ok && mounted) {
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
      scope.onSignOut();
    }
  }

  Future<void> _delete() async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.trash2,
      danger: true,
      title: 'Delete Account?',
      message: 'This action is permanent and cannot be undone. All your course progress, certificates, achievements, and practice recordings will be permanently deleted.',
      confirm: 'Delete Account',
    );
    if (ok && mounted) {
      await bpAct(
        context,
        action: 'Deleting an account',
        simulate: () => bpOpen(context, const AccountDeleted()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool sample = StudentScope.of(context).data.synthetic;
    return BpPage(
      title: 'Settings',
      children: <Widget>[
        _group('Account', <Widget>[
          BpMenuItem(
            icon: LucideIcons.user,
            label: 'Personal Information',
            onTap: () => bpOpen(context, const PersonalInfo()),
          ),
          BpMenuItem(
            icon: LucideIcons.shieldCheck,
            label: 'Security',
            onTap: () => bpOpen(context, const SecurityOverview()),
          ),
          BpMenuItem(
            icon: LucideIcons.lock,
            label: 'Privacy',
            onTap: () => bpOpen(context, const PrivacySettings()),
          ),
          BpMenuItem(
            icon: LucideIcons.smartphone,
            label: 'Connected Devices',
            description: sample ? '2 Active' : null,
            onTap: () => bpOpen(context, const ConnectedDevices()),
          ),
        ]),
        _group('Preferences', <Widget>[
          BpMenuItem(
            icon: LucideIcons.volume2,
            label: 'Sound',
            description: 'Swara sounds and your Sa',
            onTap: () => bpOpen(context, const SoundSettingsScreen()),
          ),
          BpMenuItem(
            icon: LucideIcons.inbox,
            label: 'Notifications',
            description: 'Messages from the academy',
            onTap: () => bpOpen(context, const NotificationsCenter()),
          ),
          BpMenuItem(
            icon: LucideIcons.bell,
            label: 'Notification preferences',
            onTap: () => bpOpen(context, const NotificationPreferences()),
          ),
          BpMenuItem(
            icon: LucideIcons.languages,
            label: 'Language',
            description: _lang,
            onTap: () async {
              final String? v = await _choose(
                context,
                'Select Language',
                const <(String, String?)>[
                  ('English', null),
                  ('Hindi', null),
                  ('Telugu', null),
                  ('Tamil', null),
                  ('Kannada', null),
                  ('Malayalam', null),
                  ('Sanskrit', null),
                ],
                _lang,
              );
              if (v == null || !context.mounted) return;
              if (v == 'English') return setState(() => _lang = v);
              await bpAct(
                context,
                action: '$v language',
                simulate: () => setState(() => _lang = v),
              );
            },
          ),
          BpMenuItem(
            icon: LucideIcons.sun,
            label: 'Appearance',
            description: _look,
            onTap: () async {
              final String? v = await _choose(
                context,
                'Appearance',
                const <(String, String?)>[
                  ('Light Mode', 'Default bright theme'),
                  ('Dark Mode', 'Easier on eyes in low light'),
                  ('System Default', 'Match device settings'),
                ],
                _look,
              );
              if (v == null || !context.mounted) return;
              if (v == 'Light Mode') return setState(() => _look = v);
              await bpAct(
                context,
                action: v,
                simulate: () => setState(() => _look = v),
              );
            },
          ),
          BpMenuItem(
            icon: LucideIcons.globe,
            label: 'Time Zone',
            description: 'IST — India Standard Time',
            onTap: () =>
                _choose(context, 'Time Zone', const <(String, String?)>[
                  ('IST — India Standard Time', 'UTC+5:30'),
                  ('GST — Gulf Standard Time', 'UTC+4:00'),
                  ('SGT — Singapore Time', 'UTC+8:00'),
                  ('EST — Eastern Standard Time', 'UTC-5:00'),
                  ('PST — Pacific Standard Time', 'UTC-8:00'),
                ], 'IST — India Standard Time'),
          ),
        ]),
        _group('App Settings', <Widget>[
          BpCard(
            child: BpToggleRow(
              label: 'Auto-download on Wi-Fi',
              value: _wifi,
              onChanged: (bool v) => setState(() => _wifi = v),
            ),
          ),
          BpMenuItem(
            icon: LucideIcons.hardDrive,
            label: 'Storage Usage',
            description: sample ? '2.8 GB' : null,
            onTap: () => bpOpen(context, const StorageManagement()),
          ),
          BpMenuItem(
            icon: LucideIcons.accessibility,
            label: 'Accessibility',
            onTap: () => bpOpen(context, const AccessibilitySettings()),
          ),
        ]),
        _group('About', <Widget>[
          BpMenuItem(
            icon: LucideIcons.info,
            label: 'About SaMaVeDa Music Academy',
            onTap: () => bpOpen(context, const AboutSaamaveda()),
          ),
          BpMenuItem(
            icon: LucideIcons.fileText,
            label: 'Terms & Conditions',
            onTap: () => bpOpen(context, const PrivacyTermsScreen()),
          ),
          BpMenuItem(
            icon: LucideIcons.shield,
            label: 'Privacy Policy',
            onTap: () => bpOpen(context, const PrivacyTermsScreen()),
          ),
        ]),
        BpButton('Log Out', outlined: true, onPressed: _logOut),
        BpMenuItem(
          icon: LucideIcons.trash2,
          label: 'Delete Account',
          danger: true,
          onTap: _delete,
        ),
        Text(
          'SaMaVeDa Music Academy v1.0.0',
          textAlign: TextAlign.center,
          style: Bp.sans(10, color: Bp.muted),
        ),
      ],
    );
  }
}

/// Figma `Settings / Account Deleted` (`12527:77116`) — preview only: the
/// account is not deleted.
class AccountDeleted extends StatelessWidget {
  const AccountDeleted({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: '',
    back: false,
    children: <Widget>[
      BpResultView(
        success: true,
        icon: LucideIcons.userX,
        title: 'Account Deleted',
        message: 'Preview: nothing was deleted. Your account has been permanently deleted. We hope to see you again on your musical journey.',
        primary: 'Go to Home',
        onPrimary: () {
          Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
          StudentScope.of(context).selectTab(StudentShell.home);
        },
      ),
    ],
  );
}

/// A preferences page with toggles, `Dialog — Discard Changes` on leaving
/// unsaved and `Dialog — Reset Preferences`.
class _TogglePage extends StatefulWidget {
  const _TogglePage({required this.title, required this.groups, this.footer});

  final String title;
  final List<(String, List<(String, String?, bool)>)> groups;
  final String? footer;

  @override
  State<_TogglePage> createState() => _TogglePageState();
}

class _TogglePageState extends State<_TogglePage> {
  late final Map<String, bool> _v = <String, bool>{
    for (final (String, List<(String, String?, bool)>) g in widget.groups)
      for (final (String l, String? _, bool on) in g.$2) l: on,
  };
  bool _dirty = false;

  Future<void> _leave() async {
    final NavigatorState nav = Navigator.of(context);
    final bool discard = await showBpDialog(
      context,
      icon: LucideIcons.triangleAlert,
      title: 'Discard Changes?',
      message: 'You have unsaved changes to your settings. Are you sure you want to leave without saving?',
      confirm: 'Discard',
      cancel: 'Keep Editing',
    );
    if (discard) nav.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (bool did, _) {
      if (!did) _leave();
    },
    child: BpPage(
      title: widget.title,
      children: <Widget>[
        for (final (String g, List<(String, String?, bool)> rows)
            in widget.groups)
          _group(g, <Widget>[
            for (final (String l, String? d, bool _) in rows)
              BpCard(
                child: BpToggleRow(
                  label: l,
                  description: d,
                  value: _v[l]!,
                  onChanged: (bool x) => setState(() {
                    _v[l] = x;
                    _dirty = true;
                  }),
                ),
              ),
          ]),
        if (widget.footer case final String f)
          Text(
            f,
            textAlign: TextAlign.center,
            style: Bp.sans(12, color: Bp.muted),
          ),
        BpButton(
          'Save',
          onPressed: () {
            setState(() => _dirty = false);
            _saved(context);
          },
        ),
        BpButton(
          'Reset Preferences',
          outlined: true,
          onPressed: () async {
            final bool ok = await showBpDialog(
              context,
              icon: LucideIcons.rotateCcw,
              danger: true,
              title: 'Reset Preferences?',
              message: 'All notification, privacy, and app preferences will be restored to their default values. This cannot be undone.',
              confirm: 'Reset All',
            );
            if (ok) {
              setState(() {
                for (final (String, List<(String, String?, bool)>) g
                    in widget.groups) {
                  for (final (String l, String? _, bool on) in g.$2) {
                    _v[l] = on;
                  }
                }
                _dirty = false;
              });
            }
          },
        ),
      ],
    ),
  );
}

/// Figma `Settings / Notification Preferences` (`12475:16356`).
class NotificationPreferences extends StatelessWidget {
  const NotificationPreferences({super.key});

  @override
  Widget build(BuildContext context) => const _TogglePage(
    title: 'Notifications',
    groups: <(String, List<(String, String?, bool)>)>[
      (
        'Push Notifications',
        <(String, String?, bool)>[
          ('Push Notifications', 'Enable general instant alerts', true),
        ],
      ),
      (
        'Learning',
        <(String, String?, bool)>[
          ('Practice Reminders', 'Nudge to keep your daily streak', true),
          ('Lesson Reminders', 'Incoming session schedules', true),
          ('Assignment Deadlines', null, true),
          ('Attendance Alerts', 'Daily check-in reminders', false),
          ('Class Reminders', 'Upcoming session notifications', true),
        ],
      ),
      (
        'Attendance',
        <(String, String?, bool)>[
          ('Class Attendance', 'Daily attendance confirmations', true),
          ('Leave Approvals', 'Leave request status updates', true),
          ('Attendance Warnings', null, true),
        ],
      ),
      (
        'Teacher',
        <(String, String?, bool)>[
          ('Teacher Messages', 'Direct feedback and reviews', true),
          ('Assignment Reviews', 'Grading and evaluation updates', true),
          ('Class Schedule Changes', null, true),
        ],
      ),
      (
        'Academy',
        <(String, String?, bool)>[
          ('Workshop Alerts', null, true),
          ('Academy News', null, false),
          ('Event Updates', null, true),
        ],
      ),
      (
        'Membership',
        <(String, String?, bool)>[
          ('Renewal Reminders', 'Before your plan expires', true),
          ('Membership Updates', 'Plan changes and upgrades', true),
        ],
      ),
      ('Payments', <(String, String?, bool)>[('Fee Reminders', null, true)]),
    ],
  );
}

/// Figma `Settings / Privacy` (`12527:74175`).
class PrivacySettings extends StatelessWidget {
  const PrivacySettings({super.key});

  @override
  Widget build(BuildContext context) => const _TogglePage(
    title: 'Privacy',
    groups: <(String, List<(String, String?, bool)>)>[
      (
        'Profile Visibility',
        <(String, String?, bool)>[
          ('Profile Visibility', 'Members Only', true),
          ('Show Achievements', 'Display badges publicly', false),
          ('Activity Status', 'Show when you are online', false),
        ],
      ),
      (
        'Data & Analytics',
        <(String, String?, bool)>[
          ('Analytics Consent', 'Help improve the app', false),
          ('Marketing Communications', 'Receive promotional content', false),
        ],
      ),
    ],
    footer: 'Legal: Privacy Policy and Manage Consent are in Settings › About.',
  );
}

/// Figma `Settings / Accessibility` (`12527:74345`).
class AccessibilitySettings extends StatelessWidget {
  const AccessibilitySettings({super.key});

  @override
  Widget build(BuildContext context) => const _TogglePage(
    title: 'Accessibility',
    groups: <(String, List<(String, String?, bool)>)>[
      (
        'Display',
        <(String, String?, bool)>[
          ('High Contrast Mode', 'Increase visual contrast', false),
          ('Reduce Motion', 'Minimize animations', false),
        ],
      ),
      (
        'Interaction',
        <(String, String?, bool)>[
          ('Screen Reader Optimization', 'Enhanced VoiceOver support', false),
          ('Larger Touch Targets', 'Increase tap area for controls', false),
        ],
      ),
    ],
    footer: "Text Size follows your phone's font size. This app follows WCAG 2.1 AA standards.",
  );
}

/// Figma `Settings / Storage Management` (`12527:74643`) with `Dialog —
/// Clear Cache` (`12527:76295`).
class StorageManagement extends StatelessWidget {
  const StorageManagement({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Storage',
    children: <Widget>[
      const BpTitledCard(
        title: 'Storage Usage',
        children: <Widget>[
          Text('2.8 GB of 5 GB used'),
          LinearProgressIndicator(
            value: 0.56,
            color: Bp.maroon,
            backgroundColor: Bp.sand,
          ),
        ],
      ),
      const BpTitledCard(
        title: 'Storage Breakdown',
        children: <Widget>[
          BpKeyValue('Downloaded Lessons', '1.2 GB'),
          BpKeyValue('Practice Recordings', '0.8 GB'),
          BpKeyValue('Cached Data', '0.5 GB'),
          BpKeyValue('Documents', '0.3 GB'),
        ],
      ),
      const BpSectionTitle('Manage Storage'),
      BpMenuItem(
        icon: LucideIcons.brushCleaning,
        label: 'Clear Cache',
        description: 'Free up 0.5 GB',
        onTap: () async {
          final bool ok = await showBpDialog(
            context,
            icon: LucideIcons.brushCleaning,
            title: 'Clear Cache?',
            message: 'This will free up 0.5 GB of storage. Your downloaded lessons and recordings will not be affected.',
            confirm: 'Clear Cache',
          );
          if (ok && context.mounted) _toast(context, 'Cache cleared.');
        },
      ),
      BpMenuItem(
        icon: LucideIcons.download,
        label: 'Manage Downloads',
        onTap: () => openModule(context, BpModule.downloads),
      ),
      const _LocalToggle(
        label: 'Auto-delete Old Recordings',
        description: 'Remove recordings older than 30 days',
      ),
    ],
  );
}

class _LocalToggle extends StatefulWidget {
  const _LocalToggle({required this.label, this.description});

  final String label;
  final String? description;

  @override
  State<_LocalToggle> createState() => _LocalToggleState();
}

class _LocalToggleState extends State<_LocalToggle> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => BpCard(
    child: BpToggleRow(
      label: widget.label,
      description: widget.description,
      value: _on,
      onChanged: (bool v) => setState(() => _on = v),
    ),
  );
}

/// Figma `Settings / About Saamaveda` (`12527:74817`).
class AboutSaamaveda extends StatelessWidget {
  const AboutSaamaveda({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'About',
    children: <Widget>[
      Column(
        children: <Widget>[
          Image.asset('assets/brand/saamaveda_logo.png', height: 52),
          const SizedBox(height: 12),
          Text('SaMaVeDa Music Academy', style: Bp.serif(22)),
          Text('Version 1.0.0', style: Bp.sans(12, color: Bp.muted)),
        ],
      ),
      _group('Information', <Widget>[
        BpMenuItem(
          icon: LucideIcons.scrollText,
          label: 'Release Notes',
          onTap: () => _toast(context, 'Release notes are not published yet.'),
        ),
        BpMenuItem(
          icon: LucideIcons.fileText,
          label: 'Terms & Conditions',
          onTap: () => bpOpen(context, const PrivacyTermsScreen()),
        ),
        BpMenuItem(
          icon: LucideIcons.shield,
          label: 'Privacy Policy',
          onTap: () => bpOpen(context, const PrivacyTermsScreen()),
        ),
        BpMenuItem(
          icon: LucideIcons.code,
          label: 'Open Source Licenses',
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'SaMaVeDa Music Academy',
          ),
        ),
      ]),
      _group('Connect', <Widget>[
        BpMenuItem(
          icon: LucideIcons.headset,
          label: 'Contact Academy',
          onTap: () => openModule(context, BpModule.support),
        ),
        BpMenuItem(
          icon: LucideIcons.star,
          label: 'Rate SaMaVeDa Music Academy',
          onTap: () => openModule(context, BpModule.rateApp),
        ),
      ]),
      Text(
        'Made with devotion for Carnatic heritage',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
    ],
  );
}

// ─────────────────────────── Devices & Security ───────────────────────────

/// Figma `Settings / Connected Devices` (`12527:74987`) with `Dialog —
/// Remove Device`, `Dialog — Sign Out All` and `Sign Out All Success`.
class ConnectedDevices extends StatefulWidget {
  const ConnectedDevices({super.key});

  @override
  State<ConnectedDevices> createState() => _ConnectedDevicesState();
}

class _ConnectedDevicesState extends State<ConnectedDevices> {
  final List<(String, String)> _others = <(String, String)>[
    ('iPad Air', 'Last active 3 days ago'),
    ('Chrome on MacBook', 'Last active 1 week ago'),
  ];

  @override
  Widget build(BuildContext context) {
    if (!StudentScope.of(context).data.synthetic) {
      return const BpPage(
        title: 'Devices',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.smartphone,
            title: 'Device management not available',
            message:
                'Managing signed-in devices is not available in the app yet.',
          ),
        ],
      );
    }
    return BpPage(
      title: 'Devices',
      children: <Widget>[
        const BpSectionTitle('Current Device'),
        BpMenuItem(
          icon: LucideIcons.smartphone,
          label: 'iPhone 15',
          description: 'Gachibowli, Hyderabad • Active now • This device',
          onTap: () => bpOpen(context, const SessionDetail()),
        ),
        const BpSectionTitle('Other Devices'),
        for (final (String n, String m) in _others)
          BpMenuItem(
            icon: LucideIcons.monitor,
            label: n,
            description: m,
            onTap: () => showDeviceActions(
              context,
              n,
              onRemoved: () =>
                  setState(() => _others.removeWhere((e) => e.$1 == n)),
            ),
          ),
        BpButton(
          'Sign Out All Other Devices',
          outlined: true,
          color: Bp.danger,
          onPressed: () => signOutAll(context),
        ),
      ],
    );
  }
}

Future<void> signOutAll(BuildContext context) async {
  final bool ok = await showBpDialog(
    context,
    icon: LucideIcons.logOut,
    danger: true,
    title: 'Sign Out All Devices?',
    message: 'All other devices will be signed out immediately. You will only remain signed in on this device (iPhone 15).',
    confirm: 'Sign Out All',
  );
  if (!ok || !context.mounted) return;
  await bpAct(
    context,
    action: 'Signing out other devices',
    simulate: () => bpOpen(
      context,
      BpPage(
        title: 'Active Sessions',
        children: <Widget>[
          Builder(
            builder: (BuildContext c) => BpResultView(
              success: true,
              title: 'All Other Devices Signed Out',
              message: 'You have been signed out from all other devices. Only your current session on iPhone 15 remains active.',
              details: const <(String, String)>[
                ('Current Session', 'iPhone 15 • Active now'),
              ],
              primary: 'Back to Security',
              onPrimary: () => Navigator.of(c).maybePop(),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Figma `Security / Sheet — Device Actions` (`12538:76844`) leading to
/// `Session Detail`, `Rename Device`, `Dialog — Remove Device` →
/// `Device Removed`.
Future<void> showDeviceActions(
  BuildContext context,
  String device, {
  VoidCallback? onRemoved,
}) => showBpSheet<void>(
  context,
  title: device,
  children: (BuildContext s) => <Widget>[
    Text(
      'Last active 3 days ago — Jubilee Hills, Hyderabad',
      style: Bp.sans(12, color: Bp.muted),
    ),
    const SizedBox(height: 12),
    for (final (IconData i, String l, bool d)
        in const <(IconData, String, bool)>[
          (LucideIcons.info, 'View Session Details', false),
          (LucideIcons.pencil, 'Rename Device', false),
          (LucideIcons.shieldCheck, 'Mark as Trusted', false),
          (LucideIcons.logOut, 'Sign Out Device', true),
          (LucideIcons.trash2, 'Remove Device', true),
        ])
      BpSheetAction(
        icon: i,
        label: l,
        danger: d,
        onTap: () async {
          Navigator.pop(s);
          switch (l) {
            case 'View Session Details':
              bpOpen(context, const SessionDetail());
            case 'Rename Device':
              bpOpen(context, RenameDevice(current: device));
            case 'Remove Device':
              final bool ok = await showBpDialog(
                context,
                icon: LucideIcons.trash2,
                danger: true,
                title: 'Remove Device?',
                message:
                    '$device will be signed out and removed from your trusted devices. You will need to sign in again on that device.',
                confirm: 'Remove Device',
              );
              if (ok && context.mounted) {
                await bpAct(
                  context,
                  action: 'Removing a device',
                  simulate: () {
                    onRemoved?.call();
                    bpOpen(context, DeviceRemoved(device: device));
                  },
                );
              }
            default:
              await bpAct(
                context,
                action: l,
                simulate: () =>
                    _toast(context, 'Preview: $l — nothing changed.'),
              );
          }
        },
      ),
  ],
);

/// Figma `Security / Device Removed` (`12538:78233`).
class DeviceRemoved extends StatelessWidget {
  const DeviceRemoved({super.key, required this.device});

  final String device;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Devices',
    children: <Widget>[
      BpResultView(
        success: true,
        title: 'Device Removed',
        message:
            '$device has been removed from your trusted devices and signed out.',
        details: const <(String, String)>[
          ('iPhone 15', 'Active now'),
          ('Chrome on MacBook', 'Last active 1 week ago'),
        ],
        detailsTitle: 'Trusted Devices',
        primary: 'Done',
        onPrimary: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

/// Figma `Security / Rename Device` (`12538:77608`).
class RenameDevice extends StatefulWidget {
  const RenameDevice({super.key, required this.current});

  final String current;

  @override
  State<RenameDevice> createState() => _RenameDeviceState();
}

class _RenameDeviceState extends State<RenameDevice> {
  late final TextEditingController _c = TextEditingController(
    text: widget.current,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Rename Device',
    children: <Widget>[
      BpKeyValue('Current Device Name', widget.current, size: 14),
      BpTextField(
        label: 'Device Name',
        controller: _c,
        helper:
            'Choose a name that helps you identify this device easily. ${_c.text.length}/30',
        onChanged: (_) => setState(() {}),
      ),
      BpButton(
        'Save Name',
        onPressed: _c.text.trim().isEmpty || _c.text.length > 30
            ? null
            : () => bpAct(
                context,
                action: 'Renaming a device',
                simulate: () {
                  Navigator.of(context).maybePop();
                  _toast(context, 'Preview: renamed to ${_c.text.trim()}.');
                },
              ),
      ),
      BpButton(
        'Cancel',
        outlined: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

/// Figma `Security / Session Detail` (`12538:75392`).
class SessionDetail extends StatelessWidget {
  const SessionDetail({super.key});

  @override
  Widget build(BuildContext context) => const BpPage(
    title: 'Session Details',
    children: <Widget>[
      BpTitledCard(
        title: 'iPhone 15',
        children: <Widget>[
          BpKeyValue('Status', 'Active now', valueColor: Bp.success),
          BpKeyValue('Operating System', 'iOS 17.5'),
          BpKeyValue('Browser', 'Safari'),
          BpKeyValue('IP Address', '192.168.1.***'),
          BpKeyValue('Location', 'Gachibowli, Hyderabad'),
          BpKeyValue('First Login', 'Jul 10, 2024'),
          BpKeyValue('Last Active', 'Just now'),
        ],
      ),
      Text('This is your current device', textAlign: TextAlign.center),
    ],
  );
}

/// Figma `Security / Overview` (`12475:16456`) and `Dashboard Complete`
/// (`12538:77748`), with `Sheet — Security Actions` (`12538:76999`).
class SecurityOverview extends StatefulWidget {
  const SecurityOverview({super.key});

  @override
  State<SecurityOverview> createState() => _SecurityOverviewState();
}

class _SecurityOverviewState extends State<SecurityOverview> {
  bool _complete = false;

  @override
  Widget build(BuildContext context) {
    if (!StudentScope.of(context).data.synthetic) {
      return BpPage(
        title: 'Security',
        children: <Widget>[
          const BpEmpty(
            icon: LucideIcons.shieldCheck,
            title: 'Security settings not available yet',
            message: 'Student sign-in is set up by the academy. Password, two-factor and device settings will appear here when student accounts open.',
          ),
          BpButton(
            'Log Out',
            outlined: true,
            onPressed: () => bpSignOut(context),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Security',
      trailing: IconButton(
        tooltip: 'Security actions',
        onPressed: () => _actions(context),
        icon: const Icon(LucideIcons.ellipsisVertical, color: Bp.maroon),
      ),
      children: <Widget>[
        BpChips(
          labels: const <String>['Overview', 'Dashboard (2FA on)'],
          selected: _complete ? 1 : 0,
          onSelected: (int i) => setState(() => _complete = i == 1),
        ),
        if (_complete)
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('75', style: Bp.serif(36)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Good • Protected',
                            style: Bp.sans(
                              14,
                              weight: Bp.bold,
                              color: Bp.success,
                            ),
                          ),
                          Text(
                            'Account Status: Good • Last check: 2 days ago',
                            style: Bp.sans(12, color: Bp.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () =>
                      bpOpen(context, const SecurityRecommendations()),
                  child: const Text('View Recommendations'),
                ),
              ],
            ),
          ),
        _group('Credentials', <Widget>[
          BpMenuItem(
            icon: LucideIcons.key,
            label: 'Change Password',
            description: 'Changed 30d ago',
            onTap: () => bpOpen(context, const ChangePassword()),
          ),
          BpMenuItem(
            icon: LucideIcons.shieldCheck,
            label: 'Two-Factor Authentication',
            description: _complete
                ? 'Email verification • Enabled'
                : 'Secure log-in verification',
            onTap: _complete
                ? () => _disable2fa(context)
                : () => bpOpen(context, const TwoFactorSetup()),
          ),
        ]),
        _group('Active Devices', <Widget>[
          BpMenuItem(
            icon: LucideIcons.smartphone,
            label: 'iPhone 15',
            description: 'Gachibowli, Hyderabad • Active',
            onTap: () => bpOpen(context, const SessionDetail()),
          ),
          BpMenuItem(
            icon: LucideIcons.tablet,
            label: 'iPad Air',
            description: 'Last active 3 days ago',
            onTap: () => showDeviceActions(context, 'iPad Air'),
          ),
          if (_complete)
            BpButton(
              'Manage All Devices',
              outlined: true,
              onPressed: () => bpOpen(context, const ConnectedDevices()),
            ),
        ]),
        if (_complete)
          _group('Recent Activity', <Widget>[
            const BpCard(
              child: BpKeyValue('Password Changed', 'Jul 15, 2:00 PM'),
            ),
            const BpCard(child: BpKeyValue('New login from Mumbai', 'Jul 18')),
            BpButton(
              'View All Activity',
              outlined: true,
              onPressed: () => bpOpen(context, const LoginActivity()),
            ),
          ]),
        _group(_complete ? 'Account Protection' : 'Privacy', <Widget>[
          if (_complete) ...<Widget>[
            BpMenuItem(
              icon: LucideIcons.fingerprint,
              label: 'Biometric Login',
              description: 'Face ID enabled',
              onTap: () => bpOpen(context, const BiometricSetup()),
            ),
            BpMenuItem(
              icon: LucideIcons.lifeBuoy,
              label: 'Recovery Options',
              description: 'Email verified',
              onTap: () => bpOpen(context, const AccountRecovery()),
            ),
            BpMenuItem(
              icon: LucideIcons.bellRing,
              label: 'Security Alerts',
              description: '1 new alert',
              onTap: () => bpOpen(context, const SecurityAlerts()),
            ),
          ] else ...<Widget>[
            BpMenuItem(
              icon: LucideIcons.eye,
              label: 'Profile Visibility',
              description: 'Members Only',
              onTap: () => bpOpen(context, const PrivacySettings()),
            ),
            BpMenuItem(
              icon: LucideIcons.trophy,
              label: 'Show Achievements',
              description: 'Public trophies display',
              onTap: () => bpOpen(context, const PrivacySettings()),
            ),
            BpMenuItem(
              icon: LucideIcons.activity,
              label: 'Activity Status',
              description: 'Show when you are online',
              onTap: () => bpOpen(context, const PrivacySettings()),
            ),
            BpMenuItem(
              icon: LucideIcons.fingerprint,
              label: 'Biometric Login',
              description: 'Face ID / Fingerprint coming soon',
              onTap: () => bpOpen(context, const BiometricSetup()),
            ),
          ],
        ]),
        BpButton(
          'Sign out all other devices',
          outlined: true,
          color: Bp.danger,
          onPressed: () => signOutAll(context),
        ),
      ],
    );
  }

  Future<void> _disable2fa(BuildContext context) async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.shieldOff,
      danger: true,
      title: 'Disable Two-Factor Authentication?',
      message: 'This will make your account less secure. You will no longer need a verification code to sign in.',
      confirm: 'Disable',
      cancel: 'Keep Enabled',
    );
    if (ok && context.mounted) {
      setState(() => _complete = false);
      bpOpen(context, const TwoFactorDisabled());
    }
  }

  Future<void> _actions(BuildContext context) => showBpSheet<void>(
    context,
    title: 'Security Actions',
    children: (BuildContext s) => <Widget>[
      for (final (IconData i, String l, Widget p)
          in <(IconData, String, Widget)>[
            (LucideIcons.key, 'Change Password', const ChangePassword()),
            (
              LucideIcons.shieldCheck,
              'Manage Two-Factor Auth',
              const TwoFactorSetup(),
            ),
            (LucideIcons.history, 'View Login Activity', const LoginActivity()),
            (
              LucideIcons.smartphone,
              'Manage Trusted Devices',
              const ConnectedDevices(),
            ),
            (LucideIcons.lifeBuoy, 'Account Recovery', const AccountRecovery()),
            (
              LucideIcons.listChecks,
              'Security Recommendations',
              const SecurityRecommendations(),
            ),
            (LucideIcons.bellRing, 'Security Alerts', const SecurityAlerts()),
            (LucideIcons.keyRound, 'Forgot Password', const ForgotPassword()),
          ])
        BpSheetAction(
          icon: i,
          label: l,
          onTap: () {
            Navigator.pop(s);
            bpOpen(context, p);
          },
        ),
      const SizedBox(height: 8),
      Text(
        'Last security check: 2 days ago',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
    ],
  );
}

/// Figma `Security / Change Password` (`12527:74500`), `Password Strength`
/// (`12532:75076`), `Password Error` (`12532:74919`), `Dialog — Password
/// Confirm` (`12538:76514`) → `Password Success` (`12532:74803`).
class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final TextEditingController _cur = TextEditingController();
  final TextEditingController _new = TextEditingController();
  final TextEditingController _conf = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _cur.dispose();
    _new.dispose();
    _conf.dispose();
    super.dispose();
  }

  List<(String, bool)> get _rules {
    final String p = _new.text;
    return <(String, bool)>[
      ('At least 8 characters', p.length >= 8),
      ('One uppercase letter', p.contains(RegExp('[A-Z]'))),
      ('One number', p.contains(RegExp(r'\d'))),
      ('One special character', p.contains(RegExp(r'[^A-Za-z0-9]'))),
    ];
  }

  bool get _strong => _rules.every((r) => r.$2);
  bool get _match => _new.text == _conf.text;

  Future<void> _update() async {
    setState(() => _tried = true);
    if (_cur.text.isEmpty || !_strong || !_match) return;
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.key,
      title: 'Update Password?',
      message: 'Your current password will be replaced. You will be signed out from all other devices as a security measure.',
      confirm: 'Update Password',
    );
    if (!ok || !mounted) return;
    await bpAct(
      context,
      action: 'Changing your password',
      simulate: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BpPage(
            title: 'Change Password',
            children: <Widget>[
              Builder(
                builder: (BuildContext c) => BpResultView(
                  success: true,
                  title: 'Password Updated',
                  message: 'Your password has been changed successfully. All other sessions have been signed out.',
                  primary: 'Back to Security',
                  onPrimary: () => Navigator.of(c).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Change Password',
    children: <Widget>[
      BpTextField(
        label: 'Current Password',
        controller: _cur,
        obscure: true,
        errorText: _tried && _cur.text.isEmpty
            ? 'Enter your current password'
            : null,
      ),
      BpTextField(
        label: 'New Password',
        controller: _new,
        obscure: true,
        hint: 'Enter new password',
        onChanged: (_) => setState(() {}),
        suffix: _new.text.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    _strong ? 'Strong' : 'Weak',
                    style: Bp.sans(
                      12,
                      weight: Bp.bold,
                      color: _strong ? Bp.success : Bp.late,
                    ),
                  ),
                ),
              ),
      ),
      BpTextField(
        label: 'Confirm New Password',
        controller: _conf,
        obscure: true,
        hint: 'Re-enter new password',
        onChanged: (_) => setState(() {}),
        errorText: _conf.text.isNotEmpty && !_match
            ? 'Passwords do not match'
            : null,
      ),
      BpTitledCard(
        title: 'Password Requirements',
        titleSize: 16,
        gap: 8,
        children: <Widget>[
          for (final (String r, bool ok) in _rules)
            Row(
              children: <Widget>[
                Icon(
                  ok ? LucideIcons.circleCheck : LucideIcons.circle,
                  size: 14,
                  color: ok ? Bp.success : Bp.chevron,
                ),
                const SizedBox(width: 8),
                Text(r, style: Bp.sans(12)),
              ],
            ),
        ],
      ),
      BpButton('Update Password', onPressed: _update),
      TextButton(
        onPressed: () => bpOpen(context, const ForgotPassword()),
        child: Text(
          'Forgot Password?',
          style: Bp.sans(14, weight: Bp.semi, color: Bp.goldInk),
        ),
      ),
    ],
  );
}

/// Figma `Security / Forgot Password` (`12538:77250`) → `Reset Link Sent`
/// (`12538:77370`).
class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Forgot Password',
    children: <Widget>[
      Text('Reset Your Password', style: Bp.serif(24)),
      Text(
        "Enter your registered email address and we'll send you a link to reset your password.",
        style: Bp.sans(14, color: Bp.muted),
      ),
      const BpField(
        label: 'Email Address',
        value: 'a***@gmail.com',
        icon: LucideIcons.mail,
      ),
      BpButton(
        'Send Reset Link',
        onPressed: () => bpAct(
          context,
          action: 'Resetting a password',
          simulate: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => BpPage(
                title: 'Forgot Password',
                children: <Widget>[
                  Builder(
                    builder: (BuildContext c) => BpResultView(
                      success: true,
                      icon: LucideIcons.mailCheck,
                      title: 'Check Your Email',
                      message: 'Preview: no email was sent. We sent a password reset link to a***@gmail.com. The link will expire in 30 minutes.',
                      primary: 'Open Email App',
                      onPrimary: () =>
                          _toast(c, 'Preview: no email app is opened.'),
                      secondary: "Didn't receive the email? Resend Link",
                      onSecondary: () => _toast(
                        c,
                        'Preview: check your spam folder if you do not see the email.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).maybePop(),
        child: Text(
          'Back to Sign In',
          style: Bp.sans(14, weight: Bp.semi, color: Bp.goldInk),
        ),
      ),
    ],
  );
}

/// Figma `Security / 2FA Setup` (`12536:74918`) with `Sheet — Verification
/// Method` (`12538:76689`).
class TwoFactorSetup extends StatefulWidget {
  const TwoFactorSetup({super.key});

  @override
  State<TwoFactorSetup> createState() => _TwoFactorSetupState();
}

class _TwoFactorSetupState extends State<TwoFactorSetup> {
  String _m = 'Email Verification';

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Two-Factor Authentication',
    titleSize: 24,
    children: <Widget>[
      Text('Secure Your Account', style: Bp.serif(22)),
      Text(
        "Add an extra layer of security to your account. When enabled, you'll need a verification code in addition to your password.",
        style: Bp.sans(14, color: Bp.muted),
      ),
      const BpSectionTitle('Choose Method'),
      for (final (String m, String d) in const <(String, String)>[
        ('Authenticator App', 'Use Google Authenticator or similar app'),
        ('SMS Verification', 'Receive codes via text message'),
        ('Email Verification', 'Receive codes via email'),
      ])
        BpOptionCard(
          title: m,
          subtitle: d,
          selected: _m == m,
          onTap: () => setState(() => _m = m),
        ),
      Text(
        'You can change your verification method at any time.',
        style: Bp.sans(12, color: Bp.muted),
      ),
      BpButton(
        'Continue',
        onPressed: () => bpAct(
          context,
          action: 'Two-factor authentication',
          simulate: () => bpOpen(context, const TwoFactorVerify()),
        ),
      ),
      TextButton(
        onPressed: () => showBpSheet<void>(
          context,
          title: 'Choose Verification Method',
          children: (BuildContext s) => <Widget>[
            Text(
              'Select how you want to receive your verification code',
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: 12),
            for (final (String m, String d) in const <(String, String)>[
              ('Authenticator App', 'Google Authenticator or similar'),
              ('SMS Verification', 'Code sent to +91 ****1234'),
              ('Email Verification', 'Code sent to a***@gmail.com'),
            ]) ...<Widget>[
              BpOptionCard(
                title: m,
                subtitle: d,
                selected: _m == m,
                onTap: () {
                  setState(() => _m = m);
                  Navigator.pop(s);
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
        child: Text(
          'Use a different method',
          style: Bp.sans(14, weight: Bp.semi, color: Bp.goldInk),
        ),
      ),
    ],
  );
}

/// Figma `Security / 2FA Verify` (`12536:75064`) and `2FA Verify Failed`
/// (`12538:77972`). Preview rule: 528194 is accepted, anything else fails.
class TwoFactorVerify extends StatefulWidget {
  const TwoFactorVerify({super.key});

  @override
  State<TwoFactorVerify> createState() => _TwoFactorVerifyState();
}

class _TwoFactorVerifyState extends State<TwoFactorVerify> {
  final TextEditingController _c = TextEditingController();
  int _attempts = 3;
  bool _failed = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _verify() {
    if (_c.text == '528194') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const BackupCodes()),
      );
    } else {
      setState(() {
        _failed = true;
        _attempts = (_attempts - 1).clamp(0, 3);
      });
    }
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Verification',
    children: <Widget>[
      Text('Enter Verification Code', style: Bp.serif(24)),
      Text(
        'We sent a 6-digit code to your email a***@gmail.com',
        style: Bp.sans(14, color: Bp.muted),
      ),
      TextField(
        controller: _c,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: Bp.sans(24, weight: Bp.bold, spacing: 12),
        decoration: InputDecoration(
          counterText: '',
          hintText: '••••••',
          filled: true,
          fillColor: Bp.white,
          errorText: _failed
              ? 'Invalid verification code. Please try again.'
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      if (_failed)
        Text(
          'Attempts remaining: $_attempts',
          style: Bp.sans(12, color: Bp.danger),
        ),
      Text('Preview code: 528194', style: Bp.sans(12, color: Bp.goldInk)),
      TextButton(
        onPressed: () => _toast(context, 'Preview: no code is sent.'),
        child: const Text('Resend Code (0:45)'),
      ),
      BpButton(
        _failed ? 'Try Again' : 'Verify Code',
        onPressed: _attempts == 0 ? null : _verify,
      ),
      TextButton(
        onPressed: () => Navigator.of(context).maybePop(),
        child: const Text('Use a different method'),
      ),
    ],
  );
}

/// Figma `Security / 2FA Backup Codes` (`12536:75191`) → `2FA Success`
/// (`12536:75322`).
class BackupCodes extends StatelessWidget {
  const BackupCodes({super.key});

  static const List<String> codes = <String>[
    'A8F2-K9L3',
    'M4N7-P2Q5',
    'R6S1-T8U4',
    'V3W9-X5Y7',
    'B1C6-D4E8',
    'F7G2-H9J3',
    'K5L1-M8N6',
    'P4Q9-R2S7',
  ];

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Backup Codes',
    children: <Widget>[
      Text(
        'Save these codes in a safe place. Each code can only be used once to sign in if you lose access to your verification method.',
        style: Bp.sans(14, color: Bp.muted),
      ),
      BpCard(
        sand: true,
        child: Wrap(
          spacing: 16,
          runSpacing: 12,
          children: <Widget>[
            for (final String c in codes)
              SizedBox(
                width: 130,
                child: Text(
                  c,
                  style: Bp.sans(16, weight: Bp.bold, color: Bp.maroon),
                ),
              ),
          ],
        ),
      ),
      Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              'Copy Codes',
              outlined: true,
              onPressed: () => _toast(context, 'Preview: sample codes copied.'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: BpButton(
              'Download',
              outlined: true,
              onPressed: () => _toast(context, 'Preview: nothing was saved.'),
            ),
          ),
        ],
      ),
      BpButton(
        "I've Saved My Codes",
        onPressed: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => BpPage(
              title: 'Two-Factor Authentication',
              titleSize: 24,
              children: <Widget>[
                Builder(
                  builder: (BuildContext c) => BpResultView(
                    success: true,
                    title: 'Two-Factor Authentication Enabled',
                    message: 'Your account is now more secure. You will be asked for a verification code when signing in from a new device.',
                    details: const <(String, String)>[
                      ('Method:', 'Email Verification'),
                      ('Backup Codes:', '8 remaining'),
                    ],
                    primary: 'Done',
                    onPrimary: () => Navigator.of(c).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Figma `Security / 2FA Disabled` (`12538:77490`).
class TwoFactorDisabled extends StatelessWidget {
  const TwoFactorDisabled({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Two-Factor Authentication',
    titleSize: 24,
    children: <Widget>[
      BpResultView(
        success: false,
        icon: LucideIcons.shieldOff,
        title: 'Two-Factor Authentication Disabled',
        message: 'Your account is no longer protected with two-factor authentication. We recommend re-enabling it for better security.',
        primary: 'Re-enable 2FA',
        onPrimary: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const TwoFactorSetup()),
        ),
        secondary: 'Back to Security',
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Bp.lateFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Your account security has been reduced. Enable 2FA again to protect your account from unauthorized access.',
          style: Bp.sans(12),
        ),
      ),
    ],
  );
}

/// Figma `Security / Login Activity` (`12538:75068`).
class LoginActivity extends StatelessWidget {
  const LoginActivity({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Login Activity',
    gap: 12,
    children: <Widget>[
      for (final (String? h, String d, String l, String t, String s)
          in const <(String?, String, String, String, String)>[
            (
              'Today',
              'iPhone 15',
              'Gachibowli, Hyderabad',
              '2:35 PM',
              'Current session',
            ),
            (
              null,
              'Chrome on MacBook',
              'Gachibowli, Hyderabad',
              '9:12 AM',
              'Signed out',
            ),
            (
              'Yesterday',
              'iPad Air',
              'Jubilee Hills, Hyderabad',
              '6:45 PM',
              'Signed out',
            ),
            (
              'Last 7 Days',
              'Safari on iPhone',
              'Mumbai, Maharashtra',
              'Jul 18, 11:20 AM',
              'New location',
            ),
            (
              null,
              'Firefox on Windows',
              'Unknown Location',
              'Jul 17, 3:08 AM',
              'Blocked',
            ),
          ]) ...<Widget>[
        if (h != null) BpSectionTitle(h),
        BpCard(
          radius: 12,
          onTap: () => bpOpen(context, const SessionDetail()),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(d, style: Bp.sans(14, weight: Bp.semi)),
                    Text('$l • $t', style: Bp.sans(12, color: Bp.muted)),
                  ],
                ),
              ),
              BpBadge(
                s,
                fill: s == 'Blocked'
                    ? Bp.dangerFill
                    : s == 'New location'
                    ? Bp.lateFill
                    : Bp.sand,
                color: s == 'Blocked'
                    ? Bp.danger
                    : s == 'New location'
                    ? Bp.late
                    : Bp.goldInk,
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// Figma `Security / Alerts` (`12538:75237`).
class SecurityAlerts extends StatefulWidget {
  const SecurityAlerts({super.key});

  @override
  State<SecurityAlerts> createState() => _SecurityAlertsState();
}

class _SecurityAlertsState extends State<SecurityAlerts> {
  static const List<String> _f = <String>[
    'All',
    'Critical',
    'Warnings',
    'Info',
  ];
  int _sel = 0;
  final Set<String> _dismissed = <String>{};

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Security Alerts',
    gap: 12,
    children: <Widget>[
      BpChips(
        labels: _f,
        selected: _sel,
        onSelected: (int i) => setState(() => _sel = i),
      ),
      for (final (String lvl, String t, String w, String d, String? a)
          in const <(String, String, String, String, String?)>[
            (
              'Critical',
              'Blocked Login Attempt',
              'Jul 17, 3:08 AM',
              'Someone tried to sign in from an unknown device in Unknown location.',
              'Review',
            ),
            (
              'Warnings',
              'New Location Detected',
              'Jul 18, 11:20 AM',
              'Sign-in from Mumbai, a location not used before.',
              'Dismiss',
            ),
            (
              'Info',
              'Password Changed',
              'Jul 15, 2:00 PM',
              'Your password was successfully updated.',
              null,
            ),
            (
              'Info',
              'Two-Factor Enabled',
              'Jul 14, 10:30 AM',
              '2FA was enabled via email verification.',
              null,
            ),
          ])
        if ((_sel == 0 || _f[_sel] == lvl) && !_dismissed.contains(t))
          BpCard(
            borderColor: lvl == 'Critical' ? Bp.danger : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(t, style: Bp.sans(14, weight: Bp.bold)),
                    ),
                    Text(w, style: Bp.sans(10, color: Bp.muted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(d, style: Bp.sans(12, color: Bp.muted)),
                if (a != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => a == 'Review'
                          ? bpOpen(context, const LoginActivity())
                          : setState(() => _dismissed.add(t)),
                      child: Text(
                        a,
                        style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                      ),
                    ),
                  ),
              ],
            ),
          ),
    ],
  );
}

/// Figma `Security / Account Recovery` (`12538:75573`).
class AccountRecovery extends StatelessWidget {
  const AccountRecovery({super.key});

  @override
  Widget build(BuildContext context) {
    void act(String a) => bpAct(
      context,
      action: a,
      simulate: () => _toast(context, 'Preview: $a — nothing changed.'),
    );
    return BpPage(
      title: 'Account Recovery',
      children: <Widget>[
        Text(
          'Recovery options help you regain access to your account if you forget your password or lose your device.',
          style: Bp.sans(14, color: Bp.muted),
        ),
        BpMenuItem(
          icon: LucideIcons.mail,
          label: 'Recovery Email',
          description: 'a***@gmail.com • Verified',
          trailing: TextButton(
            onPressed: () => act('Changing recovery email'),
            child: const Text('Change'),
          ),
        ),
        BpMenuItem(
          icon: LucideIcons.phone,
          label: 'Recovery Phone',
          description: 'Not set',
          trailing: TextButton(
            onPressed: () => act('Adding a phone number'),
            child: const Text('Add Phone Number'),
          ),
        ),
        BpMenuItem(
          icon: LucideIcons.circleHelp,
          label: 'Security Questions',
          description: '2 of 3 set',
          trailing: TextButton(
            onPressed: () => act('Editing questions'),
            child: const Text('Edit Questions'),
          ),
        ),
        BpButton(
          'Verify Recovery Settings',
          onPressed: () => act('Verifying recovery settings'),
        ),
        Text(
          'Keep your recovery information up to date to avoid being locked out of your account.',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    );
  }
}

/// Figma `Security / Biometric Setup` (`12538:75715`).
class BiometricSetup extends StatelessWidget {
  const BiometricSetup({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Biometric Login',
    children: <Widget>[
      const Center(
        child: Icon(LucideIcons.fingerprint, size: 72, color: Bp.maroon),
      ),
      Text(
        'Enable Biometric Login',
        textAlign: TextAlign.center,
        style: Bp.serif(24),
      ),
      Text(
        'Use Face ID or fingerprint to sign in quickly and securely without entering your password.',
        textAlign: TextAlign.center,
        style: Bp.sans(14, color: Bp.muted),
      ),
      const BpTitledCard(
        title: 'Supported Methods',
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.scanFace, size: 18, color: Bp.maroon),
              SizedBox(width: 8),
              Text('Face ID'),
            ],
          ),
          Row(
            children: <Widget>[
              Icon(LucideIcons.fingerprint, size: 18, color: Bp.maroon),
              SizedBox(width: 8),
              Text('Fingerprint'),
            ],
          ),
        ],
      ),
      Text(
        'Biometric data is stored securely on your device and never leaves it.',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
      BpButton(
        'Enable Biometrics',
        onPressed: () => bpAct(
          context,
          action: 'Biometric login',
          simulate: () =>
              _toast(context, 'Preview: biometric login is not set up.'),
        ),
      ),
    ],
  );
}

/// Figma `Security / Recommendations` (`12538:75847`).
class SecurityRecommendations extends StatelessWidget {
  const SecurityRecommendations({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Recommendations',
    gap: 12,
    children: <Widget>[
      BpCard(
        sand: true,
        child: Row(
          children: <Widget>[
            Expanded(child: Text('Security Checklist', style: Bp.serif(18))),
            Text(
              '3 of 5 completed',
              style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
            ),
          ],
        ),
      ),
      for (final (String t, String d, String a, Widget? p)
          in <(String, String, String, Widget?)>[
            (
              'Enable Two-Factor Authentication',
              'Add an extra layer of security to your account',
              'Enable',
              const TwoFactorSetup(),
            ),
            (
              'Strong Password',
              'Your password meets all security requirements',
              'Completed',
              null,
            ),
            (
              'Add Recovery Phone',
              'Set up a recovery phone number for account access',
              'Add',
              const AccountRecovery(),
            ),
            (
              'Recovery Email Verified',
              'Your recovery email is verified and active',
              'Completed',
              null,
            ),
            (
              'Review Login Activity',
              'Check for any suspicious login attempts',
              'Review',
              const LoginActivity(),
            ),
          ])
        BpMenuItem(
          icon: p == null ? LucideIcons.circleCheck : LucideIcons.circleAlert,
          label: t,
          description: d,
          trailing: p == null
              ? const BpBadge(
                  'Completed',
                  fill: Bp.successFill,
                  color: Bp.success,
                )
              : TextButton(onPressed: () => bpOpen(context, p), child: Text(a)),
        ),
    ],
  );
}
