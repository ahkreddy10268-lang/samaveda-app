import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hemanthreddy/core/content/audience.dart';
import 'package:hemanthreddy/core/content/media_ref.dart';
import 'package:hemanthreddy/core/content/pending.dart';
import 'package:hemanthreddy/core/theme/app_theme.dart';
import 'package:hemanthreddy/features/community/data/community_repository.dart';
import 'package:hemanthreddy/features/community/domain/community_post.dart';
import 'package:hemanthreddy/features/community/presentation/community_screen.dart';
import 'package:hemanthreddy/features/events/data/event_catalog.dart';
import 'package:hemanthreddy/features/events/data/event_repository.dart';
import 'package:hemanthreddy/features/events/domain/academy_event.dart';
import 'package:hemanthreddy/features/events/presentation/event_detail_screen.dart';
import 'package:hemanthreddy/features/events/presentation/widgets/event_card.dart';
import 'package:hemanthreddy/features/guest_home/presentation/widgets/course_card.dart';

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
    testWidgets('Community: empty state, See events and About us, members '
        'card', (tester) async {
      setViewport(tester, logical: const Size(412, 1400));
      int events = 0;
      int about = 0;
      await tester.pumpWidget(
        host(
          CommunityScreen(
            onBookDemo: () {},
            onViewEvents: () => events++,
            onAbout: () => about++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Community highlights coming soon'), findsOneWidget);
      expect(find.textContaining('Testchild Twenty'), findsNothing);
      expect(find.textContaining('Testchild Five'), findsNothing);
      expect(find.text(CommunityScreen.membersTitle), findsOneWidget);
      expect(draftLabel, findsNothing);
      await tester.tap(find.text('See events'));
      await tester.tap(find.text('About us'));
      expect((events, about), (1, 1));
    });
  });

  group('Events with published content', () {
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

  group('Review builds (Figma samples as Draft)', () {});

  group('App navigation', () {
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
