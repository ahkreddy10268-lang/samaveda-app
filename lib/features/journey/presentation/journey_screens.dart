import 'package:material_ui/material_ui.dart';

import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../booking/domain/demo_request.dart';
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../branches/data/branch_stitch.dart';
import '../../courses/data/course_catalog.dart';
import '../data/journey_repository.dart';
import '../domain/guest_request.dart';
import 'lookup_screens.dart';
import 'visit_screens.dart';

/// Where journey pages lead in the guest app. Each link first closes the
/// journey pages, then opens its destination.
class JourneyLinks {
  const JourneyLinks({
    required this.bookDemo,
    this.courses,
    this.branches,
    this.gurus,
    this.moments,
    this.faq,
    this.events,
    this.home,
  });

  final VoidCallback bookDemo;
  final VoidCallback? courses;
  final VoidCallback? branches;
  final VoidCallback? gurus;
  final VoidCallback? moments;
  final VoidCallback? faq;
  final VoidCallback? events;
  final VoidCallback? home;

  VoidCallback get onBookDemo => bookDemo;

  /// Closes pushed journey pages, then runs [go].
  static VoidCallback? leave(BuildContext context, VoidCallback? go) =>
      go == null
      ? null
      : () {
          Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
          go();
        };
}

String courseName(String id) => CourseCatalog.byId(id)?.name ?? id;
String branchName(String? id) =>
    id == null ? 'Online' : BranchStitchContent.of(id)?.name ?? id;

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const List<String> _days = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "Saturday, 19 December".
String longDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

/// G43 — Your Request Details. A device-only request shows what the device
/// keeps (no name or number) and offers verification for the rest.
class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({
    super.key,
    required this.request,
    required this.repository,
    required this.links,
  });

  final GuestRequest request;
  final JourneyRepository repository;
  final JourneyLinks links;

  static const String title = 'Your Request Details';

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final GuestRequest r = request;
    final String? branchId = r.branchId;
    final BranchStitch? branch = BranchStitchContent.of(branchId ?? '');
    final List<String> pref = (r.preference ?? '').split(' · ');
    final DateTime? at = r.createdAt;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: title,
      subtitle:
          'Review the information you shared with SaMaVeDa Music Academy.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'View Request Status Timeline',
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.of(context).push(
              guestRoute<void>(
                builder: (_) => r.verified
                    ? RequestStatusScreen(
                        request: r,
                        repository: repository,
                        links: links,
                      )
                    : FindRequestScreen(repository: repository, links: links),
              ),
            ),
          ),
          SvTextAction(
            label: 'Find Another Request (OTP Lookup)',
            onPressed: () => Navigator.of(context).push(
              guestRoute<void>(
                builder: (_) =>
                    FindRequestScreen(repository: repository, links: links),
              ),
            ),
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'Request Information',
          child: BookingRows(<(String, String)>[
            ('Request Status', r.statusLabel),
            ('Request Reference', r.reference),
            if (at != null)
              (
                'Submission Date',
                '${at.day} ${_months[at.month - 1]} ${at.year}',
              ),
            ('Learning Offering', courseName(r.courseId)),
            if (r.bookingFor case final BookingFor b) ('Learner Type', b.label),
          ]),
        ),
        const SizedBox(height: SvSpace.s12),
        if (r.verified) ...<Widget>[
          BookingCard(
            title: 'Learner Information',
            child: BookingRows(<(String, String)>[
              ("Learner's Full Name", r.learnerName ?? '—'),
              if (r.learnerAge case final int a) ("Learner's Age", '$a'),
              if (r.bookingFor == BookingFor.myChild)
                ('Parent / Guardian Name', r.contactName ?? '—'),
            ]),
          ),
          const SizedBox(height: SvSpace.s12),
        ],
        BookingCard(
          title: 'Learning Preferences',
          child: BookingRows(<(String, String)>[
            ('Selected Learning Offering', courseName(r.courseId)),
            ('Preferred Branch', branchName(branchId)),
            if (branch != null) ('Branch Address', branch.address),
            if (pref.length == 2) ...<(String, String)>[
              ('Preferred Day', pref[0]),
              ('Preferred Time', pref[1]),
            ],
          ]),
        ),
        if (branch != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          BookingCard(
            title: '${branch.name} Weekly Timings',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: SvSpace.s4),
                Text(
                  'Published branch class timings for reference only. Your '
                  'preferred timing is not reserved.',
                  style: SvType.caption.copyWith(color: c.textSecondaryAa),
                ),
                BookingRows(<(String, String)>[
                  for (final (String day, List<(String, String)> times)
                      in branch.schedule)
                    for (final (String time, String what) in times)
                      (
                        '${day[0]}${day.substring(1).toLowerCase()} — $time',
                        what,
                      ),
                ]),
              ],
            ),
          ),
        ],
        const SizedBox(height: SvSpace.s12),
        if (r.verified)
          BookingCard(
            title: 'Contact Information',
            child: BookingRows(<(String, String)>[
              ('Mobile Number', r.mobile ?? '—'),
              ('Email Address', r.email ?? 'Not given'),
              ('Additional Message', r.message ?? 'None'),
            ]),
          )
        else
          const BookingNotice(
            icon: Icons.lock_outline_rounded,
            message:
                'Names and contact details are not kept on this device. '
                'Verify your mobile number to see them and follow your '
                'request status.',
          ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          title: 'What Happens Next?',
          message:
              'Your demo request has been received. The academy will review '
              'your preferences and contact you about the next steps. Your '
              'preferred day and time are not a confirmed appointment.',
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingHelpCard(title: 'SaMaVeDa Music Academy'),
      ],
    );
  }
}

