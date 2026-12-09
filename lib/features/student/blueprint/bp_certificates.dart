import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_payment.dart';
import 'bp_shell.dart';

/// Blueprint sections 6 (Certificates, 14 frames) and 7 (Achievements,
/// 11 frames). All names, grades and dates are synthetic sample data shown
/// only in preview builds; real builds show the empty states (D65).

/// Certificates and achievements exist only with history (D70).
bool _sample(BuildContext c) => StudentScope.of(c).data.history;

Widget _iconLabel(IconData i, String l) => Column(
  mainAxisSize: MainAxisSize.min,
  children: <Widget>[
    Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(color: Bp.sand, shape: BoxShape.circle),
      child: Icon(i, color: Bp.maroon, size: 24),
    ),
    const SizedBox(height: 6),
    Text(
      l,
      textAlign: TextAlign.center,
      style: Bp.sans(10, weight: Bp.semi),
    ),
  ],
);

/// Result page used by download/share confirmations.
class _Result extends StatelessWidget {
  const _Result({
    required this.header,
    required this.title,
    required this.message,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    this.details = const <(String, String)>[],
  });

  final String header;
  final String title;
  final String message;
  final String primary;
  final VoidCallback onPrimary;
  final String secondary;
  final List<(String, String)> details;

  @override
  Widget build(BuildContext context) => BpPage(
    title: header,
    children: <Widget>[
      BpResultView(
        success: true,
        title: title,
        message: message,
        details: details,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

// ───────────────────────────── Certificates ─────────────────────────────

/// Figma `Certificates / Overview` (`12475:15875`) or `Empty State`
/// (`12515:77735`).
class CertificatesOverview extends StatefulWidget {
  const CertificatesOverview({super.key});

  @override
  State<CertificatesOverview> createState() => _CertificatesOverviewState();
}

class _CertificatesOverviewState extends State<CertificatesOverview> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    if (!_sample(context)) {
      return BpPage(
        title: 'Certificates',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.award,
            title: 'No Certificates Yet',
            message:
                'Certificates the academy awards you will appear here. The '
                'academy has not published its certificate criteria yet.',
            primary: 'Browse Courses',
            onPrimary: () => DiscoverRoutes.courses(context),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Certificates',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Search certificates',
            onPressed: () => bpOpen(context, const CertificateSearch()),
            icon: const Icon(LucideIcons.search, color: Bp.maroon),
          ),
          IconButton(
            tooltip: 'Filter certificates',
            onPressed: () => _certificateFilters(context),
            icon: const Icon(LucideIcons.listFilter, color: Bp.maroon),
          ),
        ],
      ),
      children: <Widget>[
        BpChips(
          labels: const <String>['Course', 'Workshop', 'Achievements'],
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 0) ...<Widget>[
          Text(
            'EARNED & VERIFIED',
            style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
          ),
          BpCard(
            onTap: () => bpOpen(context, const CertificateDetail()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(LucideIcons.award, color: Bp.gold),
                    const SizedBox(width: SvSpace.s8),
                    const Spacer(),
                    Flexible(
                      flex: 4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: BpBadge(
                          'QR Verified',
                          fill: Bp.successFill,
                          color: Bp.success,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Certificate actions',
                      onPressed: () => _certificateActions(context),
                      icon: const Icon(
                        LucideIcons.ellipsisVertical,
                        size: 18,
                        color: Bp.muted,
                      ),
                    ),
                  ],
                ),
                Text('Basics of Swara — Module 1', style: Bp.serif(20)),
                Text(
                  'Awarded June 15, 2024',
                  style: Bp.sans(12, color: Bp.muted),
                ),
                const SizedBox(height: SvSpace.s12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BpButton(
                        'Download',
                        onPressed: () => _downloadSheet(context),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s12),
                    Expanded(
                      child: BpButton(
                        'Share',
                        outlined: true,
                        onPressed: () => _shareSheet(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            'IN PROGRESS',
            style: Bp.sans(10, weight: Bp.bold, color: Bp.muted),
          ),
          BpCard(
            sand: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Foundation Level Certificate', style: Bp.serif(18)),
                Text(
                  'Estimated: August 2024',
                  style: Bp.sans(12, color: Bp.muted),
                ),
                const SizedBox(height: SvSpace.s8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('Syllabus Milestone', style: Bp.sans(12)),
                    ),
                    Text(
                      '67%',
                      style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const LinearProgressIndicator(
                  value: 0.67,
                  color: Bp.gold,
                  backgroundColor: Bp.white,
                ),
              ],
            ),
          ),
        ],
        if (_tab == 1)
          BpTitledCard(
            title: 'Workshop Certifications',
            children: <Widget>[
              BpMenuItem(
                icon: LucideIcons.award,
                label: 'Raga Deepika Workshop',
                description: 'Participation Certificate • May 2024',
                onTap: () => bpOpen(context, const CertificatePreview()),
              ),
            ],
          ),
        if (_tab == 2)
          BpTitledCard(
            title: 'Special Achievements',
            children: <Widget>[
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceAround,
                children: <Widget>[
                  _iconLabel(LucideIcons.music, 'First Lesson'),
                  _iconLabel(LucideIcons.flame, '7-Day Streak'),
                  _iconLabel(LucideIcons.mic, 'Vocal Pioneer'),
                ],
              ),
            ],
          ),
        Text(
          'All certificates carry tamper-proof QR verification recognized by '
          'state-level classical associations.',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    );
  }
}

/// Figma `Certificates / Sheet — Actions` (`12515:77145`).
Future<void> _certificateActions(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Certificate Actions',
  children: (BuildContext s) => <Widget>[
    for (final (IconData i, String l, VoidCallback f)
        in <(IconData, String, VoidCallback)>[
          (
            LucideIcons.eye,
            'Preview Certificate',
            () => bpOpen(context, const CertificatePreview()),
          ),
          (
            LucideIcons.download,
            'Download Certificate',
            () => _downloadSheet(context),
          ),
          (LucideIcons.share2, 'Share Certificate', () => _shareSheet(context)),
          (
            LucideIcons.shieldCheck,
            'View Verification',
            () => bpOpen(context, const CertificateVerification()),
          ),
          (
            LucideIcons.copy,
            'Copy Credential ID',
            () =>
                showSvToast(context, 'Preview: credential ID copied (sample).'),
          ),
        ])
      BpSheetAction(
        icon: i,
        label: l,
        onTap: () {
          Navigator.pop(s);
          f();
        },
      ),
  ],
);

/// Figma `Certificates / Sheet — Filters` (`12515:77207`).
Future<void> _certificateFilters(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Filter Certificates',
  children: (BuildContext s) {
    final List<int> sel = <int>[0, 0, 0, 0];
    final List<(String, List<String>)> groups = <(String, List<String>)>[
      (
        'Certificate Type',
        <String>['All', 'Course', 'Workshop', 'Achievement'],
      ),
      ('Year', <String>['All', '2024', '2023', '2022']),
      ('Status', <String>['All', 'Earned', 'In Progress']),
      ('Sort By', <String>['Newest First', 'Oldest First', 'Name A-Z']),
    ];
    return <Widget>[
      StatefulBuilder(
        builder: (BuildContext c, StateSetter set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int g = 0; g < groups.length; g++) ...<Widget>[
              Text(
                groups[g].$1,
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
              const SizedBox(height: SvSpace.s8),
              BpChips(
                labels: groups[g].$2,
                selected: sel[g],
                onSelected: (int i) => set(() => sel[g] = i),
              ),
              const SizedBox(height: SvSpace.s16),
            ],
          ],
        ),
      ),
      Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              'Reset',
              outlined: true,
              onPressed: () => Navigator.pop(s),
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: BpButton('Apply Filters', onPressed: () => Navigator.pop(s)),
          ),
        ],
      ),
    ];
  },
);

