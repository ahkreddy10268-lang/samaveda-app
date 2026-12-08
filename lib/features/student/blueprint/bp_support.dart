import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../discover/discover_routes.dart';
import 'bp_kit.dart';
import 'bp_shell.dart';

/// Blueprint sections 12 (Support Center, 29 frames) and 13 (Help &
/// Feedback, 16 frames). Ticket threads, FAQ answers, phone numbers and
/// emails are synthetic samples (preview only) — the academy has not
/// approved a support channel, so real builds point to the branches (D65).
///
/// Figma defects handled (D68): the dialog frames `12542:75585`,
/// `12542:75626`, `12542:75664`, `12542:75699` and the threads in
/// `12526:89445` / `12526:89230` carry another product's content (portal
/// 403s, database migrations, "Julian V."). Only their dialog wording is
/// used; threads show ticket #TKT-1042 from the surrounding frames.

bool _sample(BuildContext c) => StudentScope.of(c).data.synthetic;

/// Tickets and feedback exist only for a student with history (D70).
bool _history(BuildContext c) => StudentScope.of(c).data.history;

void _toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

const List<String> _categories = <String>[
  'Course Related',
  'Attendance',
  'Fees & Payments',
  'Technical Issues',
  'Certificates',
  'Account & Login',
  'Assignments',
  'General',
];

typedef _Ticket = (
  String id,
  String prio,
  String title,
  String cat,
  String status,
  String when,
);

const List<_Ticket> _tickets = <_Ticket>[
  (
    '#TKT-1042',
    'High',
    'Timing clash for Violin Level-2 batch',
    'Course Related',
    'Open',
    'Today',
  ),
  (
    '#TKT-1040',
    'Medium',
    'Unable to access Practice Studio resources',
    'Technical',
    'Pending',
    'Yesterday',
  ),
  (
    '#TKT-1039',
    'Low',
    'Fee receipt not generated for Dec installment',
    'Fee Related',
    'Resolved',
    '3 days ago',
  ),
  (
    '#TKT-1032',
    'Medium',
    'Certificate request for Carnatic Vocal Level 1',
    'Certification',
    'Resolved',
    '1 week ago',
  ),
];

const List<(String, String)> _faqs = <(String, String)>[
  ('How do I change my batch timing?', 'Attendance & schedule'),
  ('What is the attendance policy?', 'Attendance'),
  ('How do I download certificates?', 'Certificates'),
  ('What if I miss a class?', 'Classes'),
  ('How to request a leave of absence?', 'Attendance'),
];

/// Figma `Support / Center` (`12475:16068`).
class SupportCenter extends StatelessWidget {
  const SupportCenter({super.key});

  @override
  Widget build(BuildContext context) {
    final bool sample = _sample(context);
    return BpPage(
      title: 'Support Center',
      trailing: IconButton(
        tooltip: 'Search help',
        onPressed: () => bpOpen(context, const SupportSearch()),
        icon: const Icon(LucideIcons.search, color: Bp.maroon),
      ),
      children: <Widget>[
        Row(
          children:
              <Widget>[
                    for (final (IconData i, String l)
                        in const <(IconData, String)>[
                          (LucideIcons.messageCircle, 'WhatsApp'),
                          (LucideIcons.phone, 'Call Us'),
                          (LucideIcons.mail, 'Email'),
                        ])
                      Expanded(
                        child: BpCard(
                          radius: 12,
                          padding: 12,
                          onTap: () => sample
                              ? showContactOptions(context)
                              : DiscoverRoutes.branches(context),
                          child: Column(
                            children: <Widget>[
                              Icon(i, color: Bp.maroon),
                              const SizedBox(height: 6),
                              Text(l, style: Bp.sans(12, weight: Bp.semi)),
                            ],
                          ),
                        ),
                      ),
                  ]
                  .expand((Widget w) => <Widget>[w, const SizedBox(width: 8)])
                  .toList()
                ..removeLast(),
        ),
        if (!sample)
          Text(
            'The academy has not set up in-app support yet. Visit or call your branch for help.',
            style: Bp.sans(12, color: Bp.muted),
          ),
        BpSectionTitle(
          'My Tickets Summary',
          action: 'View All >',
          onAction: () => bpOpen(context, const MyTickets()),
        ),
        if (_history(context)) ...<Widget>[
          BpCard(
            sand: true,
            child: Row(
              children: <Widget>[
                for (final String s in const <String>[
                  'Open (2)',
                  'Pending (1)',
                  'Resolved (5)',
                ])
                  Expanded(
                    child: Text(
                      s,
                      textAlign: TextAlign.center,
                      style: Bp.sans(12, weight: Bp.semi),
                    ),
                  ),
              ],
            ),
          ),
          BpMenuItem(
            icon: LucideIcons.ticket,
            label: '#TKT-1042 · Timing clash for Violin Level-2 batch',
            trailing: BpBadge.status('Open'),
            onTap: () => bpOpen(context, const TicketDetail()),
          ),
        ] else
          Text('No tickets yet.', style: Bp.sans(12, color: Bp.muted)),
        BpSectionTitle(
          'Browse by Category',
          action: 'View All',
          onAction: () => bpOpen(context, const FaqCategories()),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String c in _categories.take(6))
              ActionChip(
                label: Text(c, style: Bp.sans(12, weight: Bp.semi)),
                backgroundColor: Bp.white,
                side: const BorderSide(color: Bp.border),
                onPressed: () => bpOpen(context, const FaqCategories()),
              ),
          ],
        ),
        if (sample)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Bp.lateFill,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Academy Closed on 26 Jan — Republic Day. Support resumes 27 Jan.',
                  style: Bp.sans(12, weight: Bp.semi),
                ),
                Text('Posted 2 days ago', style: Bp.sans(10, color: Bp.muted)),
              ],
            ),
          ),
        const BpSectionTitle('Frequently Asked Questions'),
        for (final (String q, String _) in _faqs)
          BpMenuItem(
            icon: LucideIcons.circleHelp,
            label: q,
            onTap: () => bpOpen(context, FaqArticle(question: q)),
          ),
        BpButton(
          'Raise a Ticket',
          onPressed: () => bpAct(
            context,
            action: 'Raising a support ticket',
            simulate: () => bpOpen(context, const RaiseTicket()),
          ),
        ),
        BpButton(
          'Contact Support',
          outlined: true,
          onPressed: () => bpOpen(context, const ContactSupport()),
        ),
      ],
    );
  }
}

/// Figma `Support / Sheet — Contact Options` (`12526:89389`).
Future<void> showContactOptions(BuildContext context) => showBpSheet<void>(
  context,
  title: 'Get in Touch',
  children: (BuildContext s) => <Widget>[
    for (final (IconData i, String l, String d)
        in const <(IconData, String, String)>[
          (
            LucideIcons.messageCircle,
            'WhatsApp',
            'Instantly chat with an agent',
          ),
          (
            LucideIcons.phone,
            'Call Us',
            'Speak directly with academic support',
          ),
          (
            LucideIcons.mail,
            'Email Support',
            'Get an email response within 1 hour',
          ),
          (LucideIcons.mapPin, 'Visit Branch', 'Find nearest Academy campus'),
        ])
      BpSheetAction(
        icon: i,
        label: '$l — $d',
        onTap: () {
          Navigator.pop(s);
          l == 'Visit Branch'
              ? DiscoverRoutes.branches(context)
              : _toast(context, 'Preview: sample contact — nothing is opened.');
        },
      ),
    const SizedBox(height: 8),
    BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(s)),
  ],
);

