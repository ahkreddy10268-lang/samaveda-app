import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/design_system/design_system.dart' show SvPill;
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/platform/external_links.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/booking/data/last_request_store.dart';
import 'package:hemanthreddy/features/booking/presentation/your_request_screen.dart';
import 'package:hemanthreddy/features/booking/data/demo_request_repository.dart';
import 'package:hemanthreddy/features/booking/domain/contact_validation.dart';
import 'package:hemanthreddy/features/booking/domain/demo_request.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_details_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_result_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/booking_review_screen.dart';
import 'package:hemanthreddy/features/booking/presentation/widgets/booking_ui.dart';
import 'package:hemanthreddy/features/branches/data/branch_catalog.dart';
import 'package:hemanthreddy/features/courses/data/course_catalog.dart';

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

Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Tomorrow, the first preferred day offered.
DateTime tomorrow() {
  final DateTime n = DateTime.now();
  return DateTime(n.year, n.month, n.day).add(const Duration(days: 1));
}

/// Picks tomorrow and Evening as the preference.
Future<void> chooseSchedule(WidgetTester tester) async {
  final Finder field = find.bySemanticsLabel('Choose a preferred date');
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  // The picker opens on tomorrow, the first day it allows.
  await tester.tap(
    find.descendant(
      of: find.byType(Dialog),
      matching: find.text('${tomorrow().day}'),
    ),
  );
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.bySemanticsLabel('Evening'));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Evening'));
  await tester.pumpAndSettle();
}

const String continueLabel = 'Continue Booking';

Future<void> chooseClass(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Violin, free demo class'));
  await tester.pump();
  await tester.tap(find.widgetWithText(ChoiceChip, 'Miyapur'));
  await tester.pumpAndSettle();
  await chooseSchedule(tester);
  await tapText(tester, continueLabel);
}

Future<void> type(WidgetTester tester, String label, String value) async {
  final Finder field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, value);
}

Future<void> fillDetails(
  WidgetTester tester, {
  bool child = false,
  String mobile = '98480 12345',
}) async {
  if (child) {
    await tapText(tester, 'My child');
    await type(tester, 'Parent or guardian name', 'Testparent Seven');
    await type(tester, "Child's first name", 'Testchild');
  } else {
    await type(tester, 'Your name', 'Testparent Seven');
  }
  await type(tester, 'Mobile number', mobile);
  await tapText(tester, 'Review Request');
}