/// Figma `Certificates / Sheet — Download` (`12515:76806`) →
/// `Download Success` (`12515:76856`).
Future<void> _downloadSheet(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Download Certificate',
  children: (BuildContext s) => <Widget>[
    for (final String l in const <String>[
      'Download as PDF',
      'Download as Image',
      'Download for Print (High-Res)',
    ])
      BpSheetAction(
        icon: LucideIcons.download,
        label: l,
        onTap: () {
          Navigator.pop(s);
          bpAct(
            context,
            action: 'Downloading a certificate',
            simulate: () => bpOpen(
              context,
              _Result(
                header: 'Downloads',
                title: 'Download Complete!',
                message:
                    'Preview: nothing was saved. In the app, your certificate '
                    'would be saved to your device.',
                primary: 'View Certificate',
                onPrimary: () => bpOpen(context, const CertificatePreview()),
                secondary: 'Back to Certificates',
              ),
            ),
          );
        },
      ),
    const SizedBox(height: SvSpace.s8),
    BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(s)),
  ],
);

/// Figma `Certificates / Sheet — Share` (`12515:76975`) → `Share Success`
/// (`12515:77026`).
Future<void> _shareSheet(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Share Certificate',
  children: (BuildContext s) => <Widget>[
    for (final (IconData i, String l) in const <(IconData, String)>[
      (LucideIcons.messageCircle, 'WhatsApp'),
      (LucideIcons.mail, 'Email'),
      (LucideIcons.briefcase, 'LinkedIn'),
      (LucideIcons.copy, 'Copy Verification Link'),
      (LucideIcons.ellipsis, 'More Options'),
    ])
      BpSheetAction(
        icon: i,
        label: l,
        onTap: () {
          Navigator.pop(s);
          bpAct(
            context,
            action: 'Sharing a certificate',
            simulate: () => bpOpen(
              context,
              _Result(
                header: 'Share Status',
                title: 'Shared Successfully!',
                message: 'Preview: nothing was sent. In the app, recipients could verify the QR code.',
                primary: 'Share Again',
                onPrimary: () => _shareSheet(context),
                secondary: 'Back to Certificate',
              ),
            ),
          );
        },
      ),
  ],
);

