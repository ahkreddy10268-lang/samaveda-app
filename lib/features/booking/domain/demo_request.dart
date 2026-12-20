import 'package:flutter/foundation.dart';

/// Who the free demo class is for (Stitch G35).
enum BookingFor {
  myself('Myself'),
  myChild('My Child'),
  someoneElse('Someone Else');

  const BookingFor(this.label);
  final String label;
}

/// How the learner would like to learn (Stitch G35/G35b).
enum LearningMode {
  inPerson('In-Person at Branch'),
  online('Online Live Classes');

  const LearningMode(this.label);
  final String label;
}

/// A preferred part of the day for online learners. Not a slot: the
/// academy confirms the time.
enum PreferredTime {
  morning('Morning', '7–11 AM', 7, 11),
  afternoon('Afternoon', '12–4 PM', 12, 16),
  evening('Evening', '5–9 PM', 17, 21);

  const PreferredTime(this.label, this.hours, this.from, this.to);
  final String label;
  final String hours;

  /// The range in the learner's local hours (24 h clock).
  final int from;
  final int to;
}

/// Prior music experience (Stitch G36b).
enum Experience {
  beginner('Complete beginner'),
  someLessons('Some lessons before'),
  twoPlusYears('Learned for 2+ years');

  const Experience(this.label);
  final String label;
}

/// Weekday codes the server accepts, with their labels.
const List<(String, String)> weekdays = <(String, String)>[
  ('mon', 'Mon'),
  ('tue', 'Tue'),
  ('wed', 'Wed'),
  ('thu', 'Thu'),
  ('fri', 'Fri'),
  ('sat', 'Sat'),
  ('sun', 'Sun'),
];

/// A guest's free demo class request (Stitch G35–G37). Holds what the
/// academy needs to respond: the offering, where or how to learn, the
/// learner and a contact. Day and time are a preference, not a booking;
/// nothing is scheduled until the academy confirms.
@immutable
class DemoRequest {
  const DemoRequest({
    required this.courseId,
    required this.mode,
    required this.bookingFor,
    required this.contactName,
    required this.mobile,
    this.branchId,
    this.dialCode = '+91',
    this.learnerFirstName,
    this.learnerAge,
    this.email,
    this.message,
    this.experience,
    this.country,
    this.timeZone,
    this.preferredDays = const <String>[],
    this.preferredSlot,
    this.preferredTime,
  });

  final String courseId;
  final LearningMode mode;

  /// Null for online learners.
  final String? branchId;
  final BookingFor bookingFor;

  /// The person submitting: the learner when booking for themselves,
  /// otherwise the parent, guardian or other contact.
  final String contactName;

  /// Digits only; 10 digits for India (+91).
  final String mobile;
  final String dialCode;

  /// The learner's name when booking for someone else. The server field
  /// keeps its original name.
  final String? learnerFirstName;
  final int? learnerAge;
  final String? email;
  final String? message;
  final Experience? experience;
  final String? country;
  final String? timeZone;

  /// Weekday codes from [weekdays].
  final List<String> preferredDays;

  /// A time from the branch's weekly timetable, e.g. "3:00 PM".
  final String? preferredSlot;
  final PreferredTime? preferredTime;

  /// These choices with the details from step 2.
  DemoRequest withContact({
    required String contactName,
    required String mobile,
    required String dialCode,
    String? learnerFirstName,
    int? learnerAge,
    String? email,
    String? message,
    Experience? experience,
  }) => DemoRequest(
    courseId: courseId,
    mode: mode,
    bookingFor: bookingFor,
    branchId: branchId,
    country: country,
    timeZone: timeZone,
    preferredDays: preferredDays,
    preferredSlot: preferredSlot,
    preferredTime: preferredTime,
    contactName: contactName,
    mobile: mobile,
    dialCode: dialCode,
    learnerFirstName: learnerFirstName,
    learnerAge: learnerAge,
    email: email,
    message: message,
    experience: experience,
  );

  String get learnerName =>
      bookingFor == BookingFor.myself ? contactName : learnerFirstName ?? '';

  Map<String, Object?> toJson() => <String, Object?>{
    'courseId': courseId,
    'mode': mode.name,
    'branchId': branchId,
    'bookingFor': bookingFor.name,
    'contactName': contactName,
    'dialCode': dialCode,
    'mobile': mobile,
    'learnerFirstName': learnerFirstName,
    'learnerAge': ?learnerAge,
    'email': ?email,
    'message': ?message,
    'experience': ?experience?.name,
    'country': ?country,
    'timeZone': ?timeZone,
    if (preferredDays.isNotEmpty) 'preferredDays': preferredDays,
    'preferredSlot': ?preferredSlot,
    'preferredTime': ?preferredTime?.name,
  };
}

/// Outcome of sending a [DemoRequest]. Only [DemoRequestSubmitted] may be
/// shown to the guest as "sent".
sealed class SubmissionResult {
  const SubmissionResult();
}

/// The backend durably stored the request and returned its reference.
class DemoRequestSubmitted extends SubmissionResult {
  const DemoRequestSubmitted(this.reference);
  final String reference;
}

/// No backend is connected: nothing was sent or stored.
class DemoRequestNotConnected extends SubmissionResult {
  const DemoRequestNotConnected();
}

/// The backend could not be reached (no connection): nothing was sent.
class DemoRequestUnreachable extends SubmissionResult {
  const DemoRequestUnreachable();
}

/// The backend was reached but did not store the request. [unclear] when
/// the call timed out, so it may or may not have arrived.
class DemoRequestFailed extends SubmissionResult {
  const DemoRequestFailed({this.unclear = false});
  final bool unclear;
}
