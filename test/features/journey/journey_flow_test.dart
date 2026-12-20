import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/guest/screens/my_journey_screen.dart';
import 'package:hemanthreddy/features/journey/data/journey_repository.dart';
import 'package:hemanthreddy/features/journey/domain/guest_request.dart';
import 'package:hemanthreddy/features/journey/presentation/journey_screens.dart';
import 'package:hemanthreddy/features/journey/presentation/lookup_screens.dart';
import 'package:hemanthreddy/features/journey/presentation/admission_screens.dart';
import 'package:hemanthreddy/features/journey/presentation/visit_screens.dart';
import 'package:material_ui/material_ui.dart';

/// Test double for the guest lookup backend.
class FakeJourney implements JourneyRepository {
  FakeJourney({this.requests = const <GuestRequest>[], this.live = true});

  final List<GuestRequest> requests;
  final bool live;
  final List<Map<String, String?>> changes = <Map<String, String?>>[];
  final List<Map<String, Object?>> admissions = <Map<String, Object?>>[];
  @override
  Future<void> requestAdmission(String reference, AdmissionAsk ask) async =>
      admissions.add(<String, Object?>{
        ...ask.toJson(),
        'reference': reference,
      });
  String? sentTo;

  @override
  bool get isLive => live;
  @override
  bool verified = false;

  @override
  Future<String> sendCode(String e164) async {
    sentTo = e164;
    return 'vid';
  }

  @override
  Future<void> verifyCode(String verificationId, String code) async {
    if (code != '123456') {
      throw const JourneyException(JourneyFailure.incorrectCode);
    }
    verified = true;
  }

  @override
  Future<List<GuestRequest>> myRequests() async => requests;

  @override
  Future<void> requestChange({
    required String reference,
    required String kind,
    String? branchId,
    String? day,
    String? time,
    String? reason,
  }) async => changes.add(<String, String?>{
    'reference': reference,
    'kind': kind,
    'branchId': branchId,
    'day': day,
    'time': time,
    'reason': reason,
  });
}

GuestRequest confirmed({String status = 'confirmed', String? admission}) =>
    GuestRequest.fromJson(<String, Object?>{
      'reference': 'SMV-ABC234',
      'courseId': 'violin',
      'branchId': 'miyapur',
      'bookingFor': 'myChild',
      'contactName': 'Ravi',
      'learnerFirstName': 'Asha',
      'learnerAge': 9,
      'mobile': '9800000120',
      'preferredDays': <String>['sun'],
      'preferredSlot': '4:30 PM',
      'visit': <String, Object?>{
        'date': '2026-12-20',
        'time': '4:30 PM',
        'branchId': 'miyapur',
        'status': status,
      },
      'admissionStatus': admission,
    });

Widget journeyApp(Widget home) => MaterialApp(
  theme: AppTheme.light(),
  home: Scaffold(body: home),
);

