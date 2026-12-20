import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../booking/domain/demo_request.dart';
import '../../booking/presentation/book_demo_screen.dart'
    show BookingOptionCard;
import '../../booking/presentation/widgets/booking_stitch.dart';
import '../../branches/data/branch_stitch.dart';
import '../../courses/data/course_catalog.dart';
import '../../courses/domain/course.dart';
import '../data/journey_repository.dart';
import '../domain/guest_request.dart';
import 'journey_screens.dart';

/// Stitch C01–C07: a family asks for regular classes after a completed demo.
/// One page per step; C05 (review preferences) is part of the C07 review.
/// Sending records a request for the academy's Admissions queue only:
/// nothing is confirmed, reserved or paid here.
class AdmissionRequestFlow extends StatefulWidget {
  const AdmissionRequestFlow({
    super.key,
    required this.request,
    required this.repository,
    required this.links,
  });

  final GuestRequest request;
  final JourneyRepository repository;
  final JourneyLinks links;

  @override
  State<AdmissionRequestFlow> createState() => _AdmissionRequestFlowState();
}

class _AdmissionRequestFlowState extends State<AdmissionRequestFlow> {
  late final GuestRequest r = widget.request;
  int _page = 0;
  late bool _india = true;
  late bool _online = r.mode == LearningMode.online;
  late String _course = r.courseId;
  late bool _child = r.bookingFor == BookingFor.myChild;
  late String? _branch = r.branchId;
  late final Set<String> _days = r.preferredDays.toSet();
  PreferredTime? _time;
  bool _agreed = false;
  bool _busy = false;
  String? _error;

  late final TextEditingController _first = TextEditingController(
    text: (r.learnerName ?? '').split(' ').first,
  );
  late final TextEditingController _last = TextEditingController(
    text: (r.learnerName ?? '').split(' ').skip(1).join(' '),
  );
  late final TextEditingController _age = TextEditingController(
    text: r.learnerAge?.toString() ?? '',
  );
  late final TextEditingController _guardian = TextEditingController(
    text: _child ? r.contactName ?? '' : '',
  );
  late final TextEditingController _email = TextEditingController(
    text: r.email ?? '',
  );
  final TextEditingController _note = TextEditingController();

  static final RegExp _name = RegExp(r"^[\p{L} .'-]{2,60}$", unicode: true);

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _first,
      _last,
      _age,
      _guardian,
      _email,
      _note,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String _t(TextEditingController c) => c.text.trim();

