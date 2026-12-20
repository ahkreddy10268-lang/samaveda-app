import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../../core/widgets/pending_feature_card.dart';
import '../data/academy_records.dart';
import 'admin_common.dart';
import 'admin_shell.dart' show AdminContext;

/// One open academy decision (Stitch A13 copy, as published).
typedef AcademyDecision = ({
  String area,
  String title,
  String awaiting,
  String why,
  String features,
  String status,
  String action,
});

const List<AcademyDecision> academyDecisions = <AcademyDecision>[
  (
    area: 'Decision 1 · Financial',
    title: 'Payments & Financial Policy',
    awaiting:
        'Final fee slabs, refund/leave rules, and payment gateway or '
        'bank/UPI credentials.',
    why:
        'Prevents displaying unapproved fee commitments or payment '
        'instructions to parents.',
    features:
        'Parent Fees, Payment Instructions, and automated payment '
        'reconciliation.',
    status: 'Blocked — manual verification preview only.',
    action: 'Confirm official fee schedule and refund policy in writing.',
  ),
  (
    area: 'Decision 2 · Legal & Data',
    title: 'Privacy, Consent & Guardian Data',
    awaiting:
        'Approved Privacy Policy, Terms of Use, and minor-student guardian '
        'consent wording.',
    why:
        'Required before storing live child/guardian records or recording '
        'digital consent.',
    features:
        'Privacy & Terms, Guardian Consent recording, and live People '
        'directory.',
    status: 'Blocked — consent button disabled in Privacy & Terms.',
    action: 'Approve legal privacy and consent text for publication.',
  ),
  (
    area: 'Decision 3 · Access & Security',
    title: 'Staff Invitation & Authentication',
    awaiting:
        'Staff onboarding delivery channel and additional admin sign-in '
        'verification policy.',
    why:
        'Invitation records alone do not deliver credentials or enforce '
        'branch-role boundaries.',
    features: 'Staff, Invite Staff, Invitation Saved, and Account Activation.',
    status: 'Partial — invitation records exist; delivery blocked.',
    action: 'Approve staff invitation delivery method and admin sign-in rules.',
  ),
  (
    area: 'Decision 4 · Student Portal',
    title: 'Student Account Access',
    awaiting:
        'Age-appropriate student sign-in eligibility and guardian-supervised '
        'access rules.',
    why:
        'Determines when enrolled learners receive independent Student '
        'Portal credentials.',
    features: 'Student Access Pending and Student Home portal activation.',
    status: 'Blocked — Student Access Pending screen active.',
    action: 'Confirm student account rollout policy and minimum age rules.',
  ),
  (
    area: 'Decision 5 · Operations',
    title: 'Teaching Structure, Classes & Schedules',
    awaiting:
        'Confirmed batch definitions, teacher assignments, and '
        'online/offline timetable rules.',
    why:
        'Live attendance, class history, and parent schedules cannot run '
        'without approved batches.',
    features: 'Teaching Setup, Teacher Calendar, and Parent Schedule.',
    status: 'Blocked — Teaching Setup is layout preview only.',
    action:
        'Approve batch structure, branch timings, and teacher roster mapping.',
  ),
];

