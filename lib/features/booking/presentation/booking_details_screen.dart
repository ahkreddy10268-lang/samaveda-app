import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';
import '../../../design_system/design_system.dart';
import '../data/demo_request_repository.dart';
import '../domain/contact_validation.dart';
import '../domain/demo_request.dart';
import 'booking_review_screen.dart';
import 'widgets/booking_stitch.dart';

/// Step 2 — Your Details (Google Stitch G36; G36b when the guest books for
/// themselves). The learner, a contact the academy can reach, an optional
/// email and message. Errors show after the first Continue.
class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({
    super.key,
    required this.choices,
    required this.repository,
    this.draft,
    this.onDraft,
  });

  /// Step 1 choices; contact fields are empty.
  final DemoRequest choices;
  final DemoRequestRepository repository;

  /// Details typed earlier in this booking, restored on return.
  final DemoRequest? draft;
  final ValueChanged<DemoRequest>? onDraft;

  static const String title = 'Your Details';
  static const String continueLabel = 'Continue to Review';

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late final DemoRequest? _d = widget.draft;
  late final TextEditingController _contact = TextEditingController(
    text: _d?.contactName,
  );
  late final TextEditingController _learner = TextEditingController(
    text: _d?.learnerFirstName,
  );
  late final TextEditingController _age = TextEditingController(
    text: _d?.learnerAge?.toString(),
  );
  late final TextEditingController _mobile = TextEditingController(
    text: _d?.mobile,
  );
  late final TextEditingController _email = TextEditingController(
    text: _d?.email,
  );
  late final TextEditingController _message = TextEditingController(
    text: _d?.message,
  );
  late String _dial = _d?.dialCode ?? '+91';
  late Experience? _experience = _d?.experience;
  bool _tried = false;

  bool get _self => widget.choices.bookingFor == BookingFor.myself;

  String get _contactLabel => switch (widget.choices.bookingFor) {
    BookingFor.myself => 'Full Name',
    BookingFor.myChild => 'Parent / Guardian Name',
    BookingFor.someoneElse => 'Your Name',
  };

  Map<String, String?> get _errors => <String, String?>{
    'contact': ContactValidation.name(
      _contact.text,
      field: _self ? 'your full name' : 'a name',
    ),
    if (!_self)
      'learner': ContactValidation.name(
        _learner.text,
        field: "the learner's full name",
      ),
    'age': ContactValidation.age(_age.text),
    'mobile': ContactValidation.mobile(_mobile.text, dialCode: _dial),
    'email': ContactValidation.email(_email.text),
  };

  String? _error(String key) => _tried ? _errors[key] : null;

  @override
  void dispose() {
    for (final TextEditingController t in <TextEditingController>[
      _contact,
      _learner,
      _age,
      _mobile,
      _email,
      _message,
    ]) {
      t.dispose();
    }
    super.dispose();
  }

  void _continue() {
    setState(() => _tried = true);
    if (_errors.values.any((String? e) => e != null)) {
      SvHaptics.medium();
      return;
    }
    SvHaptics.light();
    unawaited(Sound.cue(SoundCue.step2));
    String? optional(TextEditingController t) =>
        t.text.trim().isEmpty ? null : t.text.trim();
    final DemoRequest request = widget.choices.withContact(
      contactName: _contact.text.trim(),
      mobile: ContactValidation.normaliseMobile(_mobile.text, dialCode: _dial)!,
      dialCode: _dial,
      learnerFirstName: _self ? null : _learner.text.trim(),
      learnerAge: int.parse(_age.text.trim()),
      email: optional(_email),
      message: optional(_message),
      experience: _self ? _experience : null,
    );
    widget.onDraft?.call(request);
    Navigator.of(context).push(
      guestRoute<void>(
        builder: (_) => BookingReviewScreen(
          request: request,
          repository: widget.repository,
        ),
      ),
    );
  }

  void _changed(String _) {
    if (_tried) setState(() {});
  }

  SvField _field(
    String key,
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    Iterable<String>? autofill,
    String? helper,
  }) => SvField(
    label: label,
    controller: controller,
    error: _error(key),
    helper: helper,
    keyboardType: keyboard,
    inputFormatters: formatters,
    autofillHints: autofill,
    textInputAction: TextInputAction.next,
    onChanged: _changed,
  );

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    final List<TextInputFormatter> digits = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];
    final Widget age = _field(
      'age',
      _self ? 'Age *' : "Learner's Age *",
      _age,
      keyboard: TextInputType.number,
      formatters: <TextInputFormatter>[
        ...digits,
        LengthLimitingTextInputFormatter(2),
      ],
      helper: _self
          ? 'Learners 18 and above manage their own classes and fees'
          : null,
    );
    final Widget contact = _field(
      'contact',
      '$_contactLabel *',
      _contact,
      autofill: const <String>[AutofillHints.name],
    );
    return BookingStitchPage(
      onBack: () => Navigator.of(context).maybePop(),
      step: 2,
      stepLabel: 'Your Details',
      title: BookingDetailsScreen.title,
      subtitle: _self
          ? null
          : 'Tell us a little about the learner so our academy team can '
                'follow up on your demo request.',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SvPill(
            label: BookingDetailsScreen.continueLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _continue,
          ),
          SvTextAction(
            label: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      children: <Widget>[
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_self) ...<Widget>[
                const BookingNotice(
                  icon: Icons.person_outline_rounded,
                  message:
                      "You're booking this demo for yourself. We'll use these "
                      'details for both the learner and the contact.',
                ),
                const BookingHeading('About You'),
                contact,
                const SizedBox(height: SvSpace.s12),
                age,
              ] else ...<Widget>[
                const BookingHeading('About the Learner'),
                _field('learner', "Learner's Full Name *", _learner),
                const SizedBox(height: SvSpace.s12),
                age,
                const BookingHeading(
                  'How Can We Reach You?',
                  subtitle:
                      'Contact details for the parent or guardian submitting '
                      'this request.',
                ),
                contact,
              ],
              const SizedBox(height: SvSpace.s12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: SvSelectField<String>(
                      label: 'Code',
                      options: bookingDialCodes,
                      value: _dial,
                      onChanged: (String v) => setState(() => _dial = v),
                    ),
                  ),
                  const SizedBox(width: SvSpace.s8),
                  Expanded(
                    flex: 3,
                    child: _field(
                      'mobile',
                      'Mobile Number *',
                      _mobile,
                      keyboard: TextInputType.phone,
                      formatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 -]')),
                        LengthLimitingTextInputFormatter(16),
                      ],
                      autofill: const <String>[
                        AutofillHints.telephoneNumberNational,
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SvSpace.s12),
              _field(
                'email',
                'Email Address (Optional)',
                _email,
                keyboard: TextInputType.emailAddress,
                autofill: const <String>[AutofillHints.email],
              ),
            ],
          ),
        ),
        if (_self) ...<Widget>[
          const BookingHeading('Any Music Experience?'),
          Wrap(
            spacing: SvSpace.s8,
            runSpacing: SvSpace.s8,
            children: <Widget>[
              for (final Experience e in Experience.values)
                SvChoice(
                  label: e.label,
                  selected: _experience == e,
                  onTap: () {
                    SvHaptics.select();
                    setState(() => _experience = _experience == e ? null : e);
                  },
                ),
            ],
          ),
        ],
        const BookingHeading("Anything You'd Like Us to Know?"),
        SvField(
          label: 'Message (Optional)',
          controller: _message,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(500),
          ],
        ),
        const SizedBox(height: SvSpace.s24),
        BookingCard(
          title: 'Selected Preferences',
          onEdit: () => Navigator.of(context).maybePop(),
          child: BookingRows(choiceRows(widget.choices)),
        ),
        const SizedBox(height: SvSpace.s16),
        Text(
          'Your contact details will be used by the academy to respond to '
          'your demo request.',
          style: SvType.caption.copyWith(color: c.textSecondaryAa),
        ),
      ],
    );
  }
}