  /// What is missing on [page], or null when it can move on.
  String? _check(int page) => switch (page) {
    0 when !_india && !_online =>
      'Offline classes are only in Hyderabad. Switch to Online Learning to '
          'continue.',
    1 when !_name.hasMatch(_t(_first)) || !_name.hasMatch(_t(_last)) =>
      "Please enter the learner's first and last name (letters only).",
    1
        when (int.tryParse(_t(_age)) ?? 0) < 3 ||
            (int.tryParse(_t(_age)) ?? 0) > 99 =>
      'Enter a valid age (3 to 99).',
    1 when _child && !_name.hasMatch(_t(_guardian)) =>
      'Parent or guardian name is required when enrolling a child.',
    2 when !_online && _branch == null => 'Please select a branch.',
    3 when _days.isEmpty || _time == null =>
      'Choose at least one day and a time of day.',
    4
        when _t(_email).isNotEmpty &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_t(_email)) =>
      'Please enter a valid email address or leave this field blank.',
    5 when !_agreed => 'Please confirm you understand before submitting.',
    _ => null,
  };

  void _next() {
    final String? e = _check(_page);
    setState(() => _error = e);
    if (e == null && _page < 5) setState(() => _page++);
  }

  void _back() {
    if (_page == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _page--;
        _error = null;
      });
    }
  }

  void _edit(int page) => setState(() {
    _page = page;
    _error = null;
  });

  String get _learner => '${_t(_first)} ${_t(_last)}';

  Future<void> _submit() async {
    final String? e = _check(5);
    setState(() => _error = e);
    if (e != null) return;
    setState(() => _busy = true);
    try {
      await widget.repository.requestAdmission(
        r.reference,
        AdmissionAsk(
          courseId: _course,
          online: _online,
          branchId: _branch,
          preferredDays: <String>[
            for (final (String code, _) in weekdays)
              if (_days.contains(code)) code,
          ],
          preferredTime: _time!.name,
          learnerFirstName: _t(_first),
          learnerLastName: _t(_last),
          learnerAge: int.tryParse(_t(_age)),
          contactName: _child ? _t(_guardian) : _learner,
          email: _t(_email).isEmpty ? null : _t(_email),
          note: _t(_note).isEmpty ? null : _t(_note),
        ),
      );
      if (!mounted) return;
      SvHaptics.success();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AdmissionReceivedScreen(
            learner: _learner,
            course: courseName(_course),
            where: _online ? 'Online' : branchName(_branch),
            links: widget.links,
          ),
        ),
      );
    } on JourneyException catch (x) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error =
            'Unable to send your admission request right now. '
            '${x.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? e = _error;
    final List<Widget> body = switch (_page) {
      0 => _begin(),
      1 => _details(),
      2 => _location(),
      3 => _timing(),
      4 => _contact(),
      _ => _review(),
    };
    const List<(String, String, String?)> pages = <(String, String, String?)>[
      (
        'Your Musical Journey Continues',
        'Your demo was the first step. Now explore regular learning options '
            'at SaMaVeDa, whether you are in India or anywhere around the '
            'world.',
        'Admission Preferences',
      ),
      (
        "Let's Personalise Your Learning",
        'Tell us a little about the learner and the musical discipline they '
            'would like to explore.',
        'Learning Details',
      ),
      (
        "Choose Where You'll Learn",
        'Choose the SaMaVeDa branch that works best for you.',
        'Learning Location',
      ),
      (
        'When Would You Like to Learn?',
        'Choose the days and time of day that suit you. The academy will '
            'review your request before confirming your regular classes.',
        'Class Days & Time',
      ),
      (
        'Tell Us How to Reach You',
        'Share a few details so our academy team can review your request and '
            'contact you about the next steps.',
        null,
      ),
      (
        'Review Your Admission Request',
        'Please check your details before sending your request to SaMaVeDa '
            'Music Academy.',
        null,
      ),
    ];
    final (String title, String subtitle, String? label) = pages[_page];
    return BookingStitchPage(
      onBack: _back,
      step: label == null ? null : _page + 1,
      steps: 4,
      stepLabel: label,
      title: title,
      subtitle: subtitle,
      bottom: SvPill(
        label: _page == 5
            ? 'Submit Admission Request'
            : (_page == 4 ? 'Continue to Review' : 'Continue'),
        busy: _busy,
        onPressed: _busy ? null : (_page == 5 ? _submit : _next),
      ),
      children: <Widget>[
        ...body,
        if (e != null) ...<Widget>[
          const SizedBox(height: SvSpace.s16),
          Semantics(
            liveRegion: true,
            child: BookingNotice(message: e, warning: true),
          ),
        ],
      ],
    );
  }

  Widget _option(String title, String body, bool on, VoidCallback tap) =>
      Padding(
        padding: const EdgeInsets.only(bottom: SvSpace.s8),
        child: BookingOptionCard(
          title: title,
          body: body,
          selected: on,
          onTap: () => setState(tap),
        ),
      );

  // C01
  List<Widget> _begin() => <Widget>[
    const BookingNotice(
      message:
          'Regular-class admission begins after the academy records your '
          'demo visit as completed.',
    ),
    const BookingHeading(
      'Where are you based?',
      subtitle:
          'This helps us tailor time zones and contact options for your '
          'request.',
    ),
    _option('India', 'For learners based in India.', _india, () {
      _india = true;
    }),
    _option(
      'International',
      'For learners joining us from another country.',
      !_india,
      () => _india = false,
    ),
    const BookingHeading('How Would You Like to Learn?'),
    _option(
      'Online Learning',
      'Learn from the comfort of your home, wherever you are. Class '
          'invitation details will be shared after academy confirmation.',
      _online,
      () => _online = true,
    ),
    _option(
      'Offline Learning',
      'Learn in person at one of our five Hyderabad branches. Class '
          'availability depends on the branch, course and published schedule.',
      !_online,
      () => _online = false,
    ),
    if (!_india && !_online) ...<Widget>[
      const BookingNotice(
        warning: true,
        message:
            'Current offline locations are only in Hyderabad, India. If you '
            'are joining us from another country, you can switch to Online '
            'Learning to learn from anywhere.',
      ),
      SvTextAction(
        label: 'Switch to Online Learning',
        onPressed: () => setState(() {
          _online = true;
          _error = null;
        }),
      ),
    ],
  ];

  // C02
  List<Widget> _details() => <Widget>[
    const BookingHeading('What Would You Like to Learn?'),
    for (final Course c in CourseCatalog.courses)
      _option(
        c.name,
        switch (c.id) {
          'vocal' =>
            'Explore melody, voice and the beauty of Indian classical '
                'singing.',
          'violin' =>
            'Discover the expressive voice of the violin through musical '
                'practice.',
          _ =>
            'Explore melody, rhythm and musical foundations through keyboard.',
        },
        _course == c.id,
        () => _course = c.id,
      ),
    const BookingHeading('Who Is the Learner?'),
    _option('Myself', "I'm enrolling for my own learning.", !_child, () {
      _child = false;
    }),
    _option(
      'My Child',
      "I'm exploring music classes for my child.",
      _child,
      () => _child = true,
    ),
    const BookingHeading('Learner Details'),
    SvField(label: "Learner's First Name *", controller: _first),
    const SizedBox(height: SvSpace.s12),
    SvField(label: "Learner's Last Name *", controller: _last),
    const SizedBox(height: SvSpace.s12),
    SvField(
      label: 'Age *',
      controller: _age,
      keyboardType: TextInputType.number,
    ),
    if (_child) ...<Widget>[
      const SizedBox(height: SvSpace.s12),
      SvField(label: 'Parent / Guardian Full Name *', controller: _guardian),
    ],
  ];

  // C03
  List<Widget> _location() => _online
      ? <Widget>[
          BookingCard(
            title: 'Online Learning Arrangement',
            child: BookingRows(<(String, String)>[
              ('Selected course', courseName(_course)),
              ('Learner type', _child ? 'My Child' : 'Myself'),
              ('Country / region', _india ? 'India' : 'International'),
            ]),
          ),
          const SizedBox(height: SvSpace.s12),
          const BookingNotice(
            title: 'No Physical Branch Required',
            message:
                'Because you chose online learning, no branch selection is '
                'needed. Our academy team will review your preferred timing '
                'and share your class invitation link after confirmation.',
          ),
        ]
      : <Widget>[
          const BookingHeading(
            'Hyderabad Academy Branches',
            subtitle:
                'Select the Hyderabad academy location you would prefer to '
                'attend.',
          ),
          for (final BranchStitch b in BranchStitchContent.all)
            _option(b.name, b.address, _branch == b.id, () => _branch = b.id),
          const BookingNotice(
            message:
                'Class timings are published weekly schedules. Your preferred '
                'slot will be reviewed by the academy before admission is '
                'confirmed.',
          ),
        ];

  // C04
  List<Widget> _timing() => <Widget>[
    const BookingHeading('Preferred Days'),
    Wrap(
      spacing: SvSpace.s8,
      runSpacing: SvSpace.s8,
      children: <Widget>[
        for (final (String code, String label) in weekdays)
          SvChoice(
            label: label,
            selected: _days.contains(code),
            onTap: () => setState(
              () => _days.contains(code) ? _days.remove(code) : _days.add(code),
            ),
          ),
      ],
    ),
    const BookingHeading('Preferred Time of Day'),
    for (final PreferredTime p in PreferredTime.values)
      Padding(
        padding: const EdgeInsets.only(bottom: SvSpace.s8),
        child: SvSlotOption(
          time: p.label,
          meta: _india ? '${p.hours} IST' : '${p.hours} your time',
          selected: _time == p,
          onTap: () => setState(() => _time = p),
        ),
      ),
    const BookingNotice(
      message:
          'Your preferred days and time will be reviewed by the academy. Your '
          'regular class arrangement is not confirmed until the academy '
          'responds.',
    ),
  ];

  // C06
  List<Widget> _contact() => <Widget>[
    BookingCard(
      title: 'Contact Details',
      child: BookingRows(<(String, String)>[
        (
          _child ? 'Parent / guardian (primary contact)' : 'Contact person',
          _child ? _t(_guardian) : _learner,
        ),
        ('Mobile number', r.mobile ?? 'The number you verified'),
      ]),
    ),
    const SizedBox(height: SvSpace.s16),
    SvField(
      label: 'Email address (Optional)',
      controller: _email,
      keyboardType: TextInputType.emailAddress,
    ),
    const SizedBox(height: SvSpace.s12),
    SvField(
      label: "Anything you'd like the academy to know?",
      controller: _note,
      maxLines: 4,
    ),
    const SizedBox(height: SvSpace.s8),
    Text(
      'Your contact details will help SaMaVeDa coordinate your preferred '
      'branch and discuss the next steps.',
      style: SvType.caption.copyWith(
        color: SvColors.of(context).textSecondaryAa,
      ),
    ),
  ];

  // C07 (with C05)
  List<Widget> _review() => <Widget>[
    BookingCard(
      title: 'Learning Preferences',
      onEdit: () => _edit(1),
      child: BookingRows(<(String, String)>[
        ('Course', courseName(_course)),
        ('Learner type', _child ? 'My Child' : 'Myself'),
        ('Country / region', _india ? 'India' : 'International'),
        ('Learning mode', _online ? 'Online learning' : 'Offline learning'),
        if (!_online) ('Selected branch', branchName(_branch)),
      ]),
    ),
    const SizedBox(height: SvSpace.s12),
    BookingCard(
      title: 'Schedule Preferences',
      onEdit: () => _edit(3),
      child: BookingRows(<(String, String)>[
        (
          'Preferred days',
          <String>[
            for (final (String code, String label) in weekdays)
              if (_days.contains(code)) label,
          ].join(', '),
        ),
        ('Preferred time', _time?.label ?? 'Not selected'),
      ]),
    ),
    const SizedBox(height: SvSpace.s12),
    BookingCard(
      title: 'Learner Information',
      onEdit: () => _edit(1),
      child: BookingRows(<(String, String)>[
        ("Learner's full name", _learner),
        ('Age', _t(_age)),
        if (_child) ('Parent / guardian', _t(_guardian)),
      ]),
    ),
    const SizedBox(height: SvSpace.s12),
    BookingCard(
      title: 'Contact Information',
      onEdit: () => _edit(4),
      child: BookingRows(<(String, String)>[
        ('Mobile number', r.mobile ?? 'The number you verified'),
        ('Email address', _t(_email).isEmpty ? 'Not provided' : _t(_email)),
      ]),
    ),
    const SizedBox(height: SvSpace.s12),
    const BookingNotice(
      title: 'Before You Submit',
      message:
          'Submitting this request does not confirm admission, reserve a '
          'class or guarantee the selected days and time. No payment is '
          'required at this stage.',
    ),
    const SizedBox(height: SvSpace.s12),
    SvChecklistItem(
      title:
          'I understand that this is an admission request and does not '
          'confirm admission, reserve a class or guarantee the selected days '
          'and time. SaMaVeDa Music Academy will review my completed demo '
          'and admission preferences and contact me about the next steps.',
      done: _agreed,
      onTap: () => setState(() => _agreed = !_agreed),
    ),
  ];
}