/// Figma `Support / Contact Support` (`12526:87645`).
class ContactSupport extends StatelessWidget {
  const ContactSupport({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_sample(context)) {
      return BpPage(
        title: 'Contact Support',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.headset,
            title: 'Contact your branch',
            message: 'The academy has not published support phone numbers or email yet. Your branch can help with classes, fees and the app.',
            primary: 'Visit Branch',
            onPrimary: () => DiscoverRoutes.branches(context),
          ),
        ],
      );
    }
    return BpPage(
      title: 'Contact Support',
      children: <Widget>[
        for (final (IconData i, String t, String d, String a)
            in const <(IconData, String, String, String)>[
              (
                LucideIcons.messageCircle,
                'WhatsApp',
                'Replies within 1 hour',
                'Chat Now',
              ),
              (
                LucideIcons.phone,
                'Call Hotline',
                '+91 40 1234 5678 • Mon-Sat 9-6',
                'Call',
              ),
              (
                LucideIcons.mail,
                'Email Support',
                'support@saamaveda.academy • 24hr response',
                'Email',
              ),
              (
                LucideIcons.mapPin,
                'Visit Branch',
                'Gachibowli Campus, Hyd',
                'Get Directions',
              ),
            ])
          BpMenuItem(
            icon: i,
            label: t,
            description: d,
            trailing: TextButton(
              onPressed: () => a == 'Get Directions'
                  ? DiscoverRoutes.branches(context)
                  : _toast(
                      context,
                      'Preview: sample contact — nothing is opened.',
                    ),
              child: Text(
                a,
                style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
              ),
            ),
          ),
        const BpTitledCard(
          title: 'Support Hours',
          children: <Widget>[
            Text(
              'Standard support desk operates Monday through Saturday, 9:00 AM to 6:00 PM IST. Standard queries are processed during working hours.',
            ),
            Text(
              'Emergency Academic queries: For offline issues outside official windows, please coordinate directly with your class mentors.',
            ),
          ],
        ),
      ],
    );
  }
}

/// Figma `Support / FAQ Categories` (`12526:87845`).
class FaqCategories extends StatelessWidget {
  const FaqCategories({super.key});

  @override
  Widget build(BuildContext context) {
    final bool sample = _sample(context);
    const List<String> counts = <String>[
      '14',
      '8',
      '12',
      '9',
      '6',
      '11',
      '15',
      '21',
    ];
    return BpPage(
      title: 'FAQs',
      children: <Widget>[
        Text('Browse by Category', style: Bp.serif(22)),
        Text(
          'Find step-by-step documentation on popular questions.',
          style: Bp.sans(14, color: Bp.muted),
        ),
        if (!sample)
          const BpEmpty(
            icon: LucideIcons.bookOpen,
            title: 'FAQs not published yet',
            message: 'The academy has not published help articles yet.',
          )
        else
          for (int i = 0; i < _categories.length; i++)
            BpMenuItem(
              icon: LucideIcons.folder,
              label: _categories[i],
              description: '${counts[i]} articles',
              onTap: () => bpOpen(
                context,
                const FaqArticle(question: 'How do I change my batch timing?'),
              ),
            ),
      ],
    );
  }
}

/// Figma `Support / FAQ Article` (`12526:86908`).
class FaqArticle extends StatefulWidget {
  const FaqArticle({super.key, required this.question});

  final String question;

  @override
  State<FaqArticle> createState() => _FaqArticleState();
}

class _FaqArticleState extends State<FaqArticle> {
  bool? _helpful;

  @override
  Widget build(BuildContext context) {
    if (!_sample(context)) {
      return const BpPage(
        title: 'Help Article',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.bookOpen,
            title: 'Article not published yet',
            message: 'The academy has not published this help article yet. Your branch can answer this question.',
          ),
        ],
      );
    }
    return BpPage(
      title: 'Help Article',
      children: <Widget>[
        Text(
          'Attendance & schedule',
          style: Bp.sans(12, weight: Bp.semi, color: Bp.goldInk),
        ),
        Text(widget.question, style: Bp.serif(24)),
        Text(
          'Students at SaMaVeDa Music Academy can request batch timing changes directly through the support module. Due to strict mentor-to-student ratios, changes are subject to slot availability in target batches.',
          style: Bp.sans(14),
        ),
        Text('To request a shift:', style: Bp.sans(14, weight: Bp.semi)),
        Text(
          '• Navigate to the Support Center home screen.\n• Tap on "Create Ticket" under Support Tickets.\n• Select "Batch Timing Change" as the category.\n• Enter your preferred slot & submit.',
          style: Bp.sans(14),
        ),
        BpCard(
          sand: true,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Was this helpful?',
                  style: Bp.sans(14, weight: Bp.semi),
                ),
              ),
              IconButton(
                tooltip: 'Helpful',
                onPressed: () => setState(() => _helpful = true),
                icon: Icon(
                  LucideIcons.thumbsUp,
                  color: _helpful == true ? Bp.success : Bp.muted,
                ),
              ),
              Text(_helpful == true ? '143' : '142'),
              IconButton(
                tooltip: 'Not helpful',
                onPressed: () => setState(() => _helpful = false),
                icon: Icon(
                  LucideIcons.thumbsDown,
                  color: _helpful == false ? Bp.danger : Bp.muted,
                ),
              ),
              Text(_helpful == false ? '9' : '8'),
            ],
          ),
        ),
        const BpSectionTitle('Related Articles'),
        for (final (String q, String _) in _faqs.skip(1).take(2))
          BpMenuItem(
            icon: LucideIcons.circleHelp,
            label: q,
            onTap: () => bpOpen(context, FaqArticle(question: q)),
          ),
      ],
    );
  }
}

/// Figma `Support / Search Results` (`12526:87045`) and `No Results`
/// (`12526:87559`).
class SupportSearch extends StatefulWidget {
  const SupportSearch({super.key});

  @override
  State<SupportSearch> createState() => _SupportSearchState();
}

class _SupportSearchState extends State<SupportSearch> {
  String _q = 'batch timing';
  int _tab = 0;