/// Figma `Certificates / Detail` (`12503:74825`).
class CertificateDetail extends StatelessWidget {
  const CertificateDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Certificate Detail',
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(SvSpace.s20),
        decoration: BoxDecoration(
          color: Bp.maroon,
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'SaMaVeDa Music Academy',
                    style: Bp.serif(14, color: Bp.gold),
                  ),
                ),
                const BpBadge('VERIFIED', fill: Bp.success),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            Text(
              'Basics of Swara — Module 1',
              style: Bp.serif(22, color: Bp.white),
            ),
            Text(
              'Awarded June 15, 2024 • SaMaVeDa Music Academy',
              style: Bp.sans(12, color: Bp.white),
            ),
          ],
        ),
      ),
      BpCard(
        onTap: () => bpOpen(context, const CertificateVerification()),
        child: Row(
          children: <Widget>[
            const Icon(LucideIcons.qrCode, size: 48, color: Bp.maroon),
            const SizedBox(width: SvSpace.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Credential Verification', style: Bp.serif(18)),
                  Text(
                    'Scan to verify this credential',
                    style: Bp.sans(12, color: Bp.muted),
                  ),
                  Text(
                    'ID: VER-2024-SAM-0142-M1',
                    style: Bp.sans(12, weight: Bp.semi),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const BpTitledCard(
        title: 'Credential Details',
        children: <Widget>[
          BpKeyValue('Student Name', 'Testchild Five'),
          BpKeyValue('Course', 'Carnatic Vocal'),
          BpKeyValue('Level', 'Foundation'),
          BpKeyValue('Module', 'Module 1 — Basics of Swara'),
          BpKeyValue('Instructor', 'Your Vocal teacher'),
          BpKeyValue('Branch', 'Kochi Main Branch'),
          BpKeyValue('Certificate No.', 'CERT-2024-0142'),
          BpKeyValue('Grade', 'A — Distinction'),
          BpKeyValue(
            'Skills Earned',
            'Swara Recognition, Sa-Pa Range, Basic Alankaras',
          ),
        ],
      ),
      BpButton('Download PDF', onPressed: () => _downloadSheet(context)),
      BpButton(
        'Share Certificate',
        outlined: true,
        onPressed: () => _shareSheet(context),
      ),
    ],
  );
}

/// Figma `Certificates / Preview` (`12515:76763`).
class CertificatePreview extends StatelessWidget {
  const CertificatePreview({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Certificate Preview',
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(SvSpace.s24),
        decoration: BoxDecoration(
          color: Bp.white,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: Bp.gold, width: 3),
        ),
        child: Column(
          children: <Widget>[
            Text('SaMaVeDa Music Academy', style: Bp.serif(20)),
            const SizedBox(height: SvSpace.s8),
            Text(
              'CERTIFICATE OF COMPLETION',
              style: Bp.sans(
                12,
                weight: Bp.bold,
                color: Bp.goldInk,
                spacing: 1.2,
              ),
            ),
            const SizedBox(height: SvSpace.s16),
            Text(
              'This certifies that Testchild Five has successfully completed the course',
              textAlign: TextAlign.center,
              style: Bp.sans(12),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Basics of Swara — Module 1',
              textAlign: TextAlign.center,
              style: Bp.serif(22),
            ),
            Text('in Carnatic Vocal', style: Bp.sans(12, color: Bp.muted)),
            const SizedBox(height: SvSpace.s20),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        'Your Vocal teacher',
                        style: Bp.sans(12, weight: Bp.semi),
                      ),
                      Text('Instructor', style: Bp.sans(10, color: Bp.muted)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Text(
                        'June 15, 2024',
                        style: Bp.sans(12, weight: Bp.semi),
                      ),
                      Text('Date', style: Bp.sans(10, color: Bp.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s12),
            Text(
              'Credential ID: VER-2024-SAM-0142-M1',
              style: Bp.sans(10, color: Bp.muted),
            ),
          ],
        ),
      ),
      BpButton('Download PDF', onPressed: () => _downloadSheet(context)),
      BpButton(
        'Share Certificate',
        outlined: true,
        onPressed: () => _shareSheet(context),
      ),
    ],
  );
}

/// Figma `Certificates / Verification` (`12515:77481`), `Verification
/// Failed` (`12515:77527`), `Verification Expired` (`12515:77563`).
class CertificateVerification extends StatefulWidget {
  const CertificateVerification({super.key});

  @override
  State<CertificateVerification> createState() =>
      _CertificateVerificationState();
}

class _CertificateVerificationState extends State<CertificateVerification> {
  int _s = 0;

  @override
  Widget build(BuildContext context) {
    Widget header(IconData i, Color c, String t) => Column(
      children: <Widget>[
        Text('SaMaVeDa Music Academy', style: Bp.serif(16, color: Bp.goldInk)),
        const SizedBox(height: SvSpace.s16),
        Icon(i, size: 56, color: c),
        const SizedBox(height: SvSpace.s8),
        Text(t, style: Bp.serif(24, color: c)),
      ],
    );
    return BpPage(
      title: 'Verification',
      children: <Widget>[
        PreviewStateChips(
          labels: const <String>['Verified', 'Failed', 'Expired'],
          selected: _s,
          onSelected: (int i) => setState(() => _s = i),
        ),
        ...switch (_s) {
          0 => <Widget>[
            header(LucideIcons.badgeCheck, Bp.success, 'Verified Certificate'),
            const BpTitledCard(
              title: 'Credential',
              children: <Widget>[
                BpKeyValue('Certificate Holder', 'Testchild Five'),
                BpKeyValue(
                  'Course',
                  'Carnatic Vocal — Basics of Swara Module 1',
                ),
                BpKeyValue('Level', 'Foundation'),
                BpKeyValue('Grade', 'A — Distinction'),
                BpKeyValue('Issue Date', 'June 15, 2024'),
                BpKeyValue('Credential ID', 'VER-2024-SAM-0142-M1'),
                BpKeyValue('Issuing Authority', 'SaMaVeDa Music Academy'),
              ],
            ),
            Text(
              'This credential has been verified and is authentic.',
              textAlign: TextAlign.center,
              style: Bp.sans(12, color: Bp.success),
            ),
            BpButton(
              'Verify Another',
              outlined: true,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
          1 => <Widget>[
            header(LucideIcons.circleX, Bp.danger, 'Verification Failed'),
            Text(
              'The credential you are trying to verify could not be found. This may be due to:\n'
              '• Invalid or tampered QR code\n• Certificate has been revoked\n• Credential ID does not exist',
              style: Bp.sans(14),
            ),
            BpButton('Try Again', onPressed: () => setState(() => _s = 0)),
            BpButton(
              'Contact Support',
              outlined: true,
              onPressed: () => openModule(context, BpModule.support),
            ),
          ],
          _ => <Widget>[
            header(LucideIcons.clockAlert, Bp.late, 'Certificate Expired'),
            const BpTitledCard(
              title: 'Credential',
              children: <Widget>[
                BpKeyValue('Certificate Holder', 'Testchild Five'),
                BpKeyValue('Course', 'Carnatic Vocal — Foundation Level'),
                BpKeyValue('Expiry Date', 'January 15, 2024'),
                BpKeyValue('Status', 'EXPIRED', valueColor: Bp.danger),
              ],
            ),
            Text(
              'This certificate has passed its validity period. The holder may need to renew.',
              textAlign: TextAlign.center,
              style: Bp.sans(12, color: Bp.muted),
            ),
            BpButton(
              'Contact Academy',
              onPressed: () => openModule(context, BpModule.support),
            ),
          ],
        },
      ],
    );
  }
}

/// Figma `Certificates / Search` (`12515:77601`).
class CertificateSearch extends StatelessWidget {
  const CertificateSearch({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Search Certificates',
    children: <Widget>[
      const BpSearchField(hint: 'Search by name, course, or ID...'),
      const BpSectionTitle('Recent Searches'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final String r in const <String>[
            'Basics of Swara',
            'Workshop Certificate',
            'CERT-2024',
          ])
            BpBadge(r, fill: Bp.sand, color: Bp.ink, size: 12),
        ],
      ),
      const BpSectionTitle('Suggested'),
      BpMenuItem(
        icon: LucideIcons.award,
        label: 'Carnatic Vocal — Advanced Alankaras',
        description: 'EARNED • Module 2 • Issued Jul 10, 2024',
        onTap: () => bpOpen(context, const CertificateDetail()),
      ),
      const BpMenuItem(
        icon: LucideIcons.hourglass,
        label: 'Syllabus Swara Assessment',
        description: 'IN PROGRESS • Estimated Completion: Sep 2024',
      ),
    ],
  );
}

// ───────────────────────────── Achievements ─────────────────────────────

const List<(String, String, String, String)> _timeline =
    <(String, String, String, String)>[
      (
        'Jul 10',
        'Badge',
        '7-Day Practice Streak',
        'Rigorous daily riyaz maintenance.',
      ),
      (
        'Jul 5',
        'Milestone',
        'Module 1 Complete',
        'Passed pitch test with high honors.',
      ),
      (
        'Jun 28',
        'Badge',
        '20 Lessons Milestone',
        'Steady foundation course progress.',
      ),
      (
        'Jun 15',
        'Certificate',
        'First Certificate Earned',
        'Awarded by your Vocal teacher for Swara basics.',
      ),
      (
        'Jun 15',
        'Milestone',
        'Basics of Swara Completed',
        'Symphony module baseline established.',
      ),
      (
        'Mar 10',
        'Award',
        'Perfect Attendance — March',
        'Consistent presence in March lessons.',
      ),
      ('Jan 15', 'Badge', 'First Lesson', 'Symphony journey initiated.'),
    ];

/// Figma `Achievements / Overview` (`12475:15959`).
class AchievementsOverview extends StatelessWidget {
  const AchievementsOverview({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_sample(context)) {
      return const BpPage(
        title: 'Achievements',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.sparkles,
            title: 'No Achievements Yet',
            message: 'Achievements the academy awards you will appear here.',
          ),
        ],
      );
    }
    return BpPage(
      title: 'Achievements',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Search achievements',
            onPressed: () => bpOpen(context, const AchievementSearch()),
            icon: const Icon(LucideIcons.search, color: Bp.maroon),
          ),
          IconButton(
            tooltip: 'More actions',
            onPressed: () => _achievementActions(context),
            icon: const Icon(LucideIcons.ellipsisVertical, color: Bp.maroon),
          ),
        ],
      ),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(SvSpace.s16),
          decoration: BoxDecoration(
            color: Bp.maroon,
            borderRadius: BorderRadius.circular(SvRadius.xl),
          ),
          child: Row(
            children: <Widget>[
              const Icon(LucideIcons.trophy, color: Bp.gold, size: 28),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Text(
                  'You have earned 5 achievement milestones!',
                  style: Bp.serif(18, color: Bp.white),
                ),
              ),
            ],
          ),
        ),
        BpSectionTitle(
          'Honorary Badges',
          action: 'View All',
          onAction: () => bpOpen(context, const MilestoneDetail()),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final (IconData i, String l, bool locked)
                in const <(IconData, String, bool)>[
                  (LucideIcons.music, 'First Lesson', false),
                  (LucideIcons.flame, '7-Day Streak', false),
                  (LucideIcons.calendarCheck, 'Perfect Attendance', false),
                  (LucideIcons.bookOpen, 'Module Complete', false),
                  (LucideIcons.lock, '20 Lessons', true),
                ])
              InkWell(
                onTap: locked
                    ? null
                    : () => bpOpen(context, AchievementDetail(name: l)),
                child: SizedBox(
                  width: 72,
                  child: Opacity(
                    opacity: locked ? 0.5 : 1,
                    child: _iconLabel(i, locked ? '$l\nLocked' : l),
                  ),
                ),
              ),
          ],
        ),
        BpSectionTitle(
          'Milestone Timeline',
          action: 'View All',
          onAction: () => bpOpen(context, const AchievementTimeline()),
        ),
        for (final (String d, String _, String t, String s)
            in _timeline
                .where(
                  (e) =>
                      e.$3 != 'Basics of Swara Completed' &&
                      e.$3 != 'Perfect Attendance — March',
                )
                .take(5))
          BpCard(
            radius: 12,
            onTap: () => t == '7-Day Practice Streak'
                ? bpOpen(context, const AchievementCelebration())
                : bpOpen(context, AchievementDetail(name: t)),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 52,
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
              ],
            ),
          ),
        BpTitledCard(
          title: 'Competition Awards',
          sand: true,
          children: <Widget>[
            Text(
              'No competition awards yet. Participate to earn!',
              style: Bp.sans(12, color: Bp.muted),
            ),
            BpButton(
              'Browse Events',
              outlined: true,
              onPressed: () => DiscoverRoutes.events(context),
            ),
          ],
        ),
        Text(
          'Coming Soon: Featured Student of the Month',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    );
  }
}