/// Stitch C08: the request reached the academy.
class AdmissionReceivedScreen extends StatelessWidget {
  const AdmissionReceivedScreen({
    super.key,
    required this.learner,
    required this.course,
    required this.where,
    required this.links,
  });

  final String learner;
  final String course;
  final String where;
  final JourneyLinks links;

  @override
  Widget build(BuildContext context) => BookingStitchPage(
    onBack: () => Navigator.of(context).maybePop(),
    leading: const Center(child: SvIconTile(Icons.check_circle_outline)),
    title: 'Your Admission Request Has Been Received',
    subtitle:
        'Thank you for taking the next step with SaMaVeDa Music Academy. Your '
        'learning preferences and details have been submitted for academy '
        'review.',
    bottom: SvPill(
      label: 'Back to My Journey',
      onPressed: () => Navigator.of(context).maybePop(),
    ),
    children: <Widget>[
      BookingCard(
        title: 'Request Summary',
        child: BookingRows(<(String, String)>[
          ('Learner', learner),
          ('Course', course),
          ('Learning at', where),
        ]),
      ),
      const SizedBox(height: SvSpace.s16),
      const _Steps(current: 1),
      const SizedBox(height: SvSpace.s12),
      const BookingNotice(
        message:
            'No payment is required at this stage. If your admission is '
            'approved, the academy will guide you through the first-payment '
            'process.',
      ),
      const SizedBox(height: SvSpace.s16),
      const BookingHelpCard(title: 'Contact the Academy'),
    ],
  );
}

