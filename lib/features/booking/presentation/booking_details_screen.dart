import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_port.dart';
import '../../../core/theme/guest_theme.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/form_page.dart';
import '../../branches/domain/branch.dart';
import '../../courses/domain/course.dart';
import '../data/demo_request_repository.dart';
import '../domain/contact_validation.dart';
import '../domain/demo_request.dart';
import 'booking_review_screen.dart';
import 'widgets/booking_ui.dart';

/// Step 2 — Your Details. Not in Figma (its flow has no contact step); built
/// from the booking design language. Collects only what a call-back needs:
/// who the class is for, a contact name, the child's first name when a
/// parent books, and a mobile number.
class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({
    super.key,
    required this.course,
    required this.branch,
    this.preferredDate,
    this.preferredTime,
    required this.repository,
    this.draft,
    this.onDraft,
  });

  /// Contact details typed earlier in this booking, restored when the guest
  /// goes back to change the course or schedule.
  final DemoRequest? draft;
  final ValueChanged<DemoRequest>? onDraft;

  final Course course;
  final Branch branch;
  final DateTime? preferredDate;
  final PreferredTime? preferredTime;
  final DemoRequestRepository repository;

  static const String title = 'Your Details';

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _contact = TextEditingController(
    text: widget.draft?.contactName,
  );
  late final TextEditingController _learner = TextEditingController(
    text: widget.draft?.learnerFirstName,
  );
  late final TextEditingController _mobile = TextEditingController(
    text: widget.draft?.mobile,
  );
  late BookingFor _for = widget.draft?.bookingFor ?? BookingFor.myself;
  bool _triedSubmit = false;

  @override
  void dispose() {
    _contact.dispose();
    _learner.dispose();
    _mobile.dispose();
    super.dispose();
  }

  void _continue() {
    setState(() => _triedSubmit = true);
    if (!_form.currentState!.validate()) return;
    unawaited(Sound.cue(SoundCue.step2));
    final bool child = _for == BookingFor.myChild;
    final DemoRequest request = DemoRequest(
      courseId: widget.course.id,
      branchId: widget.branch.id,
      preferredDate: widget.preferredDate,
      preferredTime: widget.preferredTime,
      bookingFor: _for,
      contactName: _contact.text.trim(),
      learnerFirstName: child ? _learner.text.trim() : null,
      mobile: ContactValidation.normaliseMobile(_mobile.text)!,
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

  InputDecoration _decoration(String label, {String? hint}) =>
      brandInputDecoration(context, label, hint: hint);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool child = _for == BookingFor.myChild;
    return BookingPage(
      step: 3,
      title: BookingDetailsScreen.title,
      subtitle: 'So the academy can contact you about your free demo class.',
      ctaLabel: 'Review Request',
      onCta: _continue,
      children: <Widget>[
        const BookingSection('Who is the class for?'),
        SegmentedButton<BookingFor>(
          segments: const <ButtonSegment<BookingFor>>[
            ButtonSegment<BookingFor>(
              value: BookingFor.myself,
              label: Text('Myself'),
            ),
            ButtonSegment<BookingFor>(
              value: BookingFor.myChild,
              label: Text('My child'),
            ),
          ],
          selected: <BookingFor>{_for},
          showSelectedIcon: false,
          onSelectionChanged: (Set<BookingFor> s) =>
              setState(() => _for = s.single),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: scheme.primary,
            selectedForegroundColor: scheme.onPrimary,
            foregroundColor: scheme.primary,
            backgroundColor: scheme.surfaceContainer,
            side: BorderSide(color: scheme.surfaceContainer),
            minimumSize: const Size.fromHeight(48),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        const BookingSection('Contact details'),
        Form(
          key: _form,
          autovalidateMode: _triedSubmit
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  controller: _contact,
                  decoration: _decoration(
                    child ? 'Parent or guardian name' : 'Your name',
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  validator: (String? v) => ContactValidation.name(
                    v,
                    field: child ? 'the parent or guardian name' : 'your name',
                  ),
                ),
                if (child) ...<Widget>[
                  const SizedBox(height: AppSpace.l),
                  TextFormField(
                    controller: _learner,
                    decoration: _decoration("Child's first name"),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (String? v) => ContactValidation.name(
                      v,
                      field: "your child's first name",
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.l),
                TextFormField(
                  controller: _mobile,
                  decoration: _decoration(
                    'Mobile number',
                    hint: '10-digit mobile number',
                  ).copyWith(prefixText: '+91 '),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[
                    AutofillHints.telephoneNumberNational,
                  ],
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9 +-]')),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: ContactValidation.mobile,
                  onFieldSubmitted: (_) => _continue(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.l),
        Text(
          'Only a contact name and mobile number are needed'
          '${child ? ", plus your child's first name" : ''}.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
