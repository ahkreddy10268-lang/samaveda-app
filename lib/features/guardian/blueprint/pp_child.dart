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