/// The four admission stages (Stitch C08/C09).
class _Steps extends StatelessWidget {
  const _Steps({required this.current});

  /// 1 = received, 2 = under review.
  final int current;

  @override
  Widget build(BuildContext context) {
    const List<(String, String)> steps = <(String, String)>[
      (
        'Request Received',
        'Your admission preferences and learner details have reached '
            'SaMaVeDa.',
      ),
      (
        'Academy Review',
        'The academy will review your completed demo and requested learning '
            'arrangement.',
      ),
      (
        'Admission Decision',
        'The academy will contact you to communicate the admission decision '
            'and next steps.',
      ),
      (
        'First Payment & Registration',
        'If admission is approved, the academy will explain the first-payment '
            'process and complete your registration.',
      ),
    ];
    return BookingCard(
      title: 'What Happens Next?',
      child: Column(
        children: <Widget>[
          for (int i = 0; i < steps.length; i++)
            SvChecklistItem(
              title: '${i + 1}. ${steps[i].$1}',
              helper: i < current
                  ? '${steps[i].$2} Completed.'
                  : (i == current
                        ? '${steps[i].$2} Current stage.'
                        : steps[i].$2),
              done: i < current,
            ),
        ],
      ),
    );
  }
}

/// Stitch C09–C12: where the admission stands, from the academy's record.
class AdmissionStatusScreen extends StatelessWidget {
  const AdmissionStatusScreen({
    super.key,
    required this.request,
    required this.links,
  });