/// Figma `Achievements / Sheet — Actions` (`12523:74388`).
Future<void> _achievementActions(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Achievement Actions',
  children: (BuildContext s) => <Widget>[
    for (final (IconData i, String l, VoidCallback f)
        in <(IconData, String, VoidCallback)>[
          (
            LucideIcons.share2,
            'Share Achievement',
            () => _shareAchievement(context),
          ),
          (
            LucideIcons.download,
            'Download Badge Image',
            () => bpOpen(context, const BadgePreview()),
          ),
          (
            LucideIcons.award,
            'View Certificate',
            () => bpOpen(context, const CertificateDetail()),
          ),
          (
            LucideIcons.history,
            'View Timeline',
            () => bpOpen(context, const AchievementTimeline()),
          ),
          (
            LucideIcons.listFilter,
            'Filter Achievements',
            () => _achievementFilters(context),
          ),
          (
            LucideIcons.copy,
            'Copy Achievement Link',
            () => showSvToast(context, 'Preview: link copied (sample).'),
          ),
        ])
      BpSheetAction(
        icon: i,
        label: l,
        onTap: () {
          Navigator.pop(s);
          f();
        },
      ),
    const SizedBox(height: SvSpace.s8),
    BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(s)),
  ],
);

/// Figma `Achievements / Sheet — Filters` (`12523:74564`).
Future<void> _achievementFilters(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Filter Achievements',
  children: (BuildContext s) {
    final List<int> sel = <int>[0, 0, 0, 0];
    final List<(String, List<String>)> groups = <(String, List<String>)>[
      (
        'Course',
        <String>['All', 'Carnatic Vocal', 'Hindustani', 'Instruments'],
      ),
      (
        'Type',
        <String>['All', 'Badges', 'Milestones', 'Awards', 'Certificates'],
      ),
      ('Year', <String>['All', '2024', '2023']),
      ('Sort By', <String>['Most Recent', 'Oldest First', 'Category']),
    ];
    return <Widget>[
      StatefulBuilder(
        builder: (BuildContext c, StateSetter set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int g = 0; g < groups.length; g++) ...<Widget>[
              Text(
                groups[g].$1,
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
              const SizedBox(height: SvSpace.s8),
              BpChips(
                labels: groups[g].$2,
                selected: sel[g],
                onSelected: (int i) => set(() => sel[g] = i),
              ),
              const SizedBox(height: SvSpace.s16),
            ],
          ],
        ),
      ),
      BpButton('Apply Filters', onPressed: () => Navigator.pop(s)),
      const SizedBox(height: SvSpace.s8),
      BpButton('Reset All', outlined: true, onPressed: () => Navigator.pop(s)),
    ];
  },
);

