import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/external_links.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../../booking/domain/demo_request.dart';
import '../../booking/presentation/book_demo_screen.dart';
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../branches/data/branch_stitch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/journey_repository.dart';
import '../domain/guest_request.dart';
import 'admission_screens.dart';
import 'journey_screens.dart';

/// G47 — Your Demo Visit Is Confirmed: the date, time and branch the
/// academy confirmed, with Maps and a way to ask for a change.
class ConfirmedVisitScreen extends StatelessWidget {
  const ConfirmedVisitScreen({
    super.key,
    required this.request,
    required this.repository,
    required this.links,
  });

  final GuestRequest request;
  final JourneyRepository repository;
  final JourneyLinks links;

  static const String title = 'Your Demo Visit Is Confirmed!';

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final GuestRequest r = request;
    final ConfirmedVisit v = r.visit!;
    final BranchStitch? b = BranchStitchContent.of(v.branchId);
    final VisitChange? pending = r.change;
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      leading: Center(child: SvIconTile(Icons.event_available_rounded)),
      title: title,
      subtitle:
          'SaMaVeDa Music Academy has confirmed your demo visit. Here are '
          'your visit details.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'Back to Request Status',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SvTextAction(
            label: 'Request Reschedule or Cancellation',
            onPressed: pending != null
                ? null
                : () => Navigator.of(context).push(
                    guestRoute<void>(
                      builder: (_) => ManageVisitScreen(
                        request: r,
                        repository: repository,
                        links: links,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          child: Column(
            children: <Widget>[
              Text(
                'Confirmation Reference',
                style: SvType.label.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s4),
              SelectableText(
                r.reference,
                style: SvType.statNumber.copyWith(color: c.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        BookingCard(
          title: 'Confirmed Visit Details',
          child: BookingRows(<(String, String)>[
            ('Confirmed Date', longDate(v.date)),
            ('Arrival Time', v.time),
            if (r.learnerName case final String n) ("Learner's Name", n),
            ('Learning Offering', courseName(r.courseId)),
            ('Confirmed Branch', b?.name ?? v.branchId),
            if (b != null) ('Complete Branch Address', b.address),
          ]),
        ),
        if (b != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          SvPill(
            label: 'Open in Google Maps',
            icon: Icons.map_outlined,
            style: SvPillStyle.outlined,
            onPressed: () => ExternalLinks.open(
              context,
              Uri.parse(b.mapsUrl),
              failure: "Couldn't open Maps on this device.",
            ),
          ),
        ],
        if (pending != null) ...<Widget>[
          const SizedBox(height: SvSpace.s12),
          BookingNotice(
            title: pending.isCancel
                ? 'Cancellation Requested'
                : 'Reschedule Requested',
            message:
                'The academy is reviewing your request. This visit stays as '
                'shown until the academy confirms the change.',
          ),
        ],
        const SizedBox(height: SvSpace.s16),
        BookingCard(
          title: 'Before Your Visit',
          child: Column(
            children: <Widget>[
              for (final String t in const <String>[
                'Arrive at the confirmed branch.',
                'Keep the visit details handy.',
                'Contact the academy if you need clarification.',
              ])
                Padding(
                  padding: const EdgeInsets.only(top: SvSpace.s12),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 20,
                        color: c.gold700,
                      ),
                      const SizedBox(width: SvSpace.s8),
                      Expanded(
                        child: Text(
                          t,
                          style: SvType.body.copyWith(color: c.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingHelpCard(title: 'SaMaVeDa Music Academy'),
      ],
    );
  }
}

/// G48 — Manage Your Demo Visit: ask for a new time or a cancellation.
/// Either is a request; the confirmed visit stands until the academy acts.
class ManageVisitScreen extends StatefulWidget {
  const ManageVisitScreen({
    super.key,
    required this.request,
    required this.repository,
    required this.links,
  });

  final GuestRequest request;
  final JourneyRepository repository;
  final JourneyLinks links;

  static const String title = 'Manage Your Demo Visit';
  static const String rescheduleLabel = 'Submit Reschedule Request';
  static const String cancelLabel = 'Request Cancellation';

  static const List<String> cancelReasons = <String>[
    'Schedule changed',
    'Unable to travel to the branch',
    'Need more time before beginning',
    'Exploring another learning option',
    'Other reason',
  ];

  @override
  State<ManageVisitScreen> createState() => _ManageVisitScreenState();
}

class _ManageVisitScreenState extends State<ManageVisitScreen> {
  bool _cancel = false;
  late String? _branch = widget.request.visit?.branchId;
  String? _day;
  String? _time;
  String? _reasonChoice;
  final TextEditingController _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _ready =>
      _cancel || (_branch != null && _day != null && _time != null);

  Future<void> _submit() async {
    if (!_ready) {
      SvHaptics.medium();
      setState(() => _error = 'Choose a branch, day and time.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final String typed = _reason.text.trim();
    final String reason = _cancel
        ? <String>[?_reasonChoice, if (typed.isNotEmpty) typed].join('. ')
        : typed;
    try {
      await widget.repository.requestChange(
        reference: widget.request.reference,
        kind: _cancel ? 'cancel' : 'reschedule',
        branchId: _cancel ? null : _branch,
        day: _cancel ? null : _day,
        time: _cancel ? null : _time,
        reason: reason.isEmpty ? null : reason,
      );
      if (!mounted) return;
      SvHaptics.success();
      await Navigator.of(context).pushReplacement(
        guestRoute<void>(
          builder: (_) => ChangeSentScreen(
            request: widget.request,
            cancel: _cancel,
            branchId: _branch,
            day: _day,
            time: _time,
            reason: reason,
            links: widget.links,
          ),
        ),
      );
    } on JourneyException catch (e) {
      SvHaptics.medium();
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final SvMotion m = SvMotion.of(context);
    final GuestRequest r = widget.request;
    final ConfirmedVisit v = r.visit!;
    final BranchStitch? branch = BranchStitchContent.of(_branch ?? '');
    // (day code, "Sunday", time) from the branch's weekly timings.
    final List<(String, String, String)> slots = <(String, String, String)>[
      if (branch != null)
        for (final (String day, List<(String, String)> times)
            in branch.schedule)
          for (final (String time, _) in times)
            (
              day.substring(0, 3).toLowerCase(),
              '${day[0]}${day.substring(1).toLowerCase()}',
              time,
            ),
    ];
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      title: ManageVisitScreen.title,
      subtitle:
          'Need to make a change to your confirmed visit? Let us know and the '
          'academy team will help you with the next steps.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (_error case final String e)
            Padding(
              padding: const EdgeInsets.only(bottom: SvSpace.s8),
              child: Text(
                e,
                textAlign: TextAlign.center,
                style: SvType.caption.copyWith(color: c.errorAa),
              ),
            ),
          SvPill(
            label: _cancel
                ? ManageVisitScreen.cancelLabel
                : ManageVisitScreen.rescheduleLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            destructive: _cancel,
            busy: _busy,
            onPressed: _submit,
          ),
          SvTextAction(
            label: 'Keep My Confirmed Visit',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'Current Confirmed Visit',
          child: BookingRows(<(String, String)>[
            ('Date', '${longDate(v.date)} · ${v.time}'),
            if (r.learnerName case final String n) ('Learner name', n),
            ('Learning offering', courseName(r.courseId)),
            ('Confirmed branch', branchName(v.branchId)),
          ]),
        ),
        const BookingHeading('What Would You Like to Do?'),
        BookingOptionCard(
          title: 'Request a New Visit Time',
          body:
              'Something changed? Tell us when you would prefer to visit '
              'instead.',
          icon: Icons.edit_calendar_outlined,
          selected: !_cancel,
          onTap: () => setState(() => _cancel = false),
        ),
        const SizedBox(height: SvSpace.s8),
        BookingOptionCard(
          title: 'Request Cancellation',
          body:
              'Let the academy know that you no longer wish to attend this '
              'demo visit.',
          icon: Icons.event_busy_outlined,
          selected: _cancel,
          onTap: () => setState(() => _cancel = true),
        ),
        AnimatedSize(
          duration: m.medium,
          curve: SvMotion.emphasized,
          alignment: Alignment.topCenter,
          child: _cancel
              ? Column(
                  key: const ValueKey<String>('cancel'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const BookingHeading('Reason for Cancellation (Optional)'),
                    Wrap(
                      spacing: SvSpace.s8,
                      runSpacing: SvSpace.s8,
                      children: <Widget>[
                        for (final String reason
                            in ManageVisitScreen.cancelReasons)
                          SvChoice(
                            label: reason,
                            selected: _reasonChoice == reason,
                            onTap: () => setState(
                              () => _reasonChoice = _reasonChoice == reason
                                  ? null
                                  : reason,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: SvSpace.s12),
                    SvField(
                      label: "Anything else you'd like the academy to know?",
                      controller: _reason,
                      maxLines: 3,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(200),
                      ],
                    ),
                    const SizedBox(height: SvSpace.s12),
                    const BookingNotice(
                      title: 'Before You Continue',
                      message:
                          'Your cancellation request will be shared with the '
                          'academy. Your visit will only be treated as '
                          'cancelled once the academy confirms the change.',
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey<String>('move'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const BookingHeading(
                      'Preferred Branch *',
                      subtitle:
                          'Choose an alternative preference. The '
                          'academy will need to confirm the new visit details.',
                    ),
                    Wrap(
                      spacing: SvSpace.s8,
                      runSpacing: SvSpace.s8,
                      children: <Widget>[
                        for (final BranchStitch b in BranchStitchContent.all)
                          SvChoice(
                            label: b.name,
                            selected: _branch == b.id,
                            onTap: () => setState(() {
                              _branch = b.id;
                              _day = null;
                              _time = null;
                            }),
                          ),
                      ],
                    ),
                    const BookingHeading(
                      'Preferred Day and Time *',
                      subtitle:
                          'Preferred timing only — subject to academy '
                          'confirmation.',
                    ),
                    for (final (String day, String label, String time) in slots)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SvSpace.s8),
                        child: SvSlotOption(
                          time: '$label · $time',
                          selected: _day == day && _time == time,
                          onTap: () => setState(() {
                            _day = day;
                            _time = time;
                          }),
                        ),
                      ),
                    const SizedBox(height: SvSpace.s8),
                    SvField(
                      label: 'Reason for Change (Optional)',
                      controller: _reason,
                      maxLines: 3,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(200),
                      ],
                    ),
                    const SizedBox(height: SvSpace.s12),
                    const BookingNotice(
                      message:
                          'Your new preferred timing is a request only. Your '
                          'existing confirmed visit remains unchanged until '
                          'the academy confirms the change.',
                    ),
                  ],
                ),
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(
          title: 'Need Help with Your Visit?',
          body:
              'Our academy team can help you discuss changes to your demo '
              'visit.',
        ),
      ],
    );
  }
}

/// G48b — Reschedule or Cancellation Request Sent.
class ChangeSentScreen extends StatelessWidget {
  const ChangeSentScreen({
    super.key,
    required this.request,
    required this.cancel,
    required this.links,
    this.branchId,
    this.day,
    this.time,
    this.reason,
  });

  final GuestRequest request;
  final bool cancel;
  final JourneyLinks links;
  final String? branchId;
  final String? day;
  final String? time;
  final String? reason;

  static const String rescheduleTitle = 'Reschedule Request Sent';
  static const String cancelTitle = 'Cancellation Request Sent';

  @override
  Widget build(BuildContext context) {
    final GuestRequest r = request;
    final ConfirmedVisit v = r.visit!;
    final String current =
        '${longDate(v.date)} · ${v.time} · ${branchName(v.branchId)}';
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      leading: Center(
        child: SvIconTile(
          cancel ? Icons.event_busy_outlined : Icons.edit_calendar_outlined,
        ),
      ),
      title: cancel ? cancelTitle : rescheduleTitle,
      subtitle: cancel
          ? "We've let the academy know. Your visit is treated as cancelled "
                'once the academy confirms. You can request a new demo '
                "whenever you're ready."
          : 'The academy will review your preferred new time and confirm by '
                'phone or WhatsApp. Your current visit stays booked until then.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: 'View My Request',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SvTextAction(
            label: 'Back to Guest Home',
            onPressed: JourneyLinks.leave(context, links.home ?? () {}),
          ),
        ],
      ),
      children: <Widget>[
        BookingCard(
          title: 'What You Asked For',
          trailing: const SvChip(
            label: 'Waiting for academy',
            tone: SvChipTone.warning,
          ),
          child: BookingRows(<(String, String)>[
            ('Current visit', current),
            if (!cancel && day != null && time != null)
              (
                'Requested',
                '${weekdays.firstWhere((w) => w.$1 == day).$2} · $time · '
                    '${branchName(branchId)}',
              ),
            ('Learner', '${r.learnerName ?? '—'} · ${courseName(r.courseId)}'),
            if (reason case final String why when why.isNotEmpty)
              ('Reason', why),
          ]),
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingNotice(
          title: 'What happens next',
          message:
              '1. The academy reviews availability. 2. You get a confirmation '
              'call or message. 3. Your visit details update here.',
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(),
      ],
    );
  }
}

/// G49 — Visit Completed / Next Steps.
class VisitCompletedScreen extends StatelessWidget {
  const VisitCompletedScreen({
    super.key,
    required this.request,
    required this.links,
    this.repository,
  });

  final GuestRequest request;
  final JourneyLinks links;

  /// Sends the admission request (C07); null keeps admission closed.
  final JourneyRepository? repository;

  static const String title = 'Thank You for Visiting SaMaVeDa!';

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final GuestRequest r = request;
    final ConfirmedVisit? v = r.visit;
    final VoidCallback? courses = JourneyLinks.leave(context, links.courses);
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      leading: const Center(child: SvIconTile(Icons.music_note_rounded)),
      title: title,
      subtitle:
          'We hope you enjoyed exploring the world of Indian classical music '
          'with us.',
      bottom: SvPill(
        label: 'Request Another Demo',
        onPressed: links.onBookDemo,
      ),
      children: <Widget>[
        BookingCard(
          title: 'Your Demo Visit',
          child: BookingRows(<(String, String)>[
            if (r.learnerName case final String n) ('Learner name', n),
            ('Learning offering', courseName(r.courseId)),
            if (v != null) ...<(String, String)>[
              ('Branch visited', branchName(v.branchId)),
              ('Visit date', longDate(v.date)),
            ],
          ]),
        ),
        const SizedBox(height: SvSpace.s24),
        Text(
          'Every Musical Journey Begins with a First Step',
          style: SvType.h2.copyWith(color: c.primary),
        ),
        const SizedBox(height: SvSpace.s8),
        Text(
          "Whether you're discovering music for the first time or continuing "
          "a familiar practice, there's always something new to learn, "
          'listen to and experience.',
          style: SvType.body.copyWith(color: c.textSecondaryAa),
        ),
        const BookingHeading('Where Would You Like to Begin?'),
        for (final Course course in CourseCatalog.courses)
          Padding(
            padding: const EdgeInsets.only(bottom: SvSpace.s8),
            child: BookingOptionCard(
              title: course.name,
              body: DemoRequestScreen.offeringLines[course.id],
              selected: false,
              onTap: courses ?? () {},
            ),
          ),
        const BookingHeading('Explore Our Academy'),
        for (final (IconData icon, String label, VoidCallback? go)
            in <(IconData, String, VoidCallback?)>[
              (
                Icons.location_on_outlined,
                'Explore Our Branches',
                links.branches,
              ),
              (Icons.person_outline_rounded, 'Meet Our Gurus', links.gurus),
              (Icons.photo_library_outlined, 'Moments in Music', links.moments),
              (Icons.event_outlined, 'Music, Learning & Events', links.events),
            ])
          if (go != null)
            SvNavRow(
              iconData: icon,
              title: label,
              onTap: JourneyLinks.leave(context, go),
            ),
        const SizedBox(height: SvSpace.s16),
        BookingCard(
          title: 'Admission Progress',
          child: _AdmissionProgress(request: r),
        ),
        const SizedBox(height: SvSpace.s16),
        BookingCard(
          title: 'Ready to Keep Learning?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: SvSpace.s8),
              Text(
                r.admissionStatus != null
                    ? 'Admission: ${r.statusLabel}.'
                    : 'Your demo is complete. You can now ask the academy for '
                          'regular-class admission. No payment is required at '
                          'this stage.',
                style: SvType.caption.copyWith(color: c.textSecondaryAa),
              ),
              const SizedBox(height: SvSpace.s12),
              if (r.admissionStatus != null)
                SvPill(
                  label: 'View Admission Status',
                  style: SvPillStyle.outlined,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          AdmissionStatusScreen(request: r, links: links),
                    ),
                  ),
                )
              else if (repository case final JourneyRepository repo
                  when r.verified && v?.status == 'completed')
                SvPill(
                  label: 'Begin Admission Application',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdmissionRequestFlow(
                        request: r,
                        repository: repo,
                        links: links,
                      ),
                    ),
                  ),
                )
              else
                const SvPill(
                  label: 'Admission Not Yet Enabled',
                  style: SvPillStyle.outlined,
                  onPressed: null,
                ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(
          title: "We're Here to Help",
          body:
              'Have questions about learning options, branches or getting '
              'started? Our academy team can help.',
        ),
      ],
    );
  }
}

/// Stitch P01 "Admission Progress": the five steps from demo to app access,
/// ticked from the request's real status.
class _AdmissionProgress extends StatelessWidget {
  const _AdmissionProgress({required this.request});
  final GuestRequest request;

  @override
  Widget build(BuildContext context) {
    final String? a = request.admissionStatus;
    final bool demoDone = request.visit?.status == 'completed';
    final bool admitted = a == 'admitted';
    final String review = switch (a) {
      'applied' => 'Awaiting academy decision.',
      'follow_up' => 'The academy would like to talk to you first.',
      'admitted' => 'Completed.',
      'closed' => 'Closed by the academy.',
      _ => 'Starts when you ask for admission.',
    };
    return Column(
      children: <Widget>[
        SvChecklistItem(
          title: 'Free Demo Completed',
          done: demoDone,
          helper: demoDone ? 'Completed.' : 'After your demo visit.',
        ),
        SvChecklistItem(
          title: 'Academy Admission Review',
          done: admitted,
          helper: review,
        ),
        SvChecklistItem(
          title: 'Admission Approval',
          done: admitted,
          helper: admitted ? 'Approved.' : 'Pending.',
        ),
        const SvChecklistItem(
          title: 'First Payment',
          done: false,
          helper: 'Depends on learning mode.',
        ),
        const SvChecklistItem(
          title: 'Registration and App Access',
          done: false,
          helper: 'After payment verification.',
        ),
      ],
    );
  }
}