  final GuestRequest request;
  final JourneyLinks links;

  @override
  Widget build(BuildContext context) {
    final GuestRequest r = request;
    final Widget summary = BookingCard(
      title: 'Learner Summary',
      child: BookingRows(<(String, String)>[
        if (r.learnerName case final String n) ('Learner', n),
        ('Course', courseName(r.courseId)),
        ('Learning at', branchName(r.branchId)),
      ]),
    );
    final String? note = r.admissionNote;
    final (
      IconData icon,
      String title,
      String subtitle,
      List<Widget> body,
    ) = switch (r.admissionStatus) {
      'admitted' => (
        Icons.celebration_outlined,
        'Your Admission Is Approved!',
        'Congratulations! SaMaVeDa Music Academy has reviewed your free '
            'demo and approved your admission.',
        _approved(context, r),
      ),
      'follow_up' => (
        Icons.forum_outlined,
        "Let's Discuss Your Learning Journey",
        'Our academy team would like to clarify a few details before '
            'completing your admission review.',
        <Widget>[
          BookingNotice(
            title: 'Your Admission Review Needs a Follow-up',
            message:
                note ??
                'The academy needs to discuss your learning preferences '
                    'or review additional information before making an '
                    'admission decision.',
            warning: true,
          ),
          const SizedBox(height: SvSpace.s12),
          const BookingNotice(
            title: 'What You Can Do Next',
            message:
                '1. Contact the academy. 2. Discuss the requested '
                'clarification. 3. Allow the academy to complete the '
                'review. 4. Wait for the updated admission decision.',
          ),
        ],
      ),
      'closed' => (
        Icons.info_outline_rounded,
        'Your Admission Request Could Not Proceed',
        'Thank you for your interest in SaMaVeDa Music Academy and for '
            'taking the time to complete your demo. After reviewing your '
            'request, the academy is unable to proceed with admission at '
            'this time.',
        <Widget>[
          if (note != null) ...<Widget>[
            BookingNotice(title: 'From the academy', message: note),
            const SizedBox(height: SvSpace.s12),
          ],
          const BookingNotice(
            title: 'Need More Information?',
            message:
                'Please contact the academy team if you would like to '
                'understand the decision or discuss whether another '
                'learning arrangement may be suitable.',
          ),
        ],
      ),
      _ => (
        Icons.hourglass_top_outlined,
        'Your Admission Is Under Review',
        'Thank you for completing your free demo. Our academy team is '
            'reviewing your learning preferences and will contact you '
            'about the next steps.',
        const <Widget>[_Steps(current: 2)],
      ),
    };
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      leading: Center(child: SvIconTile(icon)),
      title: title,
      subtitle: subtitle,
      bottom: SvPill(
        label: 'Back to My Journey',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      children: <Widget>[
        summary,
        const SizedBox(height: SvSpace.s16),
        ...body,
        if (r.admissionStatus == 'closed')
          if (JourneyLinks.leave(context, links.courses)
              case final VoidCallback go)
            SvTextAction(label: 'Explore Courses', onPressed: go),
        const SizedBox(height: SvSpace.s16),
        const BookingHelpCard(title: 'Contact the Academy'),
      ],
    );
  }