/// Stitch A13 "Academy Setup": the five open academy decisions, each with
/// what it blocks. Decision 5 opens Teaching Setup (A14).
class AcademySetupScreen extends StatelessWidget {
  const AcademySetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return DetailPage(
      title: 'Academy Setup',
      header: AdminHero(
        section: 'Setup',
        title: 'Academy Setup',
        status: '${academyDecisions.length} Waiting',
      ),
      children: <Widget>[
        const SizedBox(height: SvSpace.s16),
        Text(
          '${academyDecisions.length} Decisions Awaiting Academy Owner',
          style: SvType.bodyBold.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: SvSpace.s4),
        Text(
          'Dependent features remain blocked or preview-only until the '
          'academy owner formally approves each policy below.',
          style: SvType.body.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s16),
        for (final AcademyDecision d in academyDecisions) ...<Widget>[
          _DecisionCard(d),
          const SizedBox(height: SvSpace.s12),
        ],
        SvPill(
          label: 'Open Teaching Setup Preview',
          style: SvPillStyle.outlined,
          onPressed: () => openPage(context, const TeachingSetupScreen()),
        ),
      ],
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard(this.d);
  final AcademyDecision d;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Material(
      color: c.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.xl),
        side: BorderSide(color: c.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: SvSpace.s16),
          childrenPadding: const EdgeInsets.fromLTRB(
            SvSpace.s16,
            0,
            SvSpace.s16,
            SvSpace.s16,
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            d.title,
            style: SvType.bodyBold.copyWith(color: c.textPrimary),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                d.area,
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s4),
              const SvChip(
                label: 'Decision needed from the academy',
                tone: SvChipTone.warning,
              ),
            ],
          ),
          children: <Widget>[
            for (final (String l, String v) in <(String, String)>[
              ('Awaiting', d.awaiting),
              ('Why it matters', d.why),
              ('Dependent features', d.features),
              ('Current status', d.status),
              ('Owner action', d.action),
            ]) ...<Widget>[
              Text(l, style: SvType.label.copyWith(color: c.gold700)),
              Text(v, style: SvType.body.copyWith(color: c.textPrimary)),
              const SizedBox(height: SvSpace.s8),
            ],
          ],
        ),
      ),
    );
  }
}

/// Stitch A14 "Teaching Setup" as the layout-only state A13 links to:
/// nothing can be configured until academy decision 5.
class TeachingSetupScreen extends StatelessWidget {
  const TeachingSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Teaching Setup',
    header: const AdminHero(
      section: 'Layout preview only',
      title: 'Teaching Setup',
    ),
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      const PendingFeatureCard(
        icon: Icons.hourglass_empty_outlined,
        title: 'Not open yet',
        message:
            'Batch creation, teacher mapping, and live schedules cannot be '
            'configured until Teaching Structure is approved.',
        waitingFor: 'Academy decision 5: teaching structure.',
      ),
      const SizedBox(height: SvSpace.s12),
      for (final (IconData i, String t) in const <(IconData, String)>[
        (Icons.layers_outlined, 'Batch & Level Structure'),
        (Icons.groups_outlined, 'Guru-to-Batch Assignment'),
        (Icons.schedule_outlined, 'Branch & Online Timetables'),
      ])
        SvNavRow(iconData: i, title: t, subtitle: 'Blocked', onTap: null),
    ],
  );
}

/// Stitch "Admin Notifications": operational alerts from live records.
class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key, required this.ctx});

  final AdminContext ctx;

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Admin Notifications',
    header: AdminHero(
      scope: ctx.scope,
      section: 'Alerts',
      title: ctx.isAdmin ? 'Admin Notifications' : 'Branch Notifications',
    ),
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      StreamBuilder<List<EnquiryRecord>>(
        stream: ctx.repository.enquiries(ctx.session),
        builder: (BuildContext context, AsyncSnapshot<List<EnquiryRecord>> s) {
          final int n = (s.data ?? const <EnquiryRecord>[])
              .where((EnquiryRecord e) => e.status == 'new')
              .length;
          return SvNavRow(
            iconData: Icons.mark_email_unread_outlined,
            title: '$n New ${n == 1 ? 'Enquiry' : 'Enquiries'}',
            subtitle: 'Open the Admissions tab to follow up',
            onTap: null,
          );
        },
      ),
      if (ctx.isAdmin) ...<Widget>[
        SvNavRow(
          iconData: Icons.rule_outlined,
          title: '${academyDecisions.length} Academy Setup Decisions Pending',
          subtitle: 'Teaching & student account rollout awaits approval',
          onTap: () => openPage(context, const AcademySetupScreen()),
        ),
        const SizedBox(height: SvSpace.s12),
        const PendingFeatureCard(
          icon: Icons.receipt_long_outlined,
          title: 'Fee receipts awaiting verification',
          message: 'Receipts families upload will be counted here.',
          waitingFor: 'Academy decision 1: payments policy.',
        ),
      ],
    ],
  );
}
