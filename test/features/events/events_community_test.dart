import 'dart:io' show SocketException;

import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/guest_home/presentation/guest_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/app/samaveda_app.dart';
import 'package:hemanthreddy/core/content/audience.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/content/pending.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/core/widgets/app_bottom_nav.dart';
import 'package:hemanthreddy/features/booking/presentation/book_demo_screen.dart';
import 'package:hemanthreddy/features/community/data/community_repository.dart';
import 'package:hemanthreddy/features/community/domain/community_post.dart';
import 'package:hemanthreddy/features/community/presentation/community_screen.dart';
import 'package:hemanthreddy/features/courses/presentation/course_detail_screen.dart';
import 'package:hemanthreddy/features/events/data/event_catalog.dart';
import 'package:hemanthreddy/features/events/data/event_repository.dart';
import 'package:hemanthreddy/features/events/domain/academy_event.dart';
import 'package:hemanthreddy/features/events/presentation/event_detail_screen.dart';
import 'package:hemanthreddy/features/events/presentation/events_screen.dart';
import 'package:hemanthreddy/features/events/presentation/widgets/event_card.dart';
import 'package:hemanthreddy/features/guest_home/presentation/widgets/course_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/first_run.dart';
import '../../helpers/test_app.dart';

final DateTime today = DateTime(2026, 11, 26);

const AcademyEvent publicSabha = AcademyEvent(
  id: 'pub-sabha',
  title: 'Public Sabha',
  category: EventCategory.sabha,
  verified: true,
  date: Pending((2026, 12, 20), verified: true),
  venue: Pending('Verified Hall', verified: true),
  about: Pending('Unverified about text'),
  branchId: 'kondapur',
);
const AcademyEvent publicWorkshopPast = AcademyEvent(
  id: 'pub-past',
  title: 'Past Workshop',
  category: EventCategory.workshop,
  verified: true,
  date: Pending((2026, 1, 10), verified: true),
);
const AcademyEvent studentsOnly = AcademyEvent(
  id: 'students',
  title: 'Students Only Rehearsal',
  category: EventCategory.recital,
  verified: true,
  audience: Audience.students,
);
const AcademyEvent alumniOnly = AcademyEvent(
  id: 'alumni',
  title: 'Alumni Reunion',
  category: EventCategory.sabha,
  verified: true,
  audience: Audience.alumni,
);
const List<AcademyEvent> mixedEvents = <AcademyEvent>[
  publicSabha,
  publicWorkshopPast,
  studentsOnly,
  alumniOnly,
];

const List<CommunityPost> mixedPosts = <CommunityPost>[
  CommunityPost(
    id: 'news',
    kind: CommunityPostKind.announcement,
    title: 'Public Announcement',
    verified: true,
  ),
  CommunityPost(
    id: 'group',
    kind: CommunityPostKind.announcement,
    title: 'Student Group Message',
    verified: true,
    audience: Audience.students,
  ),
  CommunityPost(
    id: 'alumni',
    kind: CommunityPostKind.testimonial,
    title: 'Alumni Private Post',
    body: 'private',
    verified: true,
    audience: Audience.alumni,
  ),
];

/// Repository that fails once with [error], then delegates.
class FlakyEvents implements EventRepository {
  FlakyEvents(this.error);
  final Object error;
  int calls = 0;
  @override
  Future<List<AcademyEvent>> publicEvents() async {
    if (calls++ == 0) throw error;
    return const BundledEventRepository(mixedEvents).publicEvents();
  }
}

Widget host(
  Widget child, {
  ContentPolicy policy = ContentPolicy.presentation,
  double scale = 1,
}) => ContentPolicyScope(
  policy: policy,
  child: MaterialApp(
    theme: AppTheme.light(),
    builder: (BuildContext context, Widget? c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: c!,
    ),
    home: Scaffold(body: child),
  ),
);

Finder get draftLabel => find.text('DRAFT · NOT VERIFIED');

