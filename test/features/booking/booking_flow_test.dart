import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:hemanthreddy/features/booking/data/demo_request_repository.dart';
import 'package:hemanthreddy/features/booking/data/last_request_store.dart';
import 'package:hemanthreddy/features/booking/domain/contact_validation.dart';
import 'package:hemanthreddy/features/booking/domain/demo_request.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_details_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_result_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_review_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/widgets/booking_stitch.dart';
import 'package:hemanthreddy/features/booking/presentation/your_request_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Test double: records submissions and answers with [answer].
class FakeRepository implements DemoRequestRepository {
  FakeRepository({required this.isLive, this.answer});

  @override
  final bool isLive;
  final Future<SubmissionResult> Function()? answer;
  final List<DemoRequest> sent = <DemoRequest>[];

  @override
  Future<SubmissionResult> submit(DemoRequest request) {
    sent.add(request);
    return answer?.call() ??
        Future<SubmissionResult>.value(const DemoRequestNotConnected());
  }
}

const String home = 'HOME ROOT';

/// A root page ("HOME ROOT") that opens the booking flow, as the app does.
Widget bookingApp({
  DemoRequestRepository repository = const UnconnectedDemoRequestRepository(),
  String? courseId,
  String? branchId,
  double scale = 1,
}) => MaterialApp(
  theme: AppTheme.light(),
  builder: (BuildContext context, Widget? c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: Builder(
    builder: (BuildContext context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DemoRequestScreen(
                courseId: courseId,
                branchId: branchId,
                repository: repository,
              ),
            ),
          ),
          child: const Text(home),
        ),
      ),
    ),
  ),
);

Future<void> open(WidgetTester tester, Widget app) async {
  setViewport(tester, logical: const Size(402, 1400));
  await tester.pumpWidget(app);
  await tester.tap(find.text(home));
  await tester.pumpAndSettle();
}

SvPill cta(WidgetTester tester, String label) => tester.widget<SvPill>(
  find.ancestor(of: find.text(label), matching: find.byType(SvPill)),
);