Future<void> tapText(WidgetTester tester, String text) async {
  final Finder f = find.text(text);
  await tester.scrollUntilVisible(
    f,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  const JourneyLinks links = JourneyLinks(bookDemo: _noop);
  tearDown(() => JourneySession.verified.value = null);

  testWidgets('lookup: wrong code explains, right code shows status', (
    tester,
  ) async {
    final FakeJourney repo = FakeJourney(requests: <GuestRequest>[confirmed()]);
    await tester.pumpWidget(
      journeyApp(FindRequestScreen(repository: repo, links: links)),
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Registered Mobile Number *'),
      '9800000120',
    );
    await tapText(tester, FindRequestScreen.findLabel);
    expect(repo.sentTo, '+919800000120');

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter the 6-digit code'),
      '000000',
    );
    await tapText(tester, VerifyRequestScreen.verifyLabel);
    expect(
      find.text(const JourneyException(JourneyFailure.incorrectCode).message),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Enter the 6-digit code'),
      '123456',
    );
    await tapText(tester, VerifyRequestScreen.verifyLabel);
    expect(find.text(RequestStatusScreen.title), findsOneWidget);
    expect(JourneySession.verified.value, hasLength(1));
  });

  testWidgets('lookup: no request for that number is said plainly', (
    tester,
  ) async {
    final FakeJourney repo = FakeJourney();
    await tester.pumpWidget(
      journeyApp(FindRequestScreen(repository: repo, links: links)),
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Registered Mobile Number *'),
      '9800000120',
    );
    await tapText(tester, FindRequestScreen.findLabel);
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter the 6-digit code'),
      '123456',
    );
    await tapText(tester, VerifyRequestScreen.verifyLabel);
    expect(find.text(VerifyRequestScreen.noneFound), findsOneWidget);
  });

  testWidgets('lookup is disabled, not faked, without a backend', (
    tester,
  ) async {
    await tester.pumpWidget(
      journeyApp(
        FindRequestScreen(repository: FakeJourney(live: false), links: links),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(RequestStatusScreen.title), findsNothing);
  });

  testWidgets('My Journey shows the verified request (G42)', (tester) async {
    JourneySession.verified.value = <GuestRequest>[confirmed()];
    await tester.pumpWidget(
      journeyApp(MyJourneyScreen(onBookDemo: () {}, repository: FakeJourney())),
    );
    await tester.pumpAndSettle();
    expect(find.text('SMV-ABC234'), findsOneWidget);
    expect(find.text('Asha'), findsOneWidget);
    expect(find.text(MyJourneyScreen.findLabel), findsNothing);
  });

  testWidgets('confirmed visit → request reschedule → sent (G47–G48b)', (
    tester,
  ) async {
    final FakeJourney repo = FakeJourney();
    await tester.pumpWidget(
      journeyApp(
        ConfirmedVisitScreen(
          request: confirmed(),
          repository: repo,
          links: links,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(ConfirmedVisitScreen.title), findsOneWidget);
    expect(find.text('Sunday, 20 December'), findsOneWidget);

    await tapText(tester, 'Request Reschedule or Cancellation');
    expect(find.text(ManageVisitScreen.title), findsOneWidget);
    // Without a new slot the request is not sent.
    await tapText(tester, ManageVisitScreen.rescheduleLabel);
    expect(find.text('Choose a branch, day and time.'), findsOneWidget);
    expect(repo.changes, isEmpty);

    final Finder slot = find.textContaining('Sunday · ');
    await tester.scrollUntilVisible(
      slot,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(slot.first);
    await tester.pumpAndSettle();
    await tester.tap(slot.first);
    await tester.pumpAndSettle();
    await tapText(tester, ManageVisitScreen.rescheduleLabel);
    expect(find.text(ChangeSentScreen.rescheduleTitle), findsOneWidget);
    expect(repo.changes.single['kind'], 'reschedule');
    expect(repo.changes.single['branchId'], 'miyapur');
    expect(repo.changes.single['day'], 'sun');
  });

  testWidgets('cancellation sends the chosen reason', (tester) async {
    final FakeJourney repo = FakeJourney();
    await tester.pumpWidget(
      journeyApp(
        ManageVisitScreen(request: confirmed(), repository: repo, links: links),
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Request Cancellation');
    await tapText(tester, 'Schedule changed');
    await tapText(tester, ManageVisitScreen.cancelLabel);
    expect(find.text(ChangeSentScreen.cancelTitle), findsOneWidget);
    expect(repo.changes.single['kind'], 'cancel');
    expect(repo.changes.single['reason'], 'Schedule changed');
  });

  testWidgets('visit completed never fakes an admission start (G49)', (
    tester,
  ) async {
    await tester.pumpWidget(
      journeyApp(
        VisitCompletedScreen(
          request: confirmed(status: 'completed'),
          links: links,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(VisitCompletedScreen.title), findsOneWidget);
    for (final String c in <String>['Vocal', 'Violin', 'Keyboard']) {
      await tester.scrollUntilVisible(
        find.widgetWithText(BookingOptionCard, c),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(find.textContaining('Veena'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Admission Not Yet Enabled'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Begin Admission Application'), findsNothing);
  });

  testWidgets('completed demo: family sends an admission request (C01–C08)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeJourney repo = FakeJourney();
    await tester.pumpWidget(
      journeyApp(
        VisitCompletedScreen(
          request: confirmed(status: 'completed'),
          links: links,
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admission Progress'), findsOneWidget);
    expect(find.text('Starts when you ask for admission.'), findsOneWidget);
    expect(find.text('After payment verification.'), findsOneWidget);
    await tapText(tester, 'Begin Admission Application');
    expect(find.text('Step 1 of 4 — Admission Preferences'), findsOneWidget);
    await tapText(tester, 'International');
    await tapText(tester, 'Offline Learning');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('only in Hyderabad. Switch'), findsOneWidget);
    await tapText(tester, 'India');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 4 — Learning Details'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('first and last name'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, "Learner's Last Name *"),
      'Rao',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 4 — Learning Location'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Evening');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to Review'));
    await tester.pumpAndSettle();
    expect(find.text('Review Your Admission Request'), findsOneWidget);
    await tester.tap(find.text('Submit Admission Request'));
    await tester.pumpAndSettle();
    expect(repo.admissions, isEmpty, reason: 'consent first');
    final Finder consent = find.textContaining('I understand that this');
    await tester.scrollUntilVisible(
      consent,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(consent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Admission Request'));
    await tester.pumpAndSettle();
    expect(
      find.text('Your Admission Request Has Been Received'),
      findsOneWidget,
    );
    expect(repo.admissions.single, <String, Object?>{
      'courseId': 'violin',
      'mode': 'inPerson',
      'branchId': 'miyapur',
      'preferredDays': <String>['sun'],
      'preferredTime': 'evening',
      'learnerFirstName': 'Asha',
      'learnerLastName': 'Rao',
      'learnerAge': 9,
      'contactName': 'Ravi',
      'email': null,
      'note': null,
      'reference': 'SMV-ABC234',
    });
  });

  testWidgets('admission status follows the academy (C09–C12)', (tester) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (String a, String title) in <(String, String)>[
      ('applied', 'Your Admission Is Under Review'),
      ('follow_up', "Let's Discuss Your Learning Journey"),
      ('admitted', 'Your Admission Is Approved!'),
      ('closed', 'Your Admission Request Could Not Proceed'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        journeyApp(
          VisitCompletedScreen(
            request: confirmed(status: 'completed', admission: a),
            links: links,
            repository: FakeJourney(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Begin Admission Application'), findsNothing);
      await tapText(tester, 'View Admission Status');
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('approved online admission: WhatsApp help (C10/P03)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<Uri> opened = <Uri>[];
    final Future<bool> Function(Uri) old = ExternalLinks.opener;
    ExternalLinks.opener = (Uri u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => ExternalLinks.opener = old);
    final GuestRequest online = GuestRequest.fromJson(<String, Object?>{
      'reference': 'SMV-ABC234',
      'courseId': 'vocal',
      'contactName': 'Ravi',
      'admissionStatus': 'admitted',
    });
    await tester.pumpWidget(
      journeyApp(AdmissionStatusScreen(request: online, links: links)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Complete Your First Payment Online'), findsOneWidget);
    expect(find.text('When Your Account Is Ready'), findsOneWidget);
    await tester.tap(find.text('Chat With Our Academy Team'));
    await tester.pumpAndSettle();
    expect(opened.single.host, 'wa.me');
    expect(opened.single.queryParameters['text'], contains('SMV-ABC234'));
  });

  for (final double scale in <double>[1, 2]) {
    testWidgets('journey screens fit 320 dp at ${scale}x text', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final Widget s in <Widget>[
        MyJourneyScreen(onBookDemo: () {}, repository: FakeJourney()),
        FindRequestScreen(repository: FakeJourney(), links: links),
        RequestStatusScreen(
          request: confirmed(),
          repository: FakeJourney(),
          links: links,
        ),
        RequestDetailsScreen(
          request: confirmed(),
          repository: FakeJourney(),
          links: links,
        ),
        ConfirmedVisitScreen(
          request: confirmed(),
          repository: FakeJourney(),
          links: links,
        ),
        ManageVisitScreen(
          request: confirmed(),
          repository: FakeJourney(),
          links: links,
        ),
        VisitCompletedScreen(request: confirmed(), links: links),
        AdmissionRequestFlow(
          request: confirmed(status: 'completed'),
          repository: FakeJourney(),
          links: links,
        ),
        for (final String a in <String>[
          'applied',
          'follow_up',
          'admitted',
          'closed',
        ])
          AdmissionStatusScreen(
            request: confirmed(status: 'completed', admission: a),
            links: links,
          ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (BuildContext context, Widget? c) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: c!,
            ),
            home: Scaffold(body: s),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$s');
      }
    });
  }
}

void _noop() {}