void main() {
  group('Public boundary', () {
    test('event and community repositories return public items only', () async {
      final List<AcademyEvent> events = await const BundledEventRepository(
        mixedEvents,
      ).publicEvents();
      expect(events.map((AcademyEvent e) => e.id), <String>[
        'pub-sabha',
        'pub-past',
      ]);
      final List<CommunityPost> posts = await const BundledCommunityRepository(
        mixedPosts,
      ).publicFeed();
      expect(posts.map((CommunityPost p) => p.id), <String>['news']);
    });

    test('no shipped event or post is published or restricted yet', () {
      for (final AcademyEvent e in EventCatalog.events) {
        expect(e.verified, isFalse, reason: e.id);
        expect(e.audience, Audience.public);
      }
      for (final CommunityPost p in CommunityCatalog.posts) {
        expect(p.verified, isFalse, reason: p.id);
      }
    });

    testWidgets('restricted items never render, even in review builds', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 2400));
      for (final ContentPolicy policy in <ContentPolicy>[
        ContentPolicy.presentation,
        ContentPolicy.review,
      ]) {
        await tester.pumpWidget(
          host(
            CommunityScreen(
              repository: const BundledCommunityRepository(mixedPosts),
              events: const BundledEventRepository(mixedEvents),
              today: today,
            ),
            policy: policy,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Public Announcement'), findsOneWidget);
        for (final String s in <String>[
          'Student Group Message',
          'Alumni Private Post',
          'Students Only Rehearsal',
          'Alumni Reunion',
        ]) {
          expect(find.textContaining(s), findsNothing, reason: s);
        }
        expect(find.text(CommunityScreen.membersTitle), findsOneWidget);
      }
    });
  });

  group('Client builds (no published content)', () {
    testWidgets('Events: polished empty state, no Figma samples', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 915));
      int booked = 0;
      await tester.pumpWidget(host(EventsScreen(onBookDemo: () => booked++)));
      await tester.pumpAndSettle();
      expect(find.text('No upcoming events yet'), findsOneWidget);
      for (final AcademyEvent e in EventCatalog.events) {
        expect(find.text(e.title), findsNothing);
      }
      expect(draftLabel, findsNothing);
      await tester.tap(find.text('Book a Free Demo Class'));
      expect(booked, 1);
    });

    testWidgets('Community: empty state, See Events link, members card', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 1400));
      int events = 0;
      await tester.pumpWidget(
        host(CommunityScreen(onBookDemo: () {}, onViewEvents: () => events++)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Community highlights coming soon'), findsOneWidget);
      expect(find.textContaining('Testchild Twenty'), findsNothing);
      expect(find.textContaining('Testchild Five'), findsNothing);
      expect(find.text(CommunityScreen.membersTitle), findsOneWidget);
      expect(draftLabel, findsNothing);
      await tester.tap(find.text('See Events'));
      expect(events, 1);
    });
  });

  group('Events with published content', () {
    testWidgets('upcoming and past split; unverified details hidden', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 1400));
      await tester.pumpWidget(
        host(
          EventsScreen(
            repository: const BundledEventRepository(mixedEvents),
            today: today,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Past performances & highlights'), findsOneWidget);
      final List<String> order = tester
          .widgetList<EventCard>(find.byType(EventCard))
          .map((EventCard c) => c.event.id)
          .toList();
      expect(order, <String>['pub-sabha', 'pub-past']);
      expect(find.text('Dec'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.textContaining('Verified Hall'), findsOneWidget);
      expect(find.textContaining('Students Only'), findsNothing);
      expect(draftLabel, findsNothing);
    });

    testWidgets('category filter narrows the list', (tester) async {
      setViewport(tester, logical: const Size(412, 1400));
      await tester.pumpWidget(
        host(
          EventsScreen(
            repository: const BundledEventRepository(mixedEvents),
            today: today,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Workshop'));
      await tester.pumpAndSettle();
      expect(find.text('Past Workshop'), findsOneWidget);
      expect(find.text('Public Sabha'), findsNothing);
      expect(find.text('No upcoming events right now.'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      expect(find.byType(EventCard), findsNWidgets(2));
    });

    for (final (Object error, String title) in <(Object, String)>[
      (const SocketException('down'), 'You are offline'),
      (StateError('boom'), "Couldn't load this"),
    ]) {
      testWidgets('$title state, then Try Again loads', (tester) async {
        setViewport(tester, logical: const Size(412, 1400));
        final FlakyEvents repo = FlakyEvents(error);
        await tester.pumpWidget(
          host(EventsScreen(repository: repo, today: today)),
        );
        expect(find.bySemanticsLabel('Loading'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text('Try Again'));
        await tester.pumpAndSettle();
        expect(find.text('Public Sabha'), findsOneWidget);
        expect(repo.calls, 2);
      });
    }

    testWidgets('detail shows only verified facts; CTA and links work', (
      tester,
    ) async {
      setViewport(tester, logical: const Size(412, 2400));
      int booked = 0;
      String? branch;
      String? course;
      await tester.pumpWidget(
        host(
          EventDetailScreen(
            event: publicSabha,
            onBack: () {},
            onBookDemo: () => booked++,
            onCourseSelected: (c) => course = c.id,
            onBranchSelected: (b) => branch = b.id,
          ),
        ),
      );
      expect(find.text('Public Sabha'), findsOneWidget);
      expect(find.text('December 20, 2026'), findsOneWidget);
      expect(find.text('Verified Hall'), findsOneWidget);
      expect(find.text('Unverified about text'), findsNothing);
      expect(find.text('About the event'), findsNothing);
      expect(find.textContaining('Register'), findsNothing);
      await tester.tap(find.text(EventDetailScreen.ctaLabel));
      expect(booked, 1);
      await tester.tap(find.bySemanticsLabel('Kondapur Branch'));
      expect(branch, 'kondapur');
      await tester.tap(find.widgetWithText(CourseCard, 'Violin'));
      expect(course, 'violin');
    });
  });

  group('Review builds (Figma samples as Draft)', () {
    testWidgets('Events and detail show Figma content', (tester) async {
      setViewport(tester, logical: const Size(412, 2400));
      await tester.pumpWidget(
        host(EventsScreen(today: today), policy: ContentPolicy.review),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thyagaraja Aradhana Festival'), findsOneWidget);
      expect(draftLabel, findsNothing); // D76: no badge

      await tester.pumpWidget(
        host(
          EventDetailScreen(
            event: EventCatalog.events.first,
            onBack: () {},
            onBookDemo: () {},
            onCourseSelected: (_) {},
            onBranchSelected: (_) {},
          ),
          policy: ContentPolicy.review,
        ),
      );
      expect(find.text('Vocal teacher 1 (VT-01)'), findsOneWidget);
      expect(find.textContaining('Figma sample event'), findsNothing); // D76
    });
  });

  group('App navigation', () {
    Future<void> launchReview(WidgetTester tester) async {
      setViewport(tester, logical: const Size(412, 2400));
      SharedPreferences.setMockInitialValues(<String, Object>{
        onboardingKey: true,
      });
      await tester.pumpWidget(
        const ContentPolicyScope(
          policy: ContentPolicy.review,
          child: SaMaVeDaApp(splashDuration: testSplash),
        ),
      );
      await tester.pump(testSplash + const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      await enterAsGuest(tester);
    }

    testWidgets('Events → detail (tab bar stays) → course → Back → detail → '
        'Back → Events → Back → Home', (tester) async {
      await launchReview(tester);
      await tester.tap(find.text('Events'));
      await tester.pumpAndSettle();
      // Figma: the Events tab is the Community Hub; SEE ALL lists events.
      final Finder seeAll = find.bySemanticsLabel('See all events').first;
      await tester.scrollUntilVisible(
        seeAll,
        300,
        scrollable: find
            .descendant(
              of: find.byType(CommunityScreen).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(seeAll);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(EventCard, 'Saraswati Puja Recital'),
      );
      await tester.pumpAndSettle();
      final Finder detail = find.byType(EventDetailScreen);
      expect(detail, findsOneWidget);
      expect(find.byType(AppBottomNav), findsOneWidget);

      await tester.tap(find.text(EventDetailScreen.ctaLabel));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DemoRequestScreen>(find.byType(DemoRequestScreen))
            .branchId,
        'gachibowli',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      final Finder violin = find.descendant(
        of: detail,
        matching: find.widgetWithText(CourseCard, 'Violin'),
      );
      await tester.ensureVisible(violin);
      await tester.tap(violin);
      await tester.pumpAndSettle();
      expect(find.byType(CourseDetailScreen), findsOneWidget);

      await tester.binding.handlePopRoute(); // → event detail
      await tester.pumpAndSettle();
      expect(detail, findsOneWidget);
      await tester.binding.handlePopRoute(); // → Events
      await tester.pumpAndSettle();
      expect(detail, findsNothing);
      expect(find.text('Events'), findsWidgets);
      await tester.binding.handlePopRoute(); // → Community Hub (Events tab)
      await tester.pumpAndSettle();
      expect(find.text('Community Hub'), findsOneWidget);
      await tester.binding.handlePopRoute(); // → Home
      await tester.pumpAndSettle();
      expect(find.text(GuestHomeScreen.heroTitle), findsOneWidget);
    });

    testWidgets('Community → event opens in Events; Back returns to '
        'Community', (tester) async {
      setViewport(tester, logical: const Size(412, 2400));
      AcademyEvent? opened;
      await tester.pumpWidget(
        host(
          CommunityScreen(
            repository: const BundledCommunityRepository(<CommunityPost>[]),
            events: const BundledEventRepository(mixedEvents),
            today: today,
            onEventSelected: (e) => opened = e,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Sabhas & Events'), findsOneWidget);
      await tester.tap(find.byType(EventCard).first);
      expect(opened?.id, 'pub-sabha');
    });
  });

  group('Layout', () {
    for (final Size size in <Size>[
      const Size(360, 800),
      const Size(402, 874),
    ]) {
      for (final double scale in <double>[1, 1.3, 2]) {
        testWidgets('${size.width.toInt()} dp at text ×$scale', (tester) async {
          setViewport(tester, logical: size);
          for (final ContentPolicy policy in <ContentPolicy>[
            ContentPolicy.presentation,
            ContentPolicy.review,
          ]) {
            for (final Widget w in <Widget>[
              EventsScreen(onBookDemo: () {}, today: today),
              CommunityScreen(onBookDemo: () {}, onViewEvents: () {}),
              EventDetailScreen(
                event: EventCatalog.events.first,
                onBack: () {},
                onBookDemo: () {},
                onCourseSelected: (_) {},
                onBranchSelected: (_) {},
              ),
            ]) {
              await tester.pumpWidget(host(w, policy: policy, scale: scale));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '$w $policy');
            }
          }
        });
      }
    }
  });
}