/// Figma `Achievements / Dialog — Share` (`12523:74760`) → `Shared
/// Success` (`12523:75002`).
Future<void> _shareAchievement(BuildContext context) async {
  final String? via = await showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (BuildContext ctx) => Dialog(
      backgroundColor: Bp.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SvSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Share Achievement', style: Bp.serif(20)),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Choose how you would like to share your 7-Day Practice Streak achievement.',
              style: Bp.sans(14, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s16),
            for (final String o in const <String>[
              'Share as Image',
              'Share Link',
              'Download Badge',
            ]) ...<Widget>[
              BpButton(
                o,
                outlined: true,
                onPressed: () => Navigator.pop(ctx, o),
              ),
              const SizedBox(height: SvSpace.s8),
            ],
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    ),
  );
  if (via == null || !context.mounted) return;
  await bpAct(
    context,
    action: 'Sharing an achievement',
    simulate: () => bpOpen(
      context,
      _Result(
        header: 'Shared',
        title: 'Achievement Shared!',
        message: 'Preview: nothing was sent. Your 7-Day Practice Streak achievement would be shared.',
        details: <(String, String)>[
          ('Achievement', '7-Day Practice Streak'),
          ('Shared via', via == 'Share as Image' ? 'Image' : via),
          ('Date', 'July 10, 2024'),
        ],
        primary: 'View Achievement',
        onPrimary: () =>
            bpOpen(context, const AchievementDetail(name: '7-Day Streak')),
        secondary: 'Back to Achievements',
      ),
    ),
  );
}