  static const List<(String, String, String)> _results =
      <(String, String, String)>[
        (
          'How do I change my batch timing?',
          'Students can request batch shifts through the ticket form. Subject to availability...',
          'Schedule',
        ),
        (
          'Violin Level 1 Batch Timing List',
          'Check the master schedule of all active Violin Level 1 timings across Gachibowli...',
          'Classes',
        ),
        (
          'Missed class policy and makeup sessions',
          'If you miss your scheduled batch, you may attend an alternative batch session...',
          'Policy',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final List<(String, String, String)> hits = !_sample(context)
        ? const <(String, String, String)>[]
        : _results
              .where(
                (r) => _q
                    .split(' ')
                    .any(
                      (String w) =>
                          w.isNotEmpty &&
                          '${r.$1} ${r.$2}'.toLowerCase().contains(
                            w.toLowerCase(),
                          ),
                    ),
              )
              .toList();
    return BpPage(
      title: 'Search Results',
      children: <Widget>[
        TextFormField(
          initialValue: _q,
          onChanged: (String v) => setState(() => _q = v),
          decoration: InputDecoration(
            prefixIcon: const Icon(LucideIcons.search, size: 18),
            filled: true,
            fillColor: Bp.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        BpChips(
          labels: const <String>['Articles', 'Tickets (0)'],
          selected: _tab,
          onSelected: (int i) => setState(() => _tab = i),
        ),
        if (_tab == 1 || hits.isEmpty) ...<Widget>[
          BpEmpty(
            icon: LucideIcons.searchX,
            title: 'No Results Found',
            message: "We couldn't find any FAQs matching your query. Try checking for typos or searching other keywords.",
          ),
          if (_sample(context)) ...<Widget>[
            const BpSectionTitle('Popular Topics'),
            for (final String t in const <String>[
              'How to download Fee Receipt?',
              'Class attendance policy guidelines',
              'Technical issues with login credentials',
              'Where is Gachibowli campus?',
            ])
              BpMenuItem(
                icon: LucideIcons.trendingUp,
                label: t,
                onTap: () => bpOpen(context, FaqArticle(question: t)),
              ),
          ],
        ] else ...<Widget>[
          Text(
            '${hits.length} articles found',
            style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
          ),
          for (final (String t, String d, String tag) in hits)
            BpCard(
              onTap: () => bpOpen(context, FaqArticle(question: t)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(t, style: Bp.sans(14, weight: Bp.semi)),
                  Text(d, style: Bp.sans(12, color: Bp.muted)),
                  const SizedBox(height: 6),
                  BpBadge(tag, fill: Bp.sand, color: Bp.goldInk),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Figma `Support / My Tickets` (`12526:86733`) or `No Tickets`
/// (`12526:87498`), with `Sheet — Filter Tickets` and `Sheet — Sort
/// Tickets`.
class MyTickets extends StatefulWidget {
  const MyTickets({super.key});

  @override
  State<MyTickets> createState() => _MyTicketsState();
}

class _MyTicketsState extends State<MyTickets> {
  static const List<String> _f = <String>['All', 'Open', 'Pending', 'Resolved'];
  int _sel = 0;
  bool _newest = true;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final bool sample = _history(context);
    List<_Ticket> rows = sample
        ? _tickets
              .where(
                (t) =>
                    (_sel == 0 || t.$5 == _f[_sel]) &&
                    (_q.isEmpty ||
                        t.$3.toLowerCase().contains(_q.toLowerCase())),
              )
              .toList()
        : const <_Ticket>[];
    if (!_newest) rows = rows.reversed.toList();
    return BpPage(
      title: 'My Tickets',
      gap: 12,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Filter tickets',
            onPressed: _filter,
            icon: const Icon(LucideIcons.listFilter, color: Bp.maroon),
          ),
          IconButton(
            tooltip: 'Sort tickets',
            onPressed: _sort,
            icon: const Icon(LucideIcons.arrowUpDown, color: Bp.maroon),
          ),
        ],
      ),
      children: <Widget>[
        BpSearchField(
          hint: 'Search tickets...',
          onChanged: (String v) => setState(() => _q = v),
        ),
        BpChips(
          labels: _f,
          selected: _sel,
          onSelected: (int i) => setState(() => _sel = i),
        ),
        if (rows.isEmpty)
          BpEmpty(
            icon: LucideIcons.ticket,
            title: 'No Tickets Yet',
            message: "You haven't raised any support tickets. Need help? Create a new ticket below.",
            primary: 'Create a Ticket',
            onPrimary: () => bpAct(
              context,
              action: 'Raising a support ticket',
              simulate: () => bpOpen(context, const RaiseTicket()),
            ),
            link: 'Browse FAQs instead',
            onLink: () => bpOpen(context, const FaqCategories()),
          )
        else if (sample)
          for (final (
                String id,
                String prio,
                String title,
                String cat,
                String status,
                String ago,
              )
              in rows)
            BpCard(
              onTap: () => bpOpen(
                context,
                status == 'Resolved'
                    ? const TicketResolved()
                    : status == 'Pending'
                    ? const TicketDetail(pending: true)
                    : const TicketDetail(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        id,
                        style: Bp.sans(12, weight: Bp.bold, color: Bp.goldInk),
                      ),
                      const SizedBox(width: 8),
                      BpBadge.status(prio),
                      const Spacer(),
                      BpBadge.status(status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(title, style: Bp.sans(14, weight: Bp.semi)),
                  Text('$cat • $ago', style: Bp.sans(12, color: Bp.muted)),
                ],
              ),
            ),
        if (sample)
          BpButton(
            'Raise a Ticket',
            onPressed: () => bpOpen(context, const RaiseTicket()),
          ),
      ],
    );
  }

  Future<void> _filter() => showBpSheet<void>(
    context,
    title: 'Filter Tickets',
    children: (BuildContext s) {
      int st = _sel == 0 ? 0 : _sel - 1;
      int pr = 1;
      return <Widget>[
        StatefulBuilder(
          builder: (BuildContext c, StateSetter set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Status',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
              const SizedBox(height: 8),
              BpChips(
                labels: const <String>['Open', 'Pending', 'Resolved'],
                selected: st,
                onSelected: (int i) => set(() => st = i),
              ),
              const SizedBox(height: 16),
              Text(
                'Priority',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
              const SizedBox(height: 8),
              BpChips(
                labels: const <String>['High', 'Medium', 'Low'],
                selected: pr,
                onSelected: (int i) => set(() => pr = i),
              ),
              const SizedBox(height: 16),
              Text(
                'Category',
                style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
              ),
              const SizedBox(height: 8),
              Text('All Categories', style: Bp.sans(14, weight: Bp.semi)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        BpButton(
          'Apply Filters',
          onPressed: () {
            setState(() => _sel = st + 1);
            Navigator.pop(s);
          },
        ),
        const SizedBox(height: 8),
        BpButton(
          'Reset All Filters',
          outlined: true,
          onPressed: () {
            setState(() => _sel = 0);
            Navigator.pop(s);
          },
        ),
      ];
    },
  );

  Future<void> _sort() => showBpSheet<void>(
    context,
    title: 'Sort By',
    children: (BuildContext s) => <Widget>[
      for (final String o in const <String>[
        'Newest First',
        'Oldest First',
        'Priority (High to Low)',
        'Priority (Low to High)',
        'Recently Updated',
      ])
        BpSheetAction(
          icon: LucideIcons.arrowUpDown,
          label: o,
          onTap: () {
            setState(() => _newest = o != 'Oldest First');
            Navigator.pop(s);
          },
        ),
    ],
  );
}

/// Figma `Support / Raise Ticket` (`12503:74979`) with `Sheet — Category`,
/// `Sheet — Priority`, `Sheet — Attachments`, `Dialog — Upload Failed`
/// and `Dialog — Discard Draft`, then `Review Ticket` (`12541:75238`).
class RaiseTicket extends StatefulWidget {
  const RaiseTicket({super.key});

  @override
  State<RaiseTicket> createState() => _RaiseTicketState();
}

class _RaiseTicketState extends State<RaiseTicket> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  String? _category;
  String _priority = 'Medium';
  String? _file;
  bool _uploadFailedOnce = false;

  bool get _dirty =>
      _subject.text.isNotEmpty || _desc.text.isNotEmpty || _category != null;

  @override
  void dispose() {
    _subject.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    String picked = _category ?? _categories.first;
    final String? v = await showBpSheet<String>(
      context,
      title: 'Select Category',
      children: (BuildContext s) => <Widget>[
        StatefulBuilder(
          builder: (BuildContext c, StateSetter set) => Column(
            children: <Widget>[
              for (final String cat in _categories) ...<Widget>[
                BpOptionCard(
                  title: cat,
                  selected: picked == cat,
                  onTap: () => set(() => picked = cat),
                ),
                const SizedBox(height: 8),
              ],
              BpButton(
                'Confirm Selection',
                onPressed: () => Navigator.pop(s, picked),
              ),
            ],
          ),
        ),
      ],
    );
    if (v != null) setState(() => _category = v);
  }

  Future<void> _pickPriority() async {
    final String? v = await showBpSheet<String>(
      context,
      title: 'Select Priority',
      children: (BuildContext s) => <Widget>[
        for (final (String p, String d) in const <(String, String)>[
          ('High', 'Urgent issues requiring immediate attention'),
          ('Medium', 'Standard issues, response within 24 hours'),
          ('Low', 'General queries, non-urgent'),
        ]) ...<Widget>[
          BpOptionCard(
            title: p,
            subtitle: d,
            selected: _priority == p,
            onTap: () => Navigator.pop(s, p),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
    if (v != null) setState(() => _priority = v);
  }

  Future<void> _attach() async {
    final String? how = await showBpSheet<String>(
      context,
      title: 'Add Attachment',
      children: (BuildContext s) => <Widget>[
        for (final (IconData i, String l) in const <(IconData, String)>[
          (LucideIcons.camera, 'Take Photo'),
          (LucideIcons.image, 'Choose from Gallery'),
          (LucideIcons.fileUp, 'Upload Document'),
        ])
          BpSheetAction(icon: i, label: l, onTap: () => Navigator.pop(s, l)),
        const SizedBox(height: 8),
        BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(s)),
      ],
    );
    if (how == null || !mounted) return;
    if (!_uploadFailedOnce) {
      _uploadFailedOnce =
          true; // Preview: the first upload shows the failure dialog.
      final bool retry = await showBpDialog(
        context,
        icon: LucideIcons.cloudAlert,
        danger: true,
        title: 'Upload Failed',
        message: 'The file could not be uploaded. Please check your connection or try a smaller file (max 10MB).',
        confirm: 'Try Again',
      );
      if (!retry) return;
    }
    setState(() => _file = 'schedule_screenshot.png');
  }

  Future<void> _leave() async {
    final NavigatorState nav = Navigator.of(context);
    final bool discard = await showBpDialog(
      context,
      icon: LucideIcons.fileX,
      title: 'Discard Draft?',
      message: 'You have unsaved changes. Are you sure you want to leave without saving?',
      confirm: 'Discard',
      cancel: 'Keep Editing',
    );
    if (discard) nav.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (bool did, _) {
      if (!did) _leave();
    },
    child: BpPage(
      title: 'Raise a Ticket',
      children: <Widget>[
        Form(
          key: _form,
          onChanged: () => setState(() {}),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BpSelectField(
                label: 'Category',
                required: true,
                value: _category ?? 'Select category',
                placeholder: _category == null,
                onTap: _pickCategory,
              ),
              const SizedBox(height: 16),
              BpTextField(
                label: 'Subject',
                required: true,
                controller: _subject,
                hint: 'Brief description of your issue',
                validator: (String? v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a subject' : null,
              ),
              const SizedBox(height: 16),
              BpTextField(
                label: 'Description',
                required: true,
                controller: _desc,
                hint: 'Provide details about your issue...',
                maxLines: 4,
                validator: (String? v) =>
                    (v ?? '').trim().isEmpty ? 'Describe your issue' : null,
              ),
              const SizedBox(height: 16),
              BpSelectField(
                label: 'Priority',
                value: _priority,
                onTap: _pickPriority,
              ),
              const SizedBox(height: 16),
              BpCard(
                radius: 12,
                onTap: _attach,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      LucideIcons.paperclip,
                      size: 16,
                      color: Bp.maroon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _file ?? 'Attach Screenshot (optional)',
                        style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text('Branch: Gachibowli', style: Bp.sans(12, color: Bp.muted)),
            ],
          ),
        ),
        if (_category == null && _subject.text.isNotEmpty)
          Text('Choose a category.', style: Bp.sans(12, color: Bp.danger)),
        BpButton(
          'Submit Ticket',
          onPressed: () {
            if (!_form.currentState!.validate() || _category == null) {
              return setState(() {});
            }
            bpOpen(
              context,
              ReviewTicket(
                category: _category!,
                subject: _subject.text.trim(),
                description: _desc.text.trim(),
                priority: _priority,
                file: _file,
              ),
            );
          },
        ),
        Text(
          'We typically respond within 24 hours',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    ),
  );
}

/// Figma `Support / Review Ticket` (`12541:75238`) with `Dialog — Submit
/// Ticket`, then `Ticket Submitted` or (preview rule: subject containing
/// "fail") `Ticket Failed`.
class ReviewTicket extends StatelessWidget {
  const ReviewTicket({
    super.key,
    required this.category,
    required this.subject,
    required this.description,
    required this.priority,
    this.file,
  });

  final String category;
  final String subject;
  final String description;
  final String priority;
  final String? file;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Review Ticket',
    children: <Widget>[
      BpBadge(category, fill: Bp.sand, color: Bp.goldInk, size: 12),
      BpTitledCard(
        title: 'Ticket Preview',
        children: <Widget>[
          Text(subject, style: Bp.sans(14, weight: Bp.bold)),
          Text('Description', style: Bp.sans(12, color: Bp.muted)),
          Text(description, style: Bp.sans(14)),
          BpKeyValue('Priority', priority),
          const BpKeyValue('Branch', 'Gachibowli'),
          if (file != null) BpKeyValue('Attachment (1)', '$file • 340 KB'),
        ],
      ),
      Text(
        'Please verify the details before submitting.',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
      BpButton(
        'Submit Ticket',
        onPressed: () async {
          final bool ok = await showBpDialog(
            context,
            icon: LucideIcons.send,
            title: 'Submit Ticket?',
            message: 'Your ticket will be sent to our support team. You will receive updates via notifications.',
            confirm: 'Submit',
          );
          if (!ok || !context.mounted) return;
          final bool fail = subject.toLowerCase().contains('fail');
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => fail
                  ? BpPage(
                      title: 'Submission Error',
                      children: <Widget>[
                        Builder(
                          builder: (BuildContext c) => BpResultView(
                            success: false,
                            title: 'Submission Failed',
                            message: "We couldn't submit your ticket. Please check your internet connection and try again.",
                            primary: 'Try Again',
                            onPrimary: () => Navigator.of(c).maybePop(),
                            secondary: 'Save as Draft',
                            onSecondary: () {
                              Navigator.of(c).maybePop();
                              _toast(
                                c,
                                'Preview: draft kept on this screen only.',
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : BpPage(
                      title: 'Ticket Confirmation',
                      children: <Widget>[
                        Builder(
                          builder: (BuildContext c) => BpResultView(
                            success: true,
                            title: 'Ticket Submitted!',
                            message: 'Preview: nothing was sent. Your ticket #TKT-1048 has been created. We typically respond within 24 hours.',
                            detailsTitle: 'Ticket Details',
                            details: <(String, String)>[
                              ('Category', category),
                              ('Priority', priority),
                              ('Subject', subject),
                            ],
                            primary: 'View My Tickets',
                            onPrimary: () => Navigator.of(c).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => const MyTickets(),
                              ),
                            ),
                            secondary: 'Back to Support',
                            onSecondary: () => Navigator.of(c).maybePop(),
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
      BpButton(
        'Edit Ticket',
        outlined: true,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.who,
    required this.time,
    required this.text,
    this.mine = false,
  });

  final String who;
  final String time;
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mine ? Bp.maroon : Bp.white,
        borderRadius: BorderRadius.circular(16),
        border: mine ? null : Border.all(color: Bp.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$who • $time',
            style: Bp.sans(
              10,
              weight: Bp.semi,
              color: mine ? Bp.gold : Bp.goldInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: Bp.sans(14, color: mine ? Bp.white : Bp.ink)),
        ],
      ),
    ),
  );
}

/// Figma `Support / Ticket Detail` (`12526:86850`), `Ticket Pending`
/// (`12526:89445`) and `Ticket Reply` (`12526:89230`), with `Dialog —
/// Close Ticket` → `Ticket Closed` (`12541:75304`) and `Attachment
/// Preview` (`12526:87808`).
class TicketDetail extends StatefulWidget {
  const TicketDetail({super.key, this.pending = false});

  final bool pending;

  @override
  State<TicketDetail> createState() => _TicketDetailState();
}

class _TicketDetailState extends State<TicketDetail> {
  final TextEditingController _reply = TextEditingController();
  final List<String> _sent = <String>[];

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    final bool ok = await showBpDialog(
      context,
      icon: LucideIcons.circleCheck,
      title: 'Close Ticket?',
      message: 'Are you sure you want to close this ticket? You can reopen it later if needed.',
      confirm: 'Close Ticket',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => BpPage(
          title: 'My Tickets',
          children: <Widget>[
            Builder(
              builder: (BuildContext c) => BpResultView(
                success: true,
                title: 'Ticket Closed',
                message: 'Ticket #TKT-1042 has been closed. If you need further help, you can reopen it within 7 days.',
                details: const <(String, String)>[
                  ('#TKT-1042 · Closed', 'Violin Level-2 Timing Issue'),
                ],
                primary: 'Back to My Tickets',
                onPrimary: () => Navigator.of(c).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Ticket #TKT-1042',
    titleSize: 24,
    trailing: TextButton(
      onPressed: _close,
      child: Text(
        'Close',
        style: Bp.sans(12, weight: Bp.bold, color: Bp.danger),
      ),
    ),
    bottom: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: 'Attach',
              onPressed: () => bpOpen(context, const AttachmentPreview()),
              icon: const Icon(LucideIcons.paperclip, color: Bp.maroon),
            ),
            Expanded(
              child: TextField(
                controller: _reply,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Write a reply...',
                  filled: true,
                  fillColor: Bp.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Send reply',
              onPressed: _send,
              icon: const Icon(LucideIcons.send, color: Bp.maroon),
            ),
          ],
        ),
      ),
    ),
    children: <Widget>[
      if (widget.pending)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Bp.lateFill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Awaiting your response — support team has replied',
            style: Bp.sans(12, weight: Bp.semi, color: Bp.late),
          ),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          BpBadge.status(widget.pending ? 'Pending' : 'Open'),
          const BpBadge('Medium Priority', fill: Bp.sand, color: Bp.goldInk),
          const BpBadge('Course Related', fill: Bp.sand, color: Bp.goldInk),
        ],
      ),
      Text(
        'Assigned to: Academic Support Team • Expected resolution: 48 hours',
        style: Bp.sans(12, color: Bp.muted),
      ),
      Text('Timing clash for Violin Level-2 batch', style: Bp.serif(20)),
      const _Bubble(
        who: 'You',
        time: '10:30 AM',
        text: 'Hi, I have a batch timing conflict. My Violin Level-2 batch clashes with my college lectures on Wednesdays.',
        mine: true,
      ),
      const _Bubble(
        who: 'Srinivas (Support)',
        time: '11:15 AM',
        text: 'Namaste! We can help move you to the Saturday morning batch (10 AM - 12 PM). Would that work for you?',
      ),
      if (!widget.pending)
        const _Bubble(
          who: 'You',
          time: '11:20 AM',
          text: 'Yes, Saturday morning works perfectly. Please transfer me to that batch.',
          mine: true,
        ),
      for (final String s in _sent)
        _Bubble(who: 'You', time: 'Now', text: s, mine: true),
    ],
  );

  void _send() {
    final String t = _reply.text.trim();
    if (t.isEmpty) return;
    bpAct(
      context,
      action: 'Replying to a ticket',
      simulate: () => setState(() {
        _sent.add(t);
        _reply.clear();
      }),
    );
  }
}

/// Figma `Support / Ticket Resolved` (`12526:87733`) with `Dialog — Reopen
/// Ticket` (`12542:75664`).
class TicketResolved extends StatelessWidget {
  const TicketResolved({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Ticket #TKT-1039',
    titleSize: 24,
    children: <Widget>[
      const Wrap(
        spacing: 8,
        children: <Widget>[
          BpBadge('Resolved', fill: Bp.successFill, color: Bp.success),
          BpBadge('Low Priority', fill: Bp.sand, color: Bp.goldInk),
          BpBadge('Fee Related', fill: Bp.sand, color: Bp.goldInk),
        ],
      ),
      Text('Payment deducted twice for Dec 2024 invoice', style: Bp.serif(20)),
      Text('Resolved on 15 Jan 2025', style: Bp.sans(12, color: Bp.success)),
      const BpSectionTitle('Conversation History'),
      const _Bubble(
        who: 'SaMaVeDa Music Academy Support',
        time: '15 Jan, 2:30 PM',
        text: 'The extra transaction amount of ₹4,500 has been rolled back and processed. It should reflect in your bank statement in 3-5 business days. Your transaction reference is TXN987213.',
      ),
      const _Bubble(
        who: 'You (Student)',
        time: '14 Jan, 11:00 AM',
        text: 'I tried to pay my December tuition fees, but the gateway showed a failure twice, even though my bank account got debited both times.',
        mine: true,
      ),
      BpButton(
        'Reopen Ticket',
        outlined: true,
        onPressed: () async {
          final bool ok = await showBpDialog(
            context,
            icon: LucideIcons.rotateCcw,
            title: 'Reopen Ticket?',
            message: 'This will reopen ticket #TKT-1039 and notify the support team.',
            confirm: 'Reopen',
          );
          if (ok && context.mounted) {
            await bpAct(
              context,
              action: 'Reopening a ticket',
              simulate: () =>
                  _toast(context, 'Preview: ticket reopened (sample).'),
            );
          }
        },
      ),
    ],
  );
}

/// Figma `Support / Attachment Preview` (`12526:87808`).
class AttachmentPreview extends StatelessWidget {
  const AttachmentPreview({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Attachment',
    children: <Widget>[
      Text(
        'fee_receipt_dec2024.pdf • 2.4 MB',
        style: Bp.sans(14, weight: Bp.semi),
      ),
      Container(
        height: 360,
        decoration: Bp.sandCard(12),
        child: const Center(
          child: Icon(LucideIcons.fileText, size: 64, color: Bp.maroon),
        ),
      ),
      BpButton(
        'Download',
        onPressed: () => bpAct(
          context,
          action: 'Downloading an attachment',
          simulate: () => _toast(context, 'Preview: nothing was saved.'),
        ),
      ),
    ],
  );
}

// ───────────────────────────── Help & Feedback ─────────────────────────────

/// Figma `Feedback / Help & Feedback` (`12475:16533`).
class HelpFeedback extends StatelessWidget {
  const HelpFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    final bool sample = _history(context);
    void go(Widget p, String a) =>
        bpAct(context, action: a, simulate: () => bpOpen(context, p));
    return BpPage(
      title: 'Help & Feedback',
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final (IconData i, String l, Widget p)
                in const <(IconData, String, Widget)>[
                  (
                    LucideIcons.messageSquare,
                    'Send Feedback',
                    FeedbackForm(kind: FeedbackKind.feedback),
                  ),
                  (LucideIcons.star, 'Rate App', RateApp()),
                  (
                    LucideIcons.bug,
                    'Report Issue',
                    FeedbackForm(kind: FeedbackKind.bug),
                  ),
                ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: BpCard(
                    radius: 12,
                    padding: 12,
                    onTap: () => go(p, l),
                    child: Column(
                      children: <Widget>[
                        Icon(i, color: Bp.maroon),
                        const SizedBox(height: 6),
                        Text(
                          l,
                          textAlign: TextAlign.center,
                          style: Bp.sans(12, weight: Bp.semi),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        BpMenuItem(
          icon: LucideIcons.smile,
          label: 'How is your experience?',
          description: 'Share your thoughts with our teachers...',
          onTap: () => go(
            const FeedbackForm(kind: FeedbackKind.feedback),
            'Sending feedback',
          ),
        ),
        BpMenuItem(
          icon: LucideIcons.lightbulb,
          label: 'Suggest a Feature',
          description: 'What should SaMaVeDa Music Academy build next?',
          onTap: () => go(
            const FeedbackForm(kind: FeedbackKind.feature),
            'Suggesting a feature',
          ),
        ),
        const BpSectionTitle('Support Documents'),
        for (final String d in const <String>[
          'Browse FAQs',
          'Getting Started Guide',
          'How to Use Practice Studio',
        ])
          BpMenuItem(
            icon: LucideIcons.bookOpen,
            label: d,
            onTap: () => bpOpen(context, const FaqCategories()),
          ),
        BpSectionTitle(
          'Recently Submitted',
          action: 'View All >',
          onAction: () => bpOpen(context, const FeedbackHistory()),
        ),
        if (sample) ...<Widget>[
          BpMenuItem(
            icon: LucideIcons.lightbulb,
            label: '#FB-2847 • Feature request',
            trailing: BpBadge.status('Pending'),
            onTap: () => bpOpen(context, const FeedbackDetail()),
          ),
          BpMenuItem(
            icon: LucideIcons.bug,
            label: '#FB-2846 • Bug report',
            trailing: BpBadge.status('Reviewed'),
            onTap: () => bpOpen(context, const FeedbackDetail()),
          ),
        ] else
          Text('Nothing submitted yet.', style: Bp.sans(12, color: Bp.muted)),
        const BpSectionTitle('Quick Links'),
        BpMenuItem(
          icon: LucideIcons.headset,
          label: 'Contact Academy',
          onTap: () => bpOpen(context, const ContactSupport()),
        ),
        BpMenuItem(
          icon: LucideIcons.history,
          label: 'Feedback History',
          onTap: () => bpOpen(context, const FeedbackHistory()),
        ),
        BpMenuItem(
          icon: LucideIcons.lifeBuoy,
          label: 'Support Center',
          onTap: () => bpOpen(context, const SupportCenter()),
        ),
        BpMenuItem(
          icon: LucideIcons.circleHelp,
          label: 'Help Center / FAQs',
          onTap: () => bpOpen(context, const FaqCategories()),
        ),
        if (sample)
          Text(
            'We typically respond to feedback within 48 hours. Support tickets are prioritized within 24 hours.',
            textAlign: TextAlign.center,
            style: Bp.sans(12, color: Bp.muted),
          ),
        Text(
          'Version 1.0.0',
          textAlign: TextAlign.center,
          style: Bp.sans(10, color: Bp.muted),
        ),
      ],
    );
  }
}

enum FeedbackKind { feedback, bug, feature }

/// Figma `Feedback / Send Feedback` (`12550:89004`), `Report Bug`
/// (`12550:89158`), `Feature Request` (`12550:89314`) with `Sheet —
/// Category`, `Sheet — Attachments`, `Dialog — Discard Draft`,
/// `Dialog — Submitted`, then `Submitted` / `Failed`.
class FeedbackForm extends StatefulWidget {
  const FeedbackForm({super.key, required this.kind});

  final FeedbackKind kind;

  @override
  State<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<FeedbackForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late String _category = switch (widget.kind) {
    FeedbackKind.feedback => 'UI/UX Suggestion',
    FeedbackKind.bug => 'App Crash',
    FeedbackKind.feature => 'Learning Tools',
  };
  String _priority = 'Medium';
  int _stars = 0;
  String? _file;
  bool _dirty = false;

  List<String> get _cats => switch (widget.kind) {
    FeedbackKind.feedback => const <String>[
      'UI/UX Suggestion',
      'Course Feedback',
      'General Feedback',
      'Teacher Feedback',
    ],
    FeedbackKind.bug => const <String>[
      'App Crash',
      'Display Issue',
      'Login Problem',
      'Slow Performance',
    ],
    FeedbackKind.feature => const <String>[
      'Learning Tools',
      'Practice Studio',
      'Communication',
      'Other',
    ],
  };

  List<(String, String, bool, int)> get _fields => switch (widget.kind) {
    FeedbackKind.feedback => const <(String, String, bool, int)>[
      ('Subject', 'Enter feedback subject', true, 1),
      ('Description', 'Provide details about your thoughts...', true, 4),
    ],
    FeedbackKind.bug => const <(String, String, bool, int)>[
      ('Description', 'What happened?', true, 3),
      ('Steps to Reproduce', '1. Go to... 2. Tap on... 3. See error', true, 3),
      ('Expected Result', 'What should have happened?', false, 2),
      ('Actual Result', 'What actually happened?', false, 2),
    ],
    FeedbackKind.feature => const <(String, String, bool, int)>[
      ('Feature Title', 'What is your suggestion?', true, 1),
      ('Description', 'Describe the feature in detail...', true, 4),
      ('Use Case', 'Describe how you would use this feature...', true, 3),
      ('Expected Benefit', 'How does this help you and others?', false, 2),
    ],
  };

  String get _title => switch (widget.kind) {
    FeedbackKind.feedback => 'Send Feedback',
    FeedbackKind.bug => 'Report a Bug',
    FeedbackKind.feature => 'Suggest a Feature',
  };

  Future<void> _leave() async {
    final NavigatorState nav = Navigator.of(context);
    final bool discard = await showBpDialog(
      context,
      icon: LucideIcons.fileX,
      title: 'Discard Draft?',
      message: "Your feedback hasn't been submitted. Are you sure you want to discard it?",
      confirm: 'Discard',
      cancel: 'Keep Editing',
    );
    if (discard) nav.pop();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    // Preview rule: a High-priority bug report shows the Failed frame.
    final bool fail = widget.kind == FeedbackKind.bug && _priority == 'High';
    await showBpDialog(
      context,
      icon: LucideIcons.circleCheck,
      title: 'Feedback Sent!',
      message: 'Preview: nothing was sent. Thank you for your feedback. Reference: #FB-2848.',
      confirm: 'View History',
      cancel: 'Close',
    );
    if (!mounted) return;
    setState(() => _dirty = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            FeedbackResult(success: !fail, category: _category, type: _title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_dirty,
    onPopInvokedWithResult: (bool did, _) {
      if (!did) _leave();
    },
    child: BpPage(
      title: _title,
      children: <Widget>[
        Form(
          key: _form,
          onChanged: () => setState(() => _dirty = true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BpSelectField(
                label: widget.kind == FeedbackKind.bug
                    ? 'Issue Category'
                    : 'Category',
                required: true,
                value: _category,
                onTap: () async {
                  final String? v = await showBpSheet<String>(
                    context,
                    title: 'Select Category',
                    children: (BuildContext s) => <Widget>[
                      for (final String c in _cats) ...<Widget>[
                        BpOptionCard(
                          title: c,
                          selected: c == _category,
                          onTap: () => Navigator.pop(s, c),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  );
                  if (v != null) setState(() => _category = v);
                },
              ),
              for (final (String l, String h, bool req, int lines)
                  in _fields) ...<Widget>[
                const SizedBox(height: 16),
                BpTextField(
                  label: l,
                  hint: h,
                  required: req,
                  maxLines: lines,
                  validator: req
                      ? (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter ${l.toLowerCase()}'
                            : null
                      : null,
                ),
              ],
              if (widget.kind == FeedbackKind.feedback) ...<Widget>[
                const SizedBox(height: 16),
                Text(
                  'Rate this area',
                  style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
                ),
                Row(
                  children: <Widget>[
                    for (int i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '$i stars',
                        onPressed: () => setState(() => _stars = i),
                        icon: Icon(
                          LucideIcons.star,
                          color: i <= _stars ? Bp.gold : Bp.chevron,
                        ),
                      ),
                  ],
                ),
              ],
              if (widget.kind == FeedbackKind.bug) ...<Widget>[
                const SizedBox(height: 16),
                Text(
                  'Priority',
                  style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
                ),
                const SizedBox(height: 8),
                BpChips(
                  labels: const <String>['Low', 'Medium', 'High'],
                  selected: <String>[
                    'Low',
                    'Medium',
                    'High',
                  ].indexOf(_priority),
                  onSelected: (int i) => setState(
                    () => _priority = <String>['Low', 'Medium', 'High'][i],
                  ),
                ),
              ],
              if (widget.kind != FeedbackKind.feature) ...<Widget>[
                const SizedBox(height: 16),
                BpCard(
                  radius: 12,
                  onTap: () async {
                    final String? v = await showBpSheet<String>(
                      context,
                      title: 'Add Attachment',
                      children: (BuildContext s) => <Widget>[
                        for (final (IconData i, String l)
                            in const <(IconData, String)>[
                              (LucideIcons.camera, 'Take Photo'),
                              (LucideIcons.image, 'Choose from Gallery'),
                              (LucideIcons.fileUp, 'Upload Document'),
                            ])
                          BpSheetAction(
                            icon: i,
                            label: l,
                            onTap: () => Navigator.pop(s, l),
                          ),
                      ],
                    );
                    if (v != null) {
                      setState(() => _file = 'screenshot.png (preview)');
                    }
                  },
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        LucideIcons.paperclip,
                        size: 16,
                        color: Bp.maroon,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _file ?? 'Attach Screenshot (optional)',
                          style: Bp.sans(14, weight: Bp.semi, color: Bp.maroon),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (widget.kind == FeedbackKind.bug) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  'Device Info: this phone · v1.0.0',
                  style: Bp.sans(12, color: Bp.muted),
                ),
              ],
            ],
          ),
        ),
        BpButton(switch (widget.kind) {
          FeedbackKind.feedback => 'Submit Feedback',
          FeedbackKind.bug => 'Submit Bug Report',
          FeedbackKind.feature => 'Submit Request',
        }, onPressed: _submit),
        Text(
          widget.kind == FeedbackKind.feature
              ? 'Popular suggestions are reviewed monthly'
              : 'Your feedback helps us improve the app',
          textAlign: TextAlign.center,
          style: Bp.sans(12, color: Bp.muted),
        ),
      ],
    ),
  );
}

/// Figma `Feedback / Submitted` (`12550:89456`) and `Failed` (`12550:89500`).
class FeedbackResult extends StatelessWidget {
  const FeedbackResult({
    super.key,
    required this.success,
    required this.category,
    required this.type,
  });

  final bool success;
  final String category;
  final String type;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Feedback',
    children: <Widget>[
      if (success)
        BpResultView(
          success: true,
          title: 'Feedback Submitted!',
          message: 'Preview: nothing was sent. Thank you for helping us improve the app. We review all feedback carefully.',
          detailsTitle: 'Submission Details',
          details: <(String, String)>[
            ('Category', category),
            ('Type', type),
            ('Reference', '#FB-2848'),
          ],
          primary: 'View Feedback History',
          onPrimary: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const FeedbackHistory()),
          ),
          secondary: 'Back to Help',
          onSecondary: () => Navigator.of(context).maybePop(),
        )
      else
        BpResultView(
          success: false,
          title: 'Submission Failed',
          message: "We couldn't submit your feedback. Please check your internet connection and try again.",
          primary: 'Try Again',
          onPrimary: () => Navigator.of(context).maybePop(),
          secondary: 'Back to Help & Feedback',
          onSecondary: () => Navigator.of(context).maybePop(),
        ),
    ],
  );
}

/// Figma `Feedback / Rate App` (`12550:91822`) with `Dialog — Rate Later`
/// → `Rating Thank You` (`12550:91941`).
class RateApp extends StatefulWidget {
  const RateApp({super.key});

  @override
  State<RateApp> createState() => _RateAppState();
}

class _RateAppState extends State<RateApp> {
  int _stars = 0;
  final Map<String, int> _detail = <String, int>{
    'Course Quality': 0,
    'App Performance': 0,
    'User Experience': 0,
    'Practice Tools': 0,
  };
  final TextEditingController _review = TextEditingController();

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Widget _row(int value, ValueChanged<int> on, {double size = 24}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (int i = 1; i <= 5; i++)
        IconButton(
          tooltip: '$i stars',
          visualDensity: VisualDensity.compact,
          onPressed: () => on(i),
          icon: Icon(
            LucideIcons.star,
            size: size,
            color: i <= value ? Bp.gold : Bp.chevron,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Rate SaMaVeDa Music Academy',
    children: <Widget>[
      Center(
        child: _row(_stars, (int v) => setState(() => _stars = v), size: 36),
      ),
      Text(
        _stars == 0 ? 'Tap a star to rate' : '$_stars of 5',
        textAlign: TextAlign.center,
        style: Bp.sans(12, color: Bp.muted),
      ),
      BpTitledCard(
        title: 'Detailed Feedback',
        children: <Widget>[
          for (final String k in _detail.keys)
            Row(
              children: <Widget>[
                Expanded(child: Text(k, style: Bp.sans(12))),
                _row(
                  _detail[k]!,
                  (int v) => setState(() => _detail[k] = v),
                  size: 16,
                ),
              ],
            ),
        ],
      ),
      BpTextField(
        label: 'Write a Review (optional)',
        controller: _review,
        hint: 'Tell us what you love or how we can improve your ragas practice...',
        maxLines: 3,
      ),
      BpButton(
        'Submit Rating',
        onPressed: _stars == 0
            ? null
            : () => bpAct(
                context,
                action: 'Rating the app',
                simulate: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => BpPage(
                      title: 'Rate SaMaVeDa Music Academy',
                      children: <Widget>[
                        Builder(
                          builder: (BuildContext c) => BpResultView(
                            success: true,
                            icon: LucideIcons.heart,
                            title: 'Thank You!',
                            message: 'Preview: nothing was sent. Your rating helps us improve the app for all students.',
                            details: <(String, String)>[
                              ('Rating', '$_stars of 5'),
                              if (_review.text.trim().isNotEmpty)
                                ('Review', '"${_review.text.trim()}"'),
                            ],
                            primary: 'Back to Help',
                            onPrimary: () => Navigator.of(c).maybePop(),
                            secondary: 'Edit Rating',
                            onSecondary: () => Navigator.of(c).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => const RateApp(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
      TextButton(
        onPressed: () async {
          final bool rate = await showBpDialog(
            context,
            icon: LucideIcons.star,
            title: 'Rate SaMaVeDa Music Academy',
            message: 'Would you like to rate your experience later? We will remind you next time.',
            confirm: 'Rate Now',
            cancel: 'Later',
          );
          if (!rate && context.mounted) Navigator.of(context).maybePop();
        },
        child: Text(
          'Maybe Later',
          style: Bp.sans(14, weight: Bp.semi, color: Bp.goldInk),
        ),
      ),
    ],
  );
}

/// Figma `Feedback / History` (`12550:91984`) or `Empty State`
/// (`12550:92400`).
class FeedbackHistory extends StatefulWidget {
  const FeedbackHistory({super.key});

  @override
  State<FeedbackHistory> createState() => _FeedbackHistoryState();
}

class _FeedbackHistoryState extends State<FeedbackHistory> {
  static const List<String> _f = <String>[
    'All',
    'Feedback',
    'Bug Reports',
    'Features',
    'Ratings',
  ];
  int _sel = 0;

  static const List<(String, String, String, String, String, String)> _rows =
      <(String, String, String, String, String, String)>[
        (
          '#FB-2847',
          '15 Jan 2025',
          'Course Feedback',
          'Reviewed',
          'Violin batch timing could be more flexible',
          'Feedback',
        ),
        (
          '#FB-2831',
          '10 Jan 2025',
          'Bug Report',
          'Pending',
          'Metronome volume fluctuates on iOS 18',
          'Bug Reports',
        ),
        (
          '#FB-2792',
          '02 Jan 2025',
          'Feature Request',
          'Acknowledged',
          'Add scale settings to tanpura tuner',
          'Features',
        ),
        (
          '#FB-2750',
          '28 Dec 2024',
          'App Rating',
          'Submitted',
          'Awesome ragas practice sessions',
          'Ratings',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final bool sample = _history(context);
    return BpPage(
      title: 'Feedback History',
      gap: 12,
      children: <Widget>[
        BpSearchField(
          hint: sample ? 'Search feedback...' : 'Search your past feedback...',
        ),
        BpChips(
          labels: _f,
          selected: _sel,
          onSelected: (int i) => setState(() => _sel = i),
        ),
        if (!sample)
          BpEmpty(
            icon: LucideIcons.messageSquare,
            title: 'No Feedback Yet',
            message: 'Your submitted feedback, bug reports, and feature requests will appear here. We use your inputs to shape the gurukul experience.',
            primary: 'Send Feedback',
            onPrimary: () =>
                bpAct(context, action: 'Sending feedback', simulate: () {}),
            link: 'Report a Bug',
            onLink: () =>
                bpAct(context, action: 'Reporting a bug', simulate: () {}),
          )
        else if (sample)
          for (final (
                String id,
                String d,
                String c,
                String s,
                String t,
                String g,
              )
              in _rows)
            if (_sel == 0 || _f[_sel] == g)
              BpCard(
                onTap: () => bpOpen(context, const FeedbackDetail()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '$id • $d',
                            style: Bp.sans(
                              12,
                              weight: Bp.bold,
                              color: Bp.goldInk,
                            ),
                          ),
                        ),
                        BpBadge.status(s),
                      ],
                    ),
                    Text(c, style: Bp.sans(12, color: Bp.muted)),
                    Text(t, style: Bp.sans(14, weight: Bp.semi)),
                  ],
                ),
              ),
      ],
    );
  }
}

/// Figma `Feedback / Detail` (`12550:92100`).
class FeedbackDetail extends StatelessWidget {
  const FeedbackDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Feedback Detail',
    children: <Widget>[
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            '#FB-2847',
            style: Bp.sans(14, weight: Bp.bold, color: Bp.goldInk),
          ),
          const BpBadge('Course Feedback', fill: Bp.sand, color: Bp.goldInk),
          BpBadge.status('Reviewed'),
        ],
      ),
      Text('Violin batch timing could be more flexible', style: Bp.serif(22)),
      Text('Submitted 15 Jan 2025', style: Bp.sans(12, color: Bp.muted)),
      const BpTitledCard(
        title: 'Your Feedback',
        children: <Widget>[
          Text(
            'I am currently attending the intermediate Violin batch, but the 6:00 PM slot is too difficult to catch due to my work hours. It would be amazing to have an alternate weekend batch or a later slot.',
          ),
          Row(
            children: <Widget>[
              Text('Rating Given: '),
              Icon(LucideIcons.star, size: 14, color: Bp.gold),
              Icon(LucideIcons.star, size: 14, color: Bp.gold),
              Icon(LucideIcons.star, size: 14, color: Bp.gold),
              Icon(LucideIcons.star, size: 14, color: Bp.gold),
              Icon(LucideIcons.star, size: 14, color: Bp.chevron),
            ],
          ),
        ],
      ),
      const BpTitledCard(
        title: 'Response from the academy',
        sand: true,
        children: <Widget>[
          Text('16 Jan 2025'),
          Text(
            'Namaste! Thank you for sharing this. We understand the challenges of balancing professional commitments with musical learning.',
          ),
        ],
      ),
    ],
  );
}