/// Scrolls the page's lazy list until [f] is built, then into view.
Future<void> reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    final Finder list = find.byType(Scrollable).first;
    try {
      await tester.scrollUntilVisible(f, 300, scrollable: list);
    } on StateError {
      await tester.scrollUntilVisible(f, -300, scrollable: list);
    }
  }
  await tester.ensureVisible(f.last);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String label) async {
  await reveal(tester, find.text(label));
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> tapLabel(WidgetTester tester, String label) async {
  await reveal(tester, find.bySemanticsLabel(label));
  await tester.tap(find.bySemanticsLabel(label).last);
  await tester.pumpAndSettle();
}

/// Violin, Myself, in person at Miyapur on Sunday 4:30 PM.
Future<void> chooseInPerson(
  WidgetTester tester, {
  String who = 'Myself',
}) async {
  await tapText(tester, 'Violin');
  await tapText(tester, who);
  await tapText(tester, 'Miyapur (Mayuri Nagar)');
  await tapText(tester, 'Sunday · 4:30 PM');
}

Future<void> type(WidgetTester tester, String label, String value) async {
  final Finder field = find.widgetWithText(TextField, label);
  await reveal(tester, field);
  await tester.enterText(field, value);
}

Future<void> fillDetails(
  WidgetTester tester, {
  bool self = true,
  String mobile = '98480 12345',
}) async {
  if (self) {
    await type(tester, 'Full Name *', 'Testparent Seven');
    await type(tester, 'Age *', '34');
  } else {
    await type(tester, "Learner's Full Name *", 'Testchild Seven');
    await type(tester, "Learner's Age *", '9');
    await type(tester, 'Parent / Guardian Name *', 'Testparent Seven');
  }
  await type(tester, 'Mobile Number *', mobile);
  await tapText(tester, BookingDetailsScreen.continueLabel);
}

void main() {
  group('Validation', () {
    test('mobile numbers', () {
      for (final String ok in <String>[
        '9848012345',
        '98480 12345',
        '+91 98480-12345',
        '09848012345',
      ]) {
        expect(ContactValidation.normaliseMobile(ok), isNotNull, reason: ok);
      }
      for (final String bad in <String>[
        '',
        '12345',
        '5848012345',
        '98480123456',
        'abcdefghij',
      ]) {
        expect(ContactValidation.mobile(bad), isNotNull, reason: bad);
      }
      expect(
        ContactValidation.normaliseMobile('+1 415 555 0100', dialCode: '+1'),
        '4155550100',
      );
      expect(ContactValidation.mobile('123', dialCode: '+44'), isNotNull);
    });

    test('names, ages and emails', () {
      expect(ContactValidation.name("O'Testparent-Seven", field: 'x'), isNull);
      expect(ContactValidation.name('', field: 'a name'), 'Enter a name');
      expect(ContactValidation.name('R2D2', field: 'x'), isNotNull);
      expect(ContactValidation.age('9'), isNull);
      expect(ContactValidation.age('2'), isNotNull);
      expect(ContactValidation.age('ab'), isNotNull);
      expect(ContactValidation.email(''), isNull);
      expect(ContactValidation.email('a@b.co'), isNull);
      expect(ContactValidation.email('a@b'), isNotNull);
    });

    test('IST hint converts the learner\'s part of the day', () {
      expect(
        istHint(PreferredTime.evening, 'ET'),
        'Evening ET ≈ 3:30 AM–7:30 AM IST next day',
      );
      expect(
        istHint(PreferredTime.morning, 'SGT'),
        'Morning SGT ≈ 4:30 AM–8:30 AM IST',
      );
    });
  });

  group('Step 1 — preferences (G35/G35b)', () {
    testWidgets('only the three offerings and five branches; continue waits '
        'for every choice and says what is missing', (tester) async {
      await open(tester, bookingApp());
      expect(find.text(DemoRequestScreen.title), findsOneWidget);
      for (final String c in <String>['Vocal', 'Violin', 'Keyboard']) {
        expect(find.text(c), findsOneWidget);
      }
      expect(find.textContaining('Veena'), findsNothing);
      expect(cta(tester, DemoRequestScreen.continueLabel).onPressed, isNull);
      expect(find.text('Choose what you would like to learn.'), findsOneWidget);
      await chooseInPerson(tester);
      expect(cta(tester, DemoRequestScreen.continueLabel).onPressed, isNotNull);
      // The summary follows the choices.
      expect(find.text('Miyapur (Mayuri Nagar)'), findsWidgets);
      expect(find.text('4:30 PM'), findsOneWidget);
    });

    testWidgets('timings follow the offering; changing branch clears the '
        'timing', (tester) async {
      await open(
        tester,
        bookingApp(courseId: 'violin', branchId: 'gachibowli'),
      );
      expect(find.bySemanticsLabel(RegExp('Saturday · 2:00 PM')), findsOne);
      expect(find.bySemanticsLabel(RegExp('Saturday · 3:00 PM')), findsNothing);
      await tapText(tester, 'Saturday · 2:00 PM');
      await tapText(tester, 'Kondapur');
      expect(find.text('Selected time'), findsOneWidget);
      expect(find.text('2:00 PM'), findsNothing);
    });

    testWidgets('online: no branch; international asks country and time zone '
        'and shows India time', (tester) async {
      await open(tester, bookingApp(courseId: 'vocal'));
      await tapText(tester, 'My Child');
      await tapText(tester, LearningMode.online.label);
      expect(find.text('Choose Your Preferred Branch'), findsNothing);
      await tapText(tester, 'International');
      await tapLabel(tester, 'Country, Choose your country');
      await tapText(tester, 'United States');
      await tapLabel(tester, 'Time Zone, Choose your time zone');
      await tapText(tester, 'Eastern Time (ET) — UTC−5');
      await tapText(tester, 'Sat');
      await tapText(tester, 'Sun');
      await tapText(tester, 'Evening');
      expect(
        find.text('Evening ET ≈ 3:30 AM–7:30 AM IST next day'),
        findsOneWidget,
      );
      expect(find.text('Sat, Sun'), findsOneWidget);
      expect(cta(tester, DemoRequestScreen.continueLabel).onPressed, isNotNull);
    });
  });

  group('Step 2 — details (G36/G36b)', () {
    testWidgets('myself: one name, experience; empty form shows errors', (
      tester,
    ) async {
      await open(tester, bookingApp());
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      expect(find.textContaining("booking this demo for yourself"), findsOne);
      expect(find.text('Any Music Experience?'), findsOneWidget);
      await tapText(tester, BookingDetailsScreen.continueLabel);
      expect(find.text('Enter your full name'), findsOneWidget);
      expect(find.text('Enter an age from 3 to 99'), findsOneWidget);
      expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
      expect(find.byType(BookingReviewScreen), findsNothing);
    });

    testWidgets('my child: learner and parent; review shows both', (
      tester,
    ) async {
      await open(tester, bookingApp());
      await chooseInPerson(tester, who: 'My Child');
      await tapText(tester, DemoRequestScreen.continueLabel);
      expect(find.text('Any Music Experience?'), findsNothing);
      await fillDetails(tester, self: false);
      expect(find.text(BookingReviewScreen.title), findsOneWidget);
      expect(find.text('Testchild Seven'), findsOneWidget);
      expect(find.text('Testparent Seven'), findsOneWidget);
      expect(find.text('+91 98480 12345'), findsOneWidget);
      expect(
        find.text('Stars Pre School, Dynamics Colony, Mayuri Nagar, Miyapur.'),
        findsOneWidget,
      );
    });

    testWidgets('Back and Edit keep entered values', (tester) async {
      await open(tester, bookingApp());
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      await fillDetails(tester);
      // Review → Edit preferences → step 1 → Continue: details restored.
      await tapLabel(tester, 'Edit Learning Preferences');
      expect(find.byType(DemoRequestScreen), findsOneWidget);
      expect(find.byType(BookingReviewScreen), findsNothing);
      await tapText(tester, DemoRequestScreen.continueLabel);
      expect(find.text('Testparent Seven'), findsOneWidget);
    });
  });

  group('Send and results (G37–G40)', () {
    Future<FakeRepository> reachReview(
      WidgetTester tester,
      Future<SubmissionResult> Function() answer,
    ) async {
      final FakeRepository repo = FakeRepository(isLive: true, answer: answer);
      await open(tester, bookingApp(repository: repo));
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      await fillDetails(tester);
      return repo;
    }

    testWidgets('unconnected: labelled preview; result says not sent', (
      tester,
    ) async {
      final FakeRepository repo = FakeRepository(isLive: false);
      await open(tester, bookingApp(repository: repo));
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      await fillDetails(tester);
      await reveal(tester, find.text(BookingReviewScreen.previewTitle));
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.notSentTitle), findsOneWidget);
      await reveal(tester, find.text('Not submitted'));
      expect(find.textContaining('Received'), findsNothing);
      expect(LastRequestStore.latest.value, isNull);
    });

    testWidgets('success: reference, summary, nothing claims confirmed; '
        'Back leaves the flow', (tester) async {
      final FakeRepository repo = await reachReview(
        tester,
        () async => const DemoRequestSubmitted('SMV-ABC234'),
      );
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
      expect(find.text('SMV-ABC234'), findsOneWidget);
      await reveal(tester, find.textContaining('not yet confirmed'));
      final DemoRequest sent = repo.sent.single;
      expect(sent.toJson(), containsPair('mode', 'inPerson'));
      expect(sent.toJson(), containsPair('preferredDays', <String>['sun']));
      expect(sent.toJson(), containsPair('preferredSlot', '4:30 PM'));
      expect(sent.toJson(), containsPair('learnerAge', 34));
      expect(LastRequestStore.latest.value?.preference, 'Sunday · 4:30 PM');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(home), findsOneWidget);
    });

    testWidgets('unreachable: Try Again sends again from the result page', (
      tester,
    ) async {
      int calls = 0;
      final FakeRepository repo = await reachReview(
        tester,
        () async => ++calls == 1
            ? const DemoRequestUnreachable()
            : const DemoRequestSubmitted('SMV-0001'),
      );
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.notSentTitle), findsOneWidget);
      await tapText(tester, 'Try Again');
      expect(repo.sent, hasLength(2));
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
    });

    testWidgets('failed or unclear: G40 with the right status', (tester) async {
      await reachReview(
        tester,
        () async => const DemoRequestFailed(unclear: true),
      );
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.failedTitle), findsOneWidget);
      await reveal(tester, find.text('Status Unclear'));
      await tapText(tester, 'Review and Try Again');
      expect(find.text(BookingReviewScreen.title), findsOneWidget);
    });

    testWidgets('sending shows progress and blocks a second submission', (
      tester,
    ) async {
      final Completer<SubmissionResult> wait = Completer<SubmissionResult>();
      final FakeRepository repo = await reachReview(tester, () => wait.future);
      await tester.tap(find.text(BookingReviewScreen.sendLabel));
      await tester.pump();
      expect(tester.widget<SvPill>(find.byType(SvPill).first).busy, isTrue);
      await tester.tap(find.byType(SvPill).first, warnIfMissed: false);
      await tester.pump();
      expect(repo.sent, hasLength(1));
      wait.complete(const DemoRequestFailed());
      await tester.pumpAndSettle();
    });
  });

  group('Layout', () {
    for (final Size size in <Size>[
      const Size(320, 700),
      const Size(402, 874),
    ]) {
      for (final double scale in <double>[1, 2]) {
        testWidgets('${size.width.toInt()} dp at text ×$scale: every step '
            'fits', (tester) async {
          setViewport(tester, logical: size);
          await tester.pumpWidget(
            bookingApp(
              repository: FakeRepository(
                isLive: true,
                answer: () async => const DemoRequestSubmitted('SMV-ABC234'),
              ),
              scale: scale,
            ),
          );
          await tester.tap(find.text(home));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'preferences');
          await chooseInPerson(tester, who: 'My Child');
          await tapText(tester, LearningMode.online.label);
          await tapText(tester, 'International');
          expect(tester.takeException(), isNull, reason: 'online');
          await tapText(tester, LearningMode.inPerson.label);
          await tapText(tester, 'Sunday · 4:30 PM');
          await tapText(tester, DemoRequestScreen.continueLabel);
          expect(tester.takeException(), isNull, reason: 'details');
          await fillDetails(tester, self: false);
          expect(tester.takeException(), isNull, reason: 'review');
          await tapText(tester, BookingReviewScreen.sendLabel);
          expect(tester.takeException(), isNull, reason: 'result');
          expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
        });
      }
    }
  });

  group('Your Booking and WhatsApp', () {
    late List<Uri> opened;
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    setUp(() {
      opened = <Uri>[];
      ExternalLinks.opener = (Uri u) async {
        opened.add(u);
        return true;
      };
    });
    tearDown(() => ExternalLinks.opener = original);

    testWidgets('View My Journey (outside the tabs) opens Your Booking; '
        'WhatsApp opens the academy chat only when tapped', (tester) async {
      await open(
        tester,
        bookingApp(
          repository: FakeRepository(
            isLive: true,
            answer: () async => const DemoRequestSubmitted('SMV-ABC234'),
          ),
        ),
      );
      await chooseInPerson(tester);
      await tapText(tester, DemoRequestScreen.continueLabel);
      await fillDetails(tester);
      await tapText(tester, BookingReviewScreen.sendLabel);
      await tapText(tester, 'View My Journey');
      expect(find.byType(YourRequestScreen), findsOneWidget);
      await reveal(tester, find.text('Sunday · 4:30 PM'));
      await tapText(tester, 'Share on WhatsApp');
      expect(opened, isEmpty);
      await tapText(tester, 'Open WhatsApp');
      expect(opened.single.host, 'wa.me');
      expect(opened.single.path, '/919866513521');
      expect(opened.single.queryParameters['text'], contains('SMV-ABC234'));
    });

    test('stored copy holds no name or mobile; online has no branch', () {
      final SentRequest r = SentRequest.of(
        const DemoRequest(
          courseId: 'vocal',
          mode: LearningMode.online,
          bookingFor: BookingFor.myself,
          contactName: 'Testparent Seven',
          mobile: '9848012345',
          preferredDays: <String>['sat', 'sun'],
          preferredTime: PreferredTime.evening,
        ),
        'SMV-ABC234',
        DateTime(2026, 12, 18),
      );
      final String json = r.toJson().toString();
      expect(json, isNot(contains('Testparent')));
      expect(json, isNot(contains('9848012345')));
      final SentRequest? back = SentRequest.fromJson(r.toJson());
      expect(back?.branchId, isNull);
      expect(back?.preference, 'Sat, Sun · Evening');
    });
  });
}