/// Figma `Achievements / Detail` (`12519:73309`).
class AchievementDetail extends StatelessWidget {
  const AchievementDetail({super.key, this.name = 'First Lesson'});

  final String name;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Achievement Detail',
    children: <Widget>[
      Center(
        child: InkWell(
          onTap: () => bpOpen(context, const BadgePreview()),
          child: _iconLabel(LucideIcons.music, name),
        ),
      ),
      const Center(
        child: BpBadge('EARNED', fill: Bp.successFill, color: Bp.success),
      ),
      const BpTitledCard(
        title: 'Achievement Details',
        children: <Widget>[
          BpKeyValue('Achievement Type', 'Skill Badge'),
          BpKeyValue('Course', 'Carnatic Vocal'),
          BpKeyValue('Instructor', 'Your Vocal teacher'),
          BpKeyValue('Branch', 'Kochi Main Branch'),
          BpKeyValue('Date Earned', 'January 15, 2024'),
          BpKeyValue('Level', 'Foundation'),
        ],
      ),
      BpTitledCard(
        title: 'Skills Demonstrated',
        sand: true,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String s in const <String>[
                'Swara Recognition',
                'Pitch Accuracy',
                'Rhythm Basics',
              ])
                BpBadge(s, fill: Bp.white, color: Bp.maroon, size: 12),
            ],
          ),
        ],
      ),
      BpCard(
        onTap: () => bpOpen(context, const MilestoneDetail()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Milestone Information', style: Bp.serif(18)),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Part of the Foundation Journey milestone. 5 of 12 achievements completed.',
              style: Bp.sans(12),
            ),
            const SizedBox(height: SvSpace.s8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('Progress', style: Bp.sans(12, color: Bp.muted)),
                ),
                Text('42%', style: Bp.sans(12, weight: Bp.bold)),
              ],
            ),
            const SizedBox(height: 6),
            const LinearProgressIndicator(
              value: 0.42,
              color: Bp.gold,
              backgroundColor: Bp.sand,
            ),
          ],
        ),
      ),
      BpButton(
        'Share Achievement',
        onPressed: () => _shareAchievement(context),
      ),
      BpButton(
        'View Certificate',
        outlined: true,
        onPressed: () => bpOpen(context, const CertificateDetail()),
      ),
    ],
  );
}