/// G46 — Your Request Status: the journey stages, the current one marked,
/// and the actions that apply now.
class RequestStatusScreen extends StatelessWidget {
  const RequestStatusScreen({
    super.key,
    required this.request,
    required this.repository,
    required this.links,
  });

  final GuestRequest request;
  final JourneyRepository repository;
  final JourneyLinks links;

  static const String title = 'Your Request Status';

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(guestRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final GuestRequest r = request;
    final int now = r.stage;
    final ConfirmedVisit? visit = r.visit;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: title,
      subtitle:
          'Follow the progress of your demo request with SaMaVeDa Music '
          'Academy.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (visit?.status == 'confirmed')
            SvPill(
              label: 'View Confirmed Visit Details',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => _open(
                context,
                ConfirmedVisitScreen(
                  request: r,
                  repository: repository,
                  links: links,
                ),
              ),
            )
          else if (visit?.status == 'completed')
            SvPill(
              label: 'View Admission Next Steps',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => _open(
                context,
                VisitCompletedScreen(
                  request: r,
                  links: links,
                  repository: repository,
                ),
              ),
            ),
          SvTextAction(
            label: 'View Request Details',
            onPressed: () => _open(
              context,
              RequestDetailsScreen(
                request: r,
                repository: repository,
                links: links,
              ),
            ),
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'Current Status',
          child: Padding(
            padding: const EdgeInsets.only(top: SvSpace.s8),
            child: Text(
              r.statusLabel,
              style: SvType.title.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        BookingCard(
          title: 'Journey Progress',
          child: Column(
            children: <Widget>[
              const SizedBox(height: SvSpace.s12),
              for (int i = 0; i < journeyStages.length; i++)
                SvEntrance(
                  index: i < 6 ? i : 6,
                  child: _Stage(
                    label: journeyStages[i],
                    done: i < now,
                    current: i == now,
                    last: i == journeyStages.length - 1,
                    duration: m.normal,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        BookingCard(
          title: 'Request Summary',
          child: BookingRows(<(String, String)>[
            ('Reference', r.reference),
            if (r.learnerName case final String n) ('Learner name', n),
            ('Learning offering', courseName(r.courseId)),
            ('Preferred branch', branchName(r.branchId)),
            if (r.preference case final String p) ('Your preferred timing', p),
          ]),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          'Original preference only — not a reserved class slot.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(),
      ],
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.label,
    required this.done,
    required this.current,
    required this.last,
    required this.duration,
  });

  final String label;
  final bool done;
  final bool current;
  final bool last;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final Color dot = done
        ? c.successAa
        : current
        ? c.accent
        : c.divider;
    return Semantics(
      label:
          '$label, ${done
              ? 'done'
              : current
              ? 'current step'
              : 'not yet'}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Column(
              children: <Widget>[
                AnimatedContainer(
                  duration: duration,
                  width: SvSpace.s20,
                  height: SvSpace.s20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done || current ? dot : c.white,
                    border: Border.all(color: dot, width: 2),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 14, color: c.white)
                      : null,
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done ? c.successAa : c.divider,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: SvSpace.s16),
                child: Text(
                  label,
                  style: (current ? SvType.title : SvType.body).copyWith(
                    color: done || current ? c.textPrimary : c.textSecondaryAa,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
