import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../branches/data/branch_catalog.dart';
import '../../branches/domain/branch.dart';
import '../../discover/discover_routes.dart';
import '../../student/blueprint/bp_kit.dart';
import '../../teacher/blueprint/tp_kit.dart';
import '../presentation/child_profile_screen.dart' show ConsentLayoutScreen;
import 'parent_data.dart';
import 'pp_comms.dart';
import 'pp_home.dart';
import 'pp_shell.dart';

/// Opens the public page of [child]'s branch (contact details there follow
/// the content-approval rules).
void ppBranch(BuildContext context, ParentChild child) {
  final Branch? b = BranchCatalog.byId(
    child.record?.branchId ?? child.branch.toLowerCase(),
  );
  if (b != null) DiscoverRoutes.branch(context, b);
}

/// Figma `Child Profile / Child Profile` (`12578:20062`), the Profile tab.
class ChildProfile extends StatelessWidget {
  const ChildProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentChild? child = scope.current;
    final ParentSample? s = scope.sample;
    return TpPage(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Child Profile', style: Bp.serif(28)),
              ),
            ),
            if (scope.data.children.length > 1)
              TextButton.icon(
                onPressed: () => showFamily(context),
                iconAlignment: IconAlignment.end,
                icon: const Icon(LucideIcons.chevronDown, size: 16),
                label: Text(
                  'Switch',
                  style: Bp.sans(13, weight: Bp.semi, color: Bp.maroon),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Bp.sand,
                  foregroundColor: Bp.maroon,
                  minimumSize: const Size(48, 40),
                ),
              ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () => ppOpen(context, const ParentSettings()),
              icon: const Icon(LucideIcons.settings, color: Bp.maroon),
            ),
          ],
        ),
        if (child == null)
          TpEmpty(
            icon: LucideIcons.user,
            title: 'No Child Profile Linked',
            message:
                "Your child's profile appears here once the academy links "
                'them to your account.',
            primary: 'Link Child Profile',
            onPrimary: () => ppLinkChild(context),
          )
        else ...<Widget>[
          const SizedBox(height: SvSpace.s20),
          Row(
            children: <Widget>[
              BpAvatar(size: 80, asset: child.avatar, name: child.name),
              const SizedBox(width: SvSpace.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(child.name, style: Bp.serif(28)),
                    if (s != null) ...<Widget>[
                      Text(
                        'Student ID: ${s.studentId}',
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                      const SizedBox(height: 6),
                      const TpPill(
                        'ACTIVE',
                        color: Bp.success,
                        fill: Bp.successFill,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (s != null)
            ..._sample(context, s, child)
          else ...<Widget>[
            PpCard(
              title: 'Enrollment Details',
              children: <Widget>[
                PpRow('Course', child.course),
                PpRow('Branch', '${child.branch} Branch'),
                if (child.relationship case final String r)
                  PpRow('You are linked as', r),
              ],
            ),
            PpCard(
              title: 'Academic Progress',
              children: <Widget>[
                Text(
                  "Lessons, assessments and ${child.firstName}'s Musical "
                  'Growth appear here once their teacher shares them.',
                  style: Bp.sans(13, color: Bp.muted),
                ),
              ],
            ),
            PpCard(
              title: 'Branch Information',
              children: <Widget>[
                PpRow('Branch', '${child.branch} Branch'),
                PpLink('View on Map ›', onTap: () => ppBranch(context, child)),
              ],
            ),
          ],
          _Consent(child: child),
          const PpCaps('QUICK ACTIONS'),
          PpQuickGrid(ppQuickActions(context)),
        ],
      ],
    );
  }

  List<Widget> _sample(
    BuildContext context,
    ParentSample s,
    ParentChild child,
  ) => <Widget>[
    PpCard(
      title: 'Enrollment Details',
      children: <Widget>[
        for (final (String k, String v) in s.enrollment) PpRow(k, v),
      ],
    ),
    PpCard(
      title: 'Academic Progress',
      children: <Widget>[
        for (final (String k, String v) in s.academic) PpRow(k, v),
        PpRow('Overall Progress', '${((child.progress ?? 0) * 100).round()}%'),
        const SizedBox(height: 6),
        TpBar(child.progress ?? 0),
        const SizedBox(height: SvSpace.s8),
        for (final (String k, String v) in s.academicNext) PpRow(k, v),
      ],
    ),
    PpCard(
      title: 'Current Learning Goals',
      children: <Widget>[
        for (int i = 0; i < s.goals.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SvSpace.s4),
            child: Row(
              children: <Widget>[
                Icon(Icons.circle, size: 6, color: i < 3 ? Bp.gold : Bp.maroon),
                const SizedBox(width: 10),
                Expanded(child: Text(s.goals[i], style: Bp.sans(12))),
              ],
            ),
          ),
        PpLink(
          'View All Goals ›',
          onTap: () => ppGo(context, ParentShell.progress),
        ),
      ],
    ),
    PpCard(
      title: 'Teacher Information',
      children: <Widget>[
        Row(
          children: <Widget>[
            BpAvatar(size: 52, asset: s.teacherAvatar, name: s.teacherName),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(s.teacherName, style: Bp.sans(14, weight: Bp.semi)),
                  Text(s.teacherRole, style: Bp.sans(10, color: Bp.muted)),
                  Text(
                    'Gachibowli Academy',
                    style: Bp.sans(10, color: Bp.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: BpButton(
                'Message',
                outlined: true,
                onPressed: () => ppOpen(context, const MessageDetail()),
              ),
            ),
            // 'View Profile' (TeacherDetail) hidden from navigation (D97).
          ],
        ),
      ],
    ),
    PpCard(
      title: 'Branch Information',
      children: <Widget>[
        for (final (String k, String v) in s.branchInfo) PpRow(k, v),
        PpLink('View on Map ›', onTap: () => ppBranch(context, child)),
      ],
    ),
    PpCard(
      fill: const Color(0xFFFFF9E8),
      children: <Widget>[
        for (final (String k, String v) in s.milestones) ...<Widget>[
          TpEyebrow(k),
          const SizedBox(height: SvSpace.s4),
          Text(
            v,
            style: k == s.milestones.first.$1
                ? Bp.serif(18)
                : Bp.sans(14, weight: Bp.medium),
          ),
          const SizedBox(height: 10),
        ],
      ],
    ),
  ];
}

/// Consent status for [child]. Not a Parent frame: Blueprint v2 P09
/// (`12704:2341`) is kept; "Give consent" stays disabled (decision 2).
class _Consent extends StatelessWidget {
  const _Consent({required this.child});

  final ParentChild child;

  @override
  Widget build(BuildContext context) {
    final String? r = child.relationship;
    final bool given = child.consentVersion != null;
    return PpCard(
      title: 'Your consent',
      children: <Widget>[
        PpTile(
          title: r == null
              ? 'Link details unavailable'
              : given
              ? 'Consent given'
              : 'Not requested yet',
          body: r == null
              ? 'Ask the academy to check how you are linked to this child.'
              : given
              ? 'Linked as $r. Form version ${child.consentVersion}.'
              : 'Linked as $r. The academy will ask for your consent here '
                    'once its consent form is approved.',
          leading: Icon(
            given ? LucideIcons.circleCheck : LucideIcons.shieldCheck,
            size: 20,
            color: Bp.maroon,
          ),
          onTap: r == null || given
              ? null
              : () => ppOpen(
                  context,
                  ConsentLayoutScreen(
                    childName: child.firstName,
                    relationship: r,
                  ),
                ),
        ),
      ],
    );
  }
}

/// Figma `Child Profile / Teacher Detail` (`12584:77362`). The
/// Qualifications block is left out: faculty qualifications need the
/// academy's approval.
class TeacherDetail extends StatelessWidget {
  const TeacherDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentSample s = ParentScope.of(context).sample!;
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Teacher Profile'),
        const SizedBox(height: SvSpace.s20),
        Center(
          child: BpAvatar(
            size: 96,
            asset: s.teacherAvatar,
            name: s.teacherName,
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Text(s.teacherName, textAlign: TextAlign.center, style: Bp.serif(24)),
        Text(
          'Carnatic Vocal Teacher',
          textAlign: TextAlign.center,
          style: Bp.sans(13, color: Bp.muted),
        ),
        PpCard(
          title: 'Details',
          children: <Widget>[
            for (final (String k, String v) in s.teacherDetails) PpRow(k, v),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        Row(
          children: <Widget>[
            Expanded(
              child: BpButton(
                'Send Message',
                onPressed: () => ppOpen(context, const MessageDetail()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BpButton(
                'Book PTM',
                outlined: true,
                onPressed: () => ppUnavailable(
                  context,
                  'Booking a parent-teacher meeting',
                  'Meeting slots open once the academy sets them up.',
                ),
              ),
            ),
          ],
        ),
        PpCard(
          title: "Teacher's Recent Remark",
          children: <Widget>[
            Text(
              '"${s.guruRemark}"',
              style: Bp.serif(15).copyWith(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Figma `Settings / Settings` (`12578:20730`). Real accounts change
/// nothing that is not saved: every preference explains why it is fixed.
class ParentSettings extends StatefulWidget {
  const ParentSettings({super.key});

  @override
  State<ParentSettings> createState() => _ParentSettingsState();
}

class _ParentSettingsState extends State<ParentSettings> {
  final List<bool> _notify = <bool>[true, true, true, true, true, true];
  bool _bio = false;
  bool _contrast = false;
  bool _motion = false;

  static const List<(String, String)> _prefs = <(String, String)>[
    ('Push Notifications', 'Receive alerts on your device'),
    ('Attendance Alerts', 'Get notified about absences'),
    ('Practice Reminders', 'Daily practice session reminders'),
    ('Fee Reminders', 'Payment due date notifications'),
    ('Event Updates', 'New events and registration alerts'),
    ('Teacher Messages', 'New message notifications'),
  ];

  void _toggle(String what, String reason, VoidCallback change) => ppAct(
    context,
    action: what,
    simulate: () => setState(change),
    reason: reason,
  );

  Widget _row(String label, {String? value, required VoidCallback onTap}) {
    final String? v = value;
    return PpTile(
      title: label,
      onTap: onTap,
      meta: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (v != null) Text(v, style: Bp.sans(12, color: Bp.muted)),
          const Icon(LucideIcons.chevronRight, size: 16, color: Bp.chevron),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final bool preview = scope.data.synthetic;
    const String notifReason =
        'Notifications are not delivered by the app yet.';
    const String phoneReason =
        "It follows your phone's accessibility settings.";
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(
          title: 'Settings',
          subtitle: 'Manage your parent portal preferences',
        ),
        PpCard(
          children: <Widget>[
            Row(
              children: <Widget>[
                BpAvatar(size: 52, name: preview ? 'Testparent Four' : null),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        preview ? 'Testparent Four' : 'Parent or guardian',
                        style: Bp.serif(20),
                      ),
                      Text(
                        <String>[
                          preview ? 'Portal Admin' : 'Signed in',
                          ?scope.data.account,
                        ].join(' • '),
                        style: Bp.sans(12, color: Bp.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const PpCaps('NOTIFICATION PREFERENCES'),
        for (int i = 0; i < _prefs.length; i++)
          BpToggleRow(
            label: _prefs[i].$1,
            description: _prefs[i].$2,
            value: preview && _notify[i],
            onChanged: (bool v) => _toggle(
              'Changing notification settings',
              notifReason,
              () => _notify[i] = v,
            ),
          ),
        const PpCaps('PRIVACY & SECURITY'),
        _row(
          'Change Password',
          onTap: () => ppUnavailable(
            context,
            'Changing a password',
            'You sign in with a one-time code sent to your phone, so there is '
                'no password.',
          ),
        ),
        BpToggleRow(
          label: 'Biometric Login',
          description: 'Use Face ID or fingerprint',
          value: _bio,
          onChanged: (bool v) => _toggle(
            'Biometric login',
            'It is not set up yet.',
            () => _bio = v,
          ),
        ),
        _row(
          'Two-Factor Authentication',
          value: preview ? 'Enabled' : null,
          onTap: () => ppUnavailable(
            context,
            'Two-factor settings',
            'Your phone number already confirms each sign-in.',
          ),
        ),
        _row(
          'Login History',
          onTap: () => ppUnavailable(context, 'Login history'),
        ),
        const PpCaps('DISPLAY & ACCESSIBILITY'),
        _row(
          'Language',
          value: 'English',
          onTap: () => ppUnavailable(
            context,
            'Choosing a language',
            'The app is in English for now.',
          ),
        ),
        _row(
          'Text Size',
          value: 'Phone setting',
          onTap: () =>
              ppUnavailable(context, 'Changing text size here', phoneReason),
        ),
        BpToggleRow(
          label: 'High Contrast Mode',
          description: 'Enhanced visibility for text',
          value: _contrast,
          onChanged: (bool v) =>
              _toggle('High contrast mode', phoneReason, () => _contrast = v),
        ),
        BpToggleRow(
          label: 'Reduce Motion',
          description: 'Minimize animations',
          value: _motion,
          onChanged: (bool v) =>
              _toggle('Reduce motion', phoneReason, () => _motion = v),
        ),
        const PpCaps('DATA & STORAGE'),
        _row(
          'Download History',
          value: preview ? '12 files' : null,
          onTap: () => ppUnavailable(context, 'Download history'),
        ),
        _row(
          'Clear Cache',
          value: preview ? '48 MB' : null,
          onTap: () => ppUnavailable(context, 'Clearing the cache'),
        ),
        _row(
          'Auto-Download Attachments',
          value: 'Wi-Fi only',
          onTap: () => ppUnavailable(context, 'Attachment downloads'),
        ),
        const PpCaps('ABOUT'),
        _row(
          'Terms of Service',
          onTap: () => ppUnavailable(
            context,
            'Terms of Service',
            "It appears once the academy approves the wording.",
          ),
        ),
        _row(
          'Privacy Policy',
          onTap: () => ppUnavailable(
            context,
            'The privacy policy',
            "It appears once the academy approves the wording.",
          ),
        ),
        _row('Licenses', onTap: () => showLicensePage(context: context)),
        const SizedBox(height: SvSpace.s20),
        BpButton(
          'Sign Out',
          outlined: true,
          color: Bp.danger,
          icon: LucideIcons.logOut,
          onPressed: () => ppSignOut(context),
        ),
        const SizedBox(height: SvSpace.s12),
        Text(
          'SaMaVeDa Music Academy',
          textAlign: TextAlign.center,
          style: Bp.sans(11, color: Bp.muted),
        ),
      ],
    );
  }
}

/// Figma `Support / Support` (`12578:20664`). Contact numbers, FAQ answers
/// and tickets wait for the academy; real accounts reach their branch's
/// public page.
class ParentSupport extends StatelessWidget {
  const ParentSupport({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentScope scope = ParentScope.of(context);
    final ParentSample? s = scope.sample;
    final ParentChild? child = scope.current;
    const String contactReason =
        "The academy's contact details are awaiting confirmation.";
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(
          title: 'Help & Support',
          subtitle: 'Academy helpdesk and documentation',
        ),
        if (s != null)
          for (final (String t, String b, String v) in s.contacts)
            PpCard(
              onTap: () => ppUnavailable(context, t, contactReason),
              children: <Widget>[
                Text(t, style: Bp.serif(18)),
                Text(b, style: Bp.sans(12, color: Bp.muted)),
                const SizedBox(height: 6),
                Text(
                  v,
                  style: Bp.sans(13, weight: Bp.semi, color: Bp.maroon),
                ),
              ],
            ),
        if (child != null)
          PpCard(
            onTap: () => ppBranch(context, child),
            children: <Widget>[
              const TpEyebrow('YOUR ASSIGNED BRANCH'),
              const SizedBox(height: 6),
              Text('${child.branch} Branch', style: Bp.serif(20)),
              const SizedBox(height: SvSpace.s4),
              Text(
                s?.branchLine ?? 'Open the branch page for its details.',
                style: Bp.sans(12, color: Bp.muted),
              ),
            ],
          ),
        if (s != null) ...<Widget>[
          const PpCaps('COMMON QUESTIONS'),
          for (final String q in const <String>[
            'How do I keep track of Riyaz minutes?',
            'How to reschedule class slots?',
            'Where do I download certificates?',
            'Fee payment and auto-debit setup?',
          ])
            PpTile(
              title: q,
              fill: Bp.sand,
              onTap: () => ppUnavailable(
                context,
                'This answer',
                'Answers appear once the academy approves them.',
              ),
            ),
          const PpCaps('SUPPORT CATEGORIES'),
          PpQuickGrid(<(IconData, String, VoidCallback)>[
            for (final (IconData i, String l) in const <(IconData, String)>[
              (LucideIcons.graduationCap, 'Admissions & Classes'),
              (LucideIcons.indianRupee, 'Fees & Payments'),
              (LucideIcons.calendarCheck, 'Attendance'),
              (LucideIcons.music, 'Riyaz & Practice'),
              (LucideIcons.award, 'Events & Certificates'),
              (LucideIcons.wrench, 'Technical Issues'),
            ])
              (i, l, () => ppUnavailable(context, 'Support requests')),
          ]),
          const PpCaps('YOUR TICKETS'),
          for (final (String t, String st, String m) in s.tickets)
            PpTile(
              title: t,
              body: m,
              fill: Bp.sand,
              meta: TpPill(
                st,
                color: st == 'Resolved' ? Bp.success : Bp.late,
                fill: st == 'Resolved' ? Bp.successFill : Bp.lateFill,
              ),
              onTap: () => ppUnavailable(context, 'Ticket details'),
            ),
          const PpCaps('OFFICE HOURS'),
          PpTile(
            title: s.teacherName,
            body: 'Teacher - Carnatic Vocal',
            fill: Bp.sand,
            leading: BpAvatar(size: 40, asset: s.teacherAvatar),
            meta: TextButton(
              onPressed: () => ppOpen(context, const MessageDetail()),
              child: Text(
                'Message',
                style: Bp.sans(12, weight: Bp.bold, color: Bp.maroon),
              ),
            ),
          ),
        ] else
          TpEmpty(
            icon: LucideIcons.lifeBuoy,
            title: 'No Support Tickets',
            message: "You haven't submitted any support requests yet.",
            primary: 'Create New Ticket',
            onPrimary: () => ppUnavailable(
              context,
              'Support tickets',
              'Until then, your branch can help you directly.',
            ),
          ),
      ],
    );
  }
}

/// Figma `Fees / Fees` (`12578:20381`). Amounts are the blueprint's sample,
/// preview only (D65); payment never runs in any build.
class ParentFees extends StatefulWidget {
  const ParentFees({super.key});

  @override
  State<ParentFees> createState() => _ParentFeesState();
}

class _ParentFeesState extends State<ParentFees> {
  int _tab = 0;

  Future<void> _pay() => ppUnavailable(
    context,
    'Paying fees in the app',
    'Online payments are not set up. Your branch can tell you how to pay.',
  );

  @override
  Widget build(BuildContext context) {
    final ParentSample? s = ParentScope.of(context).sample;
    if (s == null) {
      return const TpPage(
        back: true,
        children: <Widget>[
          TpHeader(title: 'Fees & Financials'),
          TpEmpty(
            icon: LucideIcons.creditCard,
            title: 'Fee details not in the app yet',
            message:
                'Fee status, payments and receipts will appear here. Until '
                'then, your branch can tell you your fee status.',
          ),
        ],
      );
    }
    return TpPage(
      back: true,
      children: <Widget>[
        const TpHeader(title: 'Fees & Financials'),
        const SizedBox(height: SvSpace.s16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Bp.successFill,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: <Widget>[
              const Icon(LucideIcons.circleCheck, size: 18, color: Bp.success),
              const SizedBox(width: 10),
              Text(
                'All Current Dues Paid',
                style: Bp.sans(13, weight: Bp.semi, color: Bp.success),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PpGrid(<Widget>[
          for (final (String v, String l) in s.feeTotals) PpStat(v, l),
        ], columns: 3),
        PpCard(
          children: <Widget>[
            const TpEyebrow('INSTALLMENT PROGRESS'),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                for (int q = 0; q < 4; q++) ...<Widget>[
                  if (q > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: q < 2 ? Bp.maroon : Bp.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: SvSpace.s4),
                        Text('Q${q + 1}', style: Bp.sans(10, color: Bp.muted)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              '2 of 4 installments paid • Next: Q3 (Aug 15)',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ),
        PpCard(
          children: <Widget>[
            const Row(
              children: <Widget>[
                Expanded(child: TpEyebrow('UPCOMING QUARTERLY FEE')),
                TpEyebrow('DUE DATE'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Expanded(child: Text('₹12,500', style: Bp.serif(26))),
                Text('Aug 15, 2024', style: Bp.sans(13, weight: Bp.semi)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: BpButton(
                    'Setup UPI AutoPay',
                    outlined: true,
                    onPressed: _pay,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: BpButton('Pay Now', onPressed: _pay)),
              ],
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s16),
        BpChips(
          labels: const <String>['Receipts', 'Breakdown', 'Accounts'],
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 0) ...<Widget>[
          PpCard(
            fill: const Color(0xFFFFF9E8),
            children: <Widget>[
              Text(
                'Sibling Discount Active — 10% Off',
                style: Bp.sans(13, weight: Bp.bold, color: Bp.maroon),
              ),
              Text(
                'Applied to quarterly fees • Saves ₹5,000/year',
                style: Bp.sans(12, color: Bp.muted),
              ),
            ],
          ),
          const PpCaps('RECEIPTS & HISTORY'),
          for (final (String t, String m) in s.receipts)
            PpTile(
              title: t,
              body: m,
              fill: Bp.sand,
              leading: const Icon(
                LucideIcons.receipt,
                size: 18,
                color: Bp.maroon,
              ),
              onTap: () => ppUnavailable(
                context,
                'Receipts',
                'Receipts appear once fees are in the app.',
              ),
            ),
        ] else
          const TpEmpty(
            icon: LucideIcons.fileText,
            title: 'Not in the app yet',
            message:
                'Fee breakdowns and accounts appear once fees are in '
                'the app.',
          ),
      ],
    );
  }
}