/// Figma `Achievements / Badge Preview` (`12519:73469`).
class BadgePreview extends StatelessWidget {
  const BadgePreview({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Badge Preview',
    children: <Widget>[
      Center(
        child: Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Bp.maroon,
            border: Border.all(color: Bp.gold, width: 6),
          ),
          child: const Icon(LucideIcons.music, size: 64, color: Bp.gold),
        ),
      ),
      Text('First Lesson', textAlign: TextAlign.center, style: Bp.serif(26)),
      Text(
        'Awarded for completing your very first music lesson at SaMaVeDa Music Academy. This marks the beginning of your classical journey.',
        textAlign: TextAlign.center,
        style: Bp.sans(14, color: Bp.muted),
      ),
      const BpTitledCard(
        title: 'Details',
        children: <Widget>[
          BpKeyValue('Earned on', 'January 15, 2024'),
          BpKeyValue('Awarded by', 'Your Vocal teacher'),
          BpKeyValue('Category', 'Beginner Milestone'),
        ],
      ),
      BpButton(
        'Download Badge Image',
        onPressed: () => bpAct(
          context,
          action: 'Downloading a badge',
          simulate: () => showSvToast(context, 'Preview: nothing was saved.'),
        ),
      ),
      BpButton(
        'Share Badge',
        outlined: true,
        onPressed: () => _shareAchievement(context),
      ),
    ],
  );
}

/// Figma `Achievements / Milestone Detail` (`12519:73599`).
class MilestoneDetail extends StatelessWidget {
  const MilestoneDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Milestone Detail',
    children: <Widget>[
      BpCard(
        sand: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Foundation Journey', style: Bp.serif(22)),
            Text(
              'Complete 12 foundation achievements to earn the Foundation Certificate',
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s12),
            Row(
              children: <Widget>[
                Text('42%', style: Bp.serif(28)),
                const Spacer(),
                Text('5 of 12', style: Bp.sans(12, weight: Bp.semi)),
              ],
            ),
            const SizedBox(height: 6),
            const LinearProgressIndicator(
              value: 0.42,
              color: Bp.gold,
              backgroundColor: Bp.white,
              minHeight: 8,
            ),
          ],
        ),
      ),
      const BpSectionTitle('Completed Achievements'),
      for (final (String n, String d) in const <(String, String)>[
        ('First Lesson', 'Jan 15'),
        ('7-Day Streak', 'Jul 10'),
        ('Perfect Attendance', 'Jul 10'),
        ('Module Complete', 'Jul 5'),
        ('20 Lessons', 'Jun 28'),
      ])
        BpMenuItem(
          icon: LucideIcons.circleCheck,
          label: n,
          description: d,
          onTap: () => bpOpen(context, AchievementDetail(name: n)),
        ),
      BpTitledCard(
        title: 'Next to Unlock',
        children: <Widget>[
          Text('Complete 30 Lessons', style: Bp.sans(14, weight: Bp.semi)),
          Text(
            'Continue your practice to reach 30 total lessons.',
            style: Bp.sans(12, color: Bp.muted),
          ),
        ],
      ),
      BpButton(
        'Continue Learning',
        onPressed: () {
          Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
          StudentScope.of(context).selectTab(StudentShell.home);
        },
      ),
    ],
  );
}