void main() {
  group('Contact validation', () {
    test('mobile numbers', () {
      for (final String ok in <String>[
        '9848012345',
        '98480 12345',
        '+91 98480-12345',
        '09848012345',
        '6000000000',
      ]) {
        expect(ContactValidation.normaliseMobile(ok), isNotNull, reason: ok);
      }
      for (final String bad in <String>[
        '',
        '12345',
        '5848012345',
        '98480123456',
        '+1 4155550100',
        'abcdefghij',
      ]) {
        expect(ContactValidation.mobile(bad), isNotNull, reason: bad);
      }
      expect(
        ContactValidation.normaliseMobile('+91 98480-12345'),
        '9848012345',
      );
    });

    test('names', () {
      expect(ContactValidation.name('Testparent Seven', field: 'x'), isNull);
      expect(ContactValidation.name("O'Testparent-Seven", field: 'x'), isNull);
      expect(ContactValidation.name('', field: 'your name'), 'Enter your name');
      expect(ContactValidation.name('A', field: 'x'), isNotNull);
      expect(ContactValidation.name('R2D2', field: 'x'), isNotNull);
      expect(ContactValidation.name('a' * 61, field: 'x'), isNotNull);
    });
  });

  group('Step 1 — class', () {
    testWidgets('only the approved courses and five branches; the date and '
        'time are a preference, never clock slots', (tester) async {
      await open(tester, bookingApp());
      for (final c in CourseCatalog.courses) {
        expect(
          find.bySemanticsLabel('${c.name}, free demo class'),
          findsOneWidget,
        );
      }
      expect(find.byType(ChoiceChip), findsNWidgets(5));
      for (final b in BranchCatalog.branches) {
        expect(find.widgetWithText(ChoiceChip, b.name), findsOneWidget);
      }
      expect(find.text('A preference, not a booked slot'), findsOneWidget);
      for (final String t in <String>['Morning', 'Afternoon', 'Evening']) {
        expect(find.bySemanticsLabel(t), findsOneWidget);
      }
      expect(find.bySemanticsLabel('Choose a preferred date'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d{1,2}\s?(AM|PM)')), findsNothing);
      expect(find.bySemanticsLabel('Step 1 of 5: Course'), findsOneWidget);
    });

    testWidgets('Continue waits for course, branch, date and time', (
      tester,
    ) async {
      await open(tester, bookingApp());
      expect(cta(tester, continueLabel).onPressed, isNull);
      await tester.tap(find.bySemanticsLabel('Vocal, free demo class'));
      await tester.pumpAndSettle();
      expect(cta(tester, continueLabel).onPressed, isNull);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Kondapur'));
      await tester.pumpAndSettle();
      expect(cta(tester, continueLabel).onPressed, isNull);
      await chooseSchedule(tester);
      expect(cta(tester, continueLabel).onPressed, isNotNull);
    });

    testWidgets('pre-selected course and branch are kept', (tester) async {
      final FakeRepository repo = FakeRepository(isLive: false);
      await open(
        tester,
        bookingApp(
          repository: repo,
          courseId: 'keyboard',
          branchId: 'kondapur',
        ),
      );
      expect(cta(tester, continueLabel).onPressed, isNull);
      await chooseSchedule(tester);
      await tapText(tester, continueLabel);
      await fillDetails(tester);
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(repo.sent.single.courseId, 'keyboard');
      expect(repo.sent.single.branchId, 'kondapur');
    });
  });

  group('Step 2 — details', () {
    testWidgets('empty form shows errors and does not continue', (
      tester,
    ) async {
      await open(tester, bookingApp());
      await chooseClass(tester);
      expect(find.bySemanticsLabel('Step 4 of 5: Details'), findsOneWidget);
      await tapText(tester, 'Review Request');
      expect(find.byType(BookingDetailsScreen), findsOneWidget);
      expect(find.byType(BookingReviewScreen), findsNothing);
      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    });

    testWidgets('invalid mobile is rejected', (tester) async {
      await open(tester, bookingApp());
      await chooseClass(tester);
      await fillDetails(tester, mobile: '12345');
      expect(find.byType(BookingReviewScreen), findsNothing);
      expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    });

    testWidgets('booking for a child asks for the parent and the child\'s '
        'first name only', (tester) async {
      final FakeRepository repo = FakeRepository(isLive: false);
      await open(tester, bookingApp(repository: repo));
      await chooseClass(tester);
      expect(
        find.widgetWithText(TextFormField, "Child's first name"),
        findsNothing,
      );
      await fillDetails(tester, child: true);
      expect(find.text('Learner'), findsOneWidget);
      expect(find.text('Testchild'), findsOneWidget);
      expect(find.text('Parent / guardian'), findsOneWidget);
      expect(find.text('Testparent Seven'), findsOneWidget);
      await tapText(tester, BookingReviewScreen.sendLabel);
      final DemoRequest r = repo.sent.single;
      expect(r.bookingFor, BookingFor.myChild);
      expect(r.learnerFirstName, 'Testchild');
      expect(r.contactName, 'Testparent Seven');
      expect(r.mobile, '9848012345');
      expect(r.toJson().keys, <String>[
        'courseId',
        'branchId',
        'bookingFor',
        'contactName',
        'mobile',
        'learnerFirstName',
        'preferredDate',
        'preferredTime',
      ]);
      expect(r.toJson()['preferredDate'], isoDay(tomorrow()));
      expect(r.toJson()['preferredTime'], 'evening');
    });
  });

  group('Step 3 — review and result', () {
    testWidgets('unconnected: labelled preview; result says not sent', (
      tester,
    ) async {
      await open(tester, bookingApp());
      await chooseClass(tester);
      await fillDetails(tester);
      expect(find.bySemanticsLabel('Step 5 of 5: Review'), findsOneWidget);
      expect(find.text(BookingReviewScreen.previewTitle), findsOneWidget);
      for (final String s in <String>[
        'Violin · Free demo class',
        'Miyapur',
        dayLabel(tomorrow()),
        'Evening',
        'Testparent Seven',
        '+91 98480 12345',
      ]) {
        expect(find.text(s), findsOneWidget, reason: s);
      }

      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.notSentTitle), findsOneWidget);
      expect(find.text(BookingResultScreen.receivedTitle), findsNothing);
      expect(
        find.textContaining(RegExp('confirmed|success', caseSensitive: false)),
        findsNothing,
      );

      await tapText(tester, 'Back to Review');
      expect(find.byType(BookingReviewScreen), findsOneWidget);
      await tapText(tester, BookingReviewScreen.sendLabel);
      await tapText(tester, 'Done');
      expect(find.text(home), findsOneWidget);
    });

    testWidgets('live success: "Request Received" with the backend '
        'reference; Back goes home, never to the form', (tester) async {
      final FakeRepository repo = FakeRepository(
        isLive: true,
        answer: () async => const DemoRequestSubmitted('SMV-0001'),
      );
      await open(tester, bookingApp(repository: repo));
      await chooseClass(tester);
      await fillDetails(tester);
      expect(find.text(BookingReviewScreen.previewTitle), findsNothing);
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
      expect(find.text('SMV-0001'), findsOneWidget);

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(home), findsOneWidget);
      expect(find.byType(BookingReviewScreen), findsNothing);
      expect(find.byType(BookingDetailsScreen), findsNothing);
    });

    testWidgets('failure or exception: not sent; Try Again returns to review', (
      tester,
    ) async {
      final FakeRepository repo = FakeRepository(
        isLive: true,
        answer: () async => throw StateError('network'),
      );
      await open(tester, bookingApp(repository: repo));
      await chooseClass(tester);
      await fillDetails(tester);
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.failedTitle), findsOneWidget);
      await tapText(tester, 'Try Again');
      expect(find.byType(BookingReviewScreen), findsOneWidget);
    });

    testWidgets('sending shows progress and blocks a second submission', (
      tester,
    ) async {
      final Completer<SubmissionResult> pending = Completer<SubmissionResult>();
      final FakeRepository repo = FakeRepository(
        isLive: true,
        answer: () => pending.future,
      );
      await open(tester, bookingApp(repository: repo));
      await chooseClass(tester);
      await fillDetails(tester);
      await tester.tap(find.text(BookingReviewScreen.sendLabel));
      await tester.pump();
      expect(find.text('Sending…'), findsOneWidget);
      expect(cta(tester, 'Sending…').onPressed, isNull);
      expect(repo.sent, hasLength(1));
      pending.complete(const DemoRequestSubmitted('SMV-0002'));
      await tester.pumpAndSettle();
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
    });

    testWidgets('Back steps through the flow and keeps entered values', (
      tester,
    ) async {
      await open(tester, bookingApp());
      await chooseClass(tester);
      await fillDetails(tester);

      expect(await tester.binding.handlePopRoute(), isTrue); // → details
      await tester.pumpAndSettle();
      expect(find.byType(BookingDetailsScreen), findsOneWidget);
      expect(find.text('Testparent Seven'), findsOneWidget);

      await tester.tap(find.byTooltip('Back')); // → class
      await tester.pumpAndSettle();
      expect(find.byType(DemoRequestScreen), findsOneWidget);
      final ChoiceChip miyapur = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Miyapur'),
      );
      expect(miyapur.selected, isTrue);

      await tester.binding.handlePopRoute(); // → app
      await tester.pumpAndSettle();
      expect(find.text(home), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final Size size in <Size>[
      const Size(360, 800),
      const Size(402, 874),
    ]) {
      for (final double scale in <double>[1, 1.3, 2]) {
        testWidgets('${size.width.toInt()} dp at text ×$scale: every step '
            'fits', (tester) async {
          setViewport(tester, logical: size);
          await tester.pumpWidget(
            bookingApp(
              repository: FakeRepository(isLive: false),
              courseId: 'vocal',
              branchId: 'nallagandla',
              scale: scale,
            ),
          );
          await tester.tap(find.text(home));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'class');
          await chooseSchedule(tester);
          await tapText(tester, continueLabel);
          expect(tester.takeException(), isNull, reason: 'details');
          await fillDetails(tester, child: true);
          expect(tester.takeException(), isNull, reason: 'review');
          await tapText(tester, BookingReviewScreen.sendLabel);
          expect(tester.takeException(), isNull, reason: 'result');
        });
      }
    }
  });

  group('Stages 4–5 — Your Booking and WhatsApp', () {
    late List<Uri> opened;
    late bool opens;
    final Future<bool> Function(Uri) original = ExternalLinks.opener;
    setUp(() {
      opened = <Uri>[];
      opens = true;
      ExternalLinks.opener = (Uri u) async {
        opened.add(u);
        return opens;
      };
    });
    tearDown(() => ExternalLinks.opener = original);

    Future<void> sendLive(WidgetTester tester) async {
      final FakeRepository repo = FakeRepository(
        isLive: true,
        answer: () async => const DemoRequestSubmitted('SMV-ABC234'),
      );
      await open(tester, bookingApp(repository: repo));
      await chooseClass(tester);
      await fillDetails(tester);
      await tapText(tester, BookingReviewScreen.sendLabel);
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
      expect(find.textContaining('not a booked class'), findsOneWidget);
      expect(LastRequestStore.latest.value?.reference, 'SMV-ABC234');
    }

    testWidgets('Your Booking shows the request honestly: received, not '
        'confirmed; no reschedule or cancel buttons', (tester) async {
      await sendLive(tester);
      await tapText(tester, 'View Your Booking');
      expect(find.byType(YourRequestScreen), findsOneWidget);
      expect(find.text('Request received · not yet confirmed'), findsOneWidget);
      expect(find.text('SMV-ABC234'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);
      expect(
        find.text('Address awaiting academy confirmation'),
        findsOneWidget,
      );
      expect(find.textContaining('Guru'), findsNothing);
      expect(find.widgetWithText(SvPill, 'Reschedule Booking'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Cancel Booking'), findsNothing);
      await tapText(tester, 'Open Miyapur in Maps');
      expect(opened.single.queryParameters['query'], 'Miyapur, Hyderabad');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(BookingResultScreen.receivedTitle), findsOneWidget);
    });

    testWidgets('WhatsApp: preview, explicit open, never claims "sent"', (
      tester,
    ) async {
      await sendLive(tester);
      await tapText(tester, 'Chat on WhatsApp');
      expect(find.text('Message preview'), findsOneWidget);
      expect(
        find.textContaining('My booking reference is SMV-ABC234.'),
        findsOneWidget,
      );
      expect(opened, isEmpty, reason: 'opens only when the guest taps');
      await tapText(tester, 'Open WhatsApp');
      expect(opened.single.host, 'wa.me');
      expect(opened.single.queryParameters['text'], contains('SMV-ABC234'));
      expect(
        find.textContaining(
          RegExp('message (was )?sent|sent on whatsapp', caseSensitive: false),
        ),
        findsNothing,
      );
    });

    testWidgets('WhatsApp unavailable says so', (tester) async {
      opens = false;
      await sendLive(tester);
      await tapText(tester, 'Chat on WhatsApp');
      await tapText(tester, 'Open WhatsApp');
      expect(
        find.text("WhatsApp isn't available on this device."),
        findsOneWidget,
      );
    });

    testWidgets('Cancel closes the sheet without opening anything', (
      tester,
    ) async {
      await sendLive(tester);
      await tapText(tester, 'Chat on WhatsApp');
      await tapText(tester, 'Cancel');
      expect(find.text('Message preview'), findsNothing);
      expect(opened, isEmpty);
    });

    test('stored copy holds no name or mobile', () {
      final SentRequest r = SentRequest.of(
        const DemoRequest(
          courseId: 'violin',
          branchId: 'miyapur',
          bookingFor: BookingFor.myself,
          contactName: 'Testparent Seven',
          mobile: '9848012345',
        ),
        'SMV-ABC234',
        DateTime(2026, 11, 27),
      );
      final String json = r.toJson().toString();
      expect(json, isNot(contains('Testparent Two')));
      expect(json, isNot(contains('9848012345')));
      expect(SentRequest.fromJson(r.toJson())?.reference, 'SMV-ABC234');
    });
  });
}