  /// C10 with P04 (pay at the branch) or P03 (online: WhatsApp help), then
  /// P13: how sign-in works once the academy has set up the account.
  List<Widget> _approved(BuildContext context, GuestRequest r) {
    final SvColors c = SvColors.of(context);
    final String? id = r.branchId;
    final BranchStitch? b = id == null ? null : BranchStitchContent.of(id);
    Text body(String t) =>
        Text(t, style: SvType.body.copyWith(color: c.textSecondaryAa));
    return <Widget>[
      if (b != null) ...<Widget>[
        BookingCard(
          title: 'Complete Your First Payment at the Academy',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BookingRows(<(String, String)>[
                ('Selected branch', b.name),
                ('Branch address', b.address),
                ('Academy phone', AcademyChannels.phone),
              ]),
              const SizedBox(height: SvSpace.s8),
              SvTextAction(
                label: 'Open in Google Maps',
                onPressed: () => ExternalLinks.open(
                  context,
                  Uri.parse(b.mapsUrl),
                  failure: "Couldn't open Maps on this phone.",
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          title: 'How In-Person Payment Works',
          message:
              '1. Visit your selected branch. 2. Meet the academy team. '
              '3. Complete your first payment directly with the academy. '
              '4. The academy records your payment and gives you a receipt. '
              '5. Registration is completed and your app access is set up.',
        ),
      ] else ...<Widget>[
        BookingCard(
          title: 'Complete Your First Payment Online',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              body(
                'Your first-payment instructions will be shared by the '
                'SaMaVeDa team through WhatsApp. You do not need to visit '
                'the academy.',
              ),
              const SizedBox(height: SvSpace.s12),
              SvPill(
                label: 'Chat With Our Academy Team',
                icon: Icons.chat_outlined,
                onPressed: () => ExternalLinks.open(
                  context,
                  AcademyChannels.whatsApp(
                    'Hello SaMaVeDa team, my admission (${r.reference}) is '
                    'approved. Please share the first-payment instructions.',
                  ),
                  failure:
                      "We couldn't open WhatsApp right now. You can call the "
                      'academy instead.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        const BookingNotice(
          message:
              '1. Contact the academy. 2. Receive official payment '
              'instructions. 3. Complete the payment remotely. 4. Share the '
              'payment reference. 5. Wait for academy verification.',
        ),
      ],
      const SizedBox(height: SvSpace.s12),
      BookingCard(
        title: 'When Your Account Is Ready',
        child: body(
          'Once your first payment is verified, the academy completes your '
          'registration. Then sign in with your registered mobile number and '
          'the one-time code we send by SMS. Both parents can sign in with '
          'the same number on their own phones. Learners 18 or older manage '
          'their own classes and fees from the Student app.',
        ),
      ),
    ];
  }
}