/// Figma `Achievements / Timeline` (`12523:73935`).
class AchievementTimeline extends StatefulWidget {
  const AchievementTimeline({super.key});

  @override
  State<AchievementTimeline> createState() => _AchievementTimelineState();
}

class _AchievementTimelineState extends State<AchievementTimeline> {
  static const List<String> _f = <String>[
    'All',
    'Badges',
    'Milestones',
    'Certificates',
    'Awards',
  ];
  int _sel = 0;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Achievement Timeline',
    gap: 12,
    children: <Widget>[
      BpChips(
        labels: _f,
        selected: _sel,
        onSelected: (int i) => setState(() => _sel = i),
      ),
      for (final (String d, String type, String t, String s) in _timeline)
        if (_sel == 0 || '${type}s' == _f[_sel])
          BpCard(
            radius: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 52,
                  child: Text(
                    d,
                    style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      BpBadge(type, fill: Bp.sand, color: Bp.goldInk),
                      const SizedBox(height: SvSpace.s4),
                      Text(t, style: Bp.sans(14, weight: Bp.semi)),
                      Text(s, style: Bp.sans(12, color: Bp.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
    ],
  );
}

/// Figma `Achievements / Search` (`12523:74129`).
class AchievementSearch extends StatelessWidget {
  const AchievementSearch({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Search Achievements',
    gap: 12,
    children: <Widget>[
      const BpSearchField(hint: 'Search achievements, badges, awards…'),
      const Wrap(
        spacing: 8,
        children: <Widget>[
          BpBadge(
            'Course: Carnatic Vocal',
            fill: Bp.sand,
            color: Bp.ink,
            size: 12,
          ),
          BpBadge('Year: 2024', fill: Bp.sand, color: Bp.ink, size: 12),
        ],
      ),
      Text(
        '4 achievements found',
        style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
      ),
      for (final (String t, String s, String d)
          in const <(String, String, String)>[
            (
              '7-Day Practice Streak',
              'Maintained daily practice for 7 days',
              'Jul 10, 2024',
            ),
            (
              'Module 1 Complete',
              'Passed all module assessments',
              'Jul 5, 2024',
            ),
            ('Perfect Attendance', 'March attendance award', 'Mar 10, 2024'),
            ('First Lesson', 'Completed first music session', 'Jan 15, 2024'),
          ])
        BpMenuItem(
          icon: LucideIcons.award,
          label: t,
          description: '$s • $d',
          onTap: () => bpOpen(context, AchievementDetail(name: t)),
        ),
      Row(
        children: <Widget>[
          Text('Sort by', style: Bp.sans(12, color: Bp.muted)),
          const SizedBox(width: SvSpace.s8),
          Text('Most Recent', style: Bp.sans(12, weight: Bp.semi)),
        ],
      ),
    ],
  );
}

/// Figma `Achievements / Celebration` (`12523:74298`).
class AchievementCelebration extends StatelessWidget {
  const AchievementCelebration({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: '',
    children: <Widget>[
      const Center(
        child: Icon(LucideIcons.partyPopper, size: 72, color: Bp.gold),
      ),
      Text(
        'Achievement Unlocked!',
        textAlign: TextAlign.center,
        style: Bp.serif(28),
      ),
      Text(
        '7-Day Practice Streak',
        textAlign: TextAlign.center,
        style: Bp.serif(20, color: Bp.goldInk),
      ),
      Text(
        'You maintained a rigorous daily riyaz practice for 7 consecutive days. Keep up the amazing discipline!',
        textAlign: TextAlign.center,
        style: Bp.sans(14, color: Bp.muted),
      ),
      const BpTitledCard(
        title: 'Summary',
        children: <Widget>[
          BpKeyValue('Date Earned', 'July 10, 2024'),
          BpKeyValue('Category', 'Practice Discipline'),
          BpKeyValue('Next Goal', '14-Day Streak'),
        ],
      ),
      BpButton(
        'Share Achievement',
        onPressed: () => _shareAchievement(context),
      ),
      BpButton(
        'View All Achievements',
        outlined: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}
