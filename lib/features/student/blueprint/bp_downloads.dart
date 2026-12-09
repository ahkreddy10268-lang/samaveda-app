import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../discover/discover_routes.dart';
import 'bp_kit.dart';
import 'bp_modules.dart';
import 'bp_payment.dart';
import 'bp_shell.dart';

/// Blueprint section 8 — Downloads & Resources (21 frames). Files, sizes
/// and instructors are synthetic sample data (preview only). No file is
/// downloaded, played or deleted: every such action is simulated (D65).

typedef _File = (String type, String name, String course, String meta);

const List<_File> _recent = <_File>[
  (
    'PDF',
    'Varnam — Mohanam Practice',
    'Carnatic Vocal — Grade 3',
    '320 KB • Downloaded today',
  ),
  (
    'MP3',
    'Raga Shankarabharanam — Lesson 5',
    'Carnatic Vocal — Grade 3',
    '8.2 MB • Downloaded today',
  ),
  (
    'PDF',
    'Module 1 Certificate',
    'Carnatic Vocal — Grade 3',
    '1.2 MB • Downloaded yesterday',
  ),
];

const List<(String, List<_File>)> _sections = <(String, List<_File>)>[
  (
    'Certificates',
    <_File>[
      ('PDF', 'Module 1 Certificate', '', '1.2 MB • Jun 15, 2024'),
      ('PDF', 'Workshop Certificate', '', '980 KB • May 10, 2024'),
    ],
  ),
  (
    'Notes',
    <_File>[
      ('PDF', 'Shankarabharanam Notes', '', '450 KB • Jul 02, 2024'),
      ('PDF', 'Tala Patterns Guide', '', '1.1 MB • Jun 28, 2024'),
    ],
  ),
  (
    'Audio Lessons',
    <_File>[
      (
        'MP3',
        'Raga Shankarabharanam — Lesson 5',
        'Carnatic Vocal — Grade 3',
        '8.2 MB • Jul 10, 2024',
      ),
      (
        'MP3',
        'Tala Practice — Adi 3-speed',
        'Carnatic Vocal — Grade 3',
        '5.6 MB • Jul 08, 2024',
      ),
    ],
  ),
];

void _toast(BuildContext c, String m) => showSvToast(c, m);

/// `Local Storage` card: used / total with a bar.
class _StorageCard extends StatelessWidget {
  const _StorageCard({
    this.title = 'Local Storage',
    this.label = '2.8 GB of 5 GB used',
  });

  final String title;
  final String label;
  static const double used = 0.56;

  @override
  Widget build(BuildContext context) => BpCard(
    sand: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(LucideIcons.hardDrive, size: 16, color: Bp.maroon),
            const SizedBox(width: SvSpace.s8),
            Expanded(
              child: Text(title, style: Bp.sans(14, weight: Bp.semi)),
            ),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.end,
                style: Bp.sans(12, color: Bp.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: SvSpace.s8),
        ClipRRect(
          borderRadius: BorderRadius.circular(SvRadius.sm),
          child: LinearProgressIndicator(
            value: used,
            minHeight: 8,
            color: used > 0.9 ? Bp.danger : Bp.maroon,
            backgroundColor: Bp.white,
          ),
        ),
      ],
    ),
  );
}

class _FileRow extends StatelessWidget {
  const _FileRow(this.f, {this.trailing});

  final _File f;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (String type, String name, String course, String meta) = f;
    return BpCard(
      radius: 12,
      padding: 12,
      onTap: () => bpOpen(
        context,
        type == 'MP3' ? const AudioPreview() : const ResourceDetail(),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: Bp.sandCard(8),
            child: Text(
              type,
              style: Bp.sans(10, weight: Bp.bold, color: Bp.maroon),
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: Bp.sans(14, weight: Bp.semi)),
                if (course.isNotEmpty)
                  Text(course, style: Bp.sans(12, color: Bp.muted)),
                Text(meta, style: Bp.sans(10, color: Bp.muted)),
              ],
            ),
          ),
          trailing ??
              IconButton(
                tooltip: 'Resource actions',
                onPressed: () => showResourceActions(context, name),
                icon: const Icon(
                  LucideIcons.ellipsisVertical,
                  size: 18,
                  color: Bp.muted,
                ),
              ),
        ],
      ),
    );
  }
}

/// Figma `Downloads / Overview` (`12475:16147`), `No Results`
/// (`12549:76443`) and, without content, `Empty State` (`12549:76412`).
class DownloadsOverview extends StatefulWidget {
  const DownloadsOverview({super.key});

  @override
  State<DownloadsOverview> createState() => _DownloadsOverviewState();
}

class _DownloadsOverviewState extends State<DownloadsOverview> {
  static const List<String> _f = <String>[
    'All',
    'Certificates',
    'Notes',
    'Audio',
    'Videos',
    'Sheets',
  ];
  int _filter = 0;
  String _q = '';
  int _key = 0;

  @override
  Widget build(BuildContext context) {
    if (!StudentScope.of(context).data.history) {
      return BpPage(
        title: 'Downloads',
        children: <Widget>[
          BpEmpty(
            icon: LucideIcons.download,
            title: 'No Downloads Found',
            message: 'Save lessons and reference audio to access them completely offline.',
            primary: 'Browse Content',
            onPrimary: () => DiscoverRoutes.courses(context),
          ),
        ],
      );
    }
    final List<_File> all = <_File>[
      for (final (String, List<_File>) s in _sections) ...s.$2,
    ];
    final List<_File> hits = _q.isEmpty
        ? const <_File>[]
        : all
              .where((f) => f.$2.toLowerCase().contains(_q.toLowerCase()))
              .toList();
    return BpPage(
      title: 'Downloads',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Filter downloads',
            onPressed: () => _filters(context),
            icon: const Icon(LucideIcons.listFilter, color: Bp.maroon),
          ),
          IconButton(
            tooltip: 'Sort downloads',
            onPressed: () => _sort(context),
            icon: const Icon(LucideIcons.arrowUpDown, color: Bp.maroon),
          ),
          PopupMenuButton<Widget>(
            tooltip: 'More download options',
            icon: const Icon(LucideIcons.ellipsisVertical, color: Bp.maroon),
            color: Bp.white,
            onSelected: (Widget p) => bpOpen(context, p),
            itemBuilder: (_) => <PopupMenuEntry<Widget>>[
              for (final (String l, Widget p) in <(String, Widget)>[
                ('Download Queue', const DownloadQueue()),
                ('Offline Library', const OfflineLibrary()),
                ('Download Progress', const DownloadProgress()),
              ])
                PopupMenuItem<Widget>(value: p, child: Text(l)),
            ],
          ),
        ],
      ),
      children: <Widget>[
        const _StorageCard(),
        TextField(
          key: ValueKey<int>(_key),
          onChanged: (String v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: 'Search downloaded files...',
            prefixIcon: const Icon(LucideIcons.search, size: 18),
            filled: true,
            fillColor: Bp.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(SvRadius.lg),
              borderSide: const BorderSide(color: Bp.border),
            ),
          ),
        ),
        BpChips(
          labels: _f,
          selected: _filter,
          onSelected: (int i) => setState(() => _filter = i),
        ),
        if (_q.isNotEmpty && hits.isEmpty)
          BpEmpty(
            icon: LucideIcons.searchX,
            title: 'No Results Found',
            message: 'No downloaded files match your search. Try different keywords or remove filters.',
            primary: 'Clear Search',
            onPrimary: () => setState(() {
              _q = '';
              _key++;
            }),
          )
        else if (_q.isNotEmpty)
          for (final _File f in hits) _FileRow(f)
        else ...<Widget>[
          if (_filter == 0) ...<Widget>[
            BpSectionTitle(
              'Recently Downloaded',
              action: 'View All',
              onAction: () => bpOpen(context, const OfflineLibrary()),
            ),
            for (final _File f in _recent) _FileRow(f),
          ],
          for (final (String t, List<_File> files) in _sections)
            if (_filter == 0 || t.startsWith(_f[_filter])) ...<Widget>[
              BpSectionTitle(t),
              for (final _File f in files) _FileRow(f),
            ],
          if (_filter == 4 || _filter == 5)
            Text(
              'No ${_f[_filter].toLowerCase()} downloaded yet.',
              style: Bp.sans(14, color: Bp.muted),
            ),
        ],
      ],
    );
  }

  Future<void> _filters(BuildContext context) => showBpSheet<void>(
    context,
    title: 'Filter Downloads',
    children: (BuildContext s) {
      final List<int> sel = <int>[0, 0, 0, 0, 0];
      final List<(String, List<String>)> g = <(String, List<String>)>[
        ('File Type', <String>['All', 'Course', 'Notes', 'Audio']),
        (
          'Course',
          <String>['All', 'Carnatic Vocal', 'Keyboard', 'Music Theory'],
        ),
        (
          'Instructor',
          <String>[
            'All',
            'Your Vocal teacher',
            'Your Violin teacher',
            'Your Keyboard teacher',
          ],
        ),
        ('Availability', <String>['All', 'Downloaded', 'Available']),
        ('Date Range', <String>['Last 7 days', 'Last 30 days', 'All Time']),
      ];
      bool fav = false;
      return <Widget>[
        StatefulBuilder(
          builder: (BuildContext c, StateSetter set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < g.length; i++) ...<Widget>[
                Text(
                  g[i].$1,
                  style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
                ),
                const SizedBox(height: SvSpace.s8),
                BpChips(
                  labels: g[i].$2,
                  selected: sel[i],
                  onSelected: (int v) => set(() => sel[i] = v),
                ),
                const SizedBox(height: SvSpace.s12),
              ],
              BpToggleRow(
                label: 'Favorites Only',
                value: fav,
                onChanged: (bool v) => set(() => fav = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
        Row(
          children: <Widget>[
            Expanded(
              child: BpButton(
                'Reset',
                outlined: true,
                onPressed: () => Navigator.pop(s),
              ),
            ),
            const SizedBox(width: SvSpace.s12),
            Expanded(
              child: BpButton(
                'Apply Filters',
                onPressed: () => Navigator.pop(s),
              ),
            ),
          ],
        ),
      ];
    },
  );

  Future<void> _sort(BuildContext context) => showBpSheet<void>(
    context,
    title: 'Sort Downloads',
    children: (BuildContext s) => <Widget>[
      for (final String o in const <String>[
        'Recently Downloaded',
        'Newest First',
        'Oldest First',
        'Name A–Z',
        'Largest First',
        'Smallest First',
      ])
        BpSheetAction(
          icon: LucideIcons.arrowUpDown,
          label: o,
          onTap: () => Navigator.pop(s),
        ),
      const SizedBox(height: SvSpace.s8),
      BpButton('Cancel', outlined: true, onPressed: () => Navigator.pop(s)),
    ],
  );
}

/// Figma `Downloads / Sheet — Resource Actions` (`12549:76924`) with
/// `Sheet — Share Resource` (`12556:4932`) and `Dialog — Delete`
/// (`12549:76985`).
Future<void> showResourceActions(
  BuildContext context,
  String name,
) => showBpSheet<void>(
  context,
  title: 'Resource Actions',
  children: (BuildContext s) => <Widget>[
    for (final (IconData i, String l, bool danger)
        in const <(IconData, String, bool)>[
          (LucideIcons.externalLink, 'Open File', false),
          (LucideIcons.share2, 'Share Resource', false),
          (LucideIcons.download, 'Download Again', false),
          (LucideIcons.trash2, 'Remove Offline Copy', true),
          (LucideIcons.info, 'View Details', false),
        ])
      BpSheetAction(
        icon: i,
        label: l,
        danger: danger,
        onTap: () async {
          Navigator.pop(s);
          switch (l) {
            case 'Open File':
              bpOpen(context, const ResourceViewer());
            case 'Share Resource':
              await showShareSheet(
                context,
                title: 'Share Resource',
                actions: const <(IconData, String)>[
                  (LucideIcons.messageCircle, 'Share via WhatsApp'),
                  (LucideIcons.mail, 'Share via Email'),
                  (LucideIcons.copy, 'Copy Link'),
                  (LucideIcons.fileText, 'Share as PDF'),
                  (LucideIcons.share, 'AirDrop'),
                ],
              );
            case 'Download Again':
              await _confirmDownload(context);
            case 'Remove Offline Copy':
              final bool ok = await showBpDialog(
                context,
                icon: LucideIcons.trash2,
                danger: true,
                title: 'Delete Offline Copy?',
                message:
                    'This will remove the offline copy of "$name" from your device. You can download it again later.',
                confirm: 'Delete File',
                cancel: 'Keep File',
              );
              if (ok && context.mounted) {
                _toast(context, 'Preview: nothing was deleted.');
              }
            default:
              bpOpen(context, const ResourceDetail());
          }
        },
      ),
  ],
);

/// Figma `Downloads / Dialog — Confirm Download` (`12556:4983`) →
/// `Progress` (`12549:76149`).
Future<void> _confirmDownload(BuildContext context) async {
  final bool ok = await showBpDialog(
    context,
    icon: LucideIcons.download,
    title: 'Download Resource?',
    message: '"Advanced Raga Theory.pdf" (2.4 MB) will be saved to your device. This will use storage space.',
    confirm: 'Download',
  );
  if (ok && context.mounted) {
    await bpAct(
      context,
      action: 'Downloading a resource',
      simulate: () => bpOpen(context, const DownloadProgress()),
    );
  }
}

/// Figma `Downloads / Progress` (`12549:76149`) with `Dialog — Cancel`
/// (`12549:77045`); a finished simulation can end in `Failed`.
class DownloadProgress extends StatefulWidget {
  const DownloadProgress({super.key});

  @override
  State<DownloadProgress> createState() => _DownloadProgressState();
}

class _DownloadProgressState extends State<DownloadProgress> {
  double _p = 0.65;
  bool _paused = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (_paused || !mounted) return;
      setState(() => _p = (_p + 0.05).clamp(0, 1));
      if (_p >= 1) {
        _t?.cancel();
        _toast(context, 'Preview: download simulated — no file was saved.');
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Downloads',
    children: <Widget>[
      BpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const BpBadge('PDF', fill: Bp.sand, color: Bp.maroon),
                const SizedBox(width: SvSpace.s8),
                Expanded(
                  child: Text(
                    'Advanced Raga Theory.pdf',
                    style: Bp.sans(14, weight: Bp.semi),
                  ),
                ),
                Text(
                  '${(_p * 100).round()}%',
                  style: Bp.sans(14, weight: Bp.bold, color: Bp.maroon),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s4),
            Text('2.4 MB • 1.2 MB/s', style: Bp.sans(12, color: Bp.muted)),
            const SizedBox(height: SvSpace.s8),
            LinearProgressIndicator(
              value: _p,
              color: Bp.maroon,
              backgroundColor: Bp.sand,
              minHeight: 6,
            ),
            const SizedBox(height: SvSpace.s4),
            Text(
              '${(2.4 * _p).toStringAsFixed(1)} MB of 2.4 MB',
              style: Bp.sans(10, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s12),
            Row(
              children: <Widget>[
                Expanded(
                  child: BpButton(
                    _paused ? 'Resume' : 'Pause',
                    outlined: true,
                    onPressed: () => setState(() => _paused = !_paused),
                  ),
                ),
                const SizedBox(width: SvSpace.s12),
                Expanded(
                  child: BpButton(
                    'Cancel',
                    color: Bp.danger,
                    onPressed: () async {
                      final bool ok = await showBpDialog(
                        context,
                        icon: LucideIcons.circleX,
                        danger: true,
                        title: 'Cancel Download',
                        message: 'Are you sure you want to cancel downloading "Advanced Raga Theory.pdf"? Progress will be lost.',
                        confirm: 'Cancel Download',
                        cancel: 'Continue',
                      );
                      if (ok && context.mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const DownloadFailed(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const BpSectionTitle('Queue'),
      const _FileRow((
        'PDF',
        'Tala Patterns Advanced.pdf',
        '',
        '1.8 MB • Waiting...',
      ), trailing: SizedBox()),
      const _FileRow((
        'PDF',
        'Vocal Exercises Set 3.pdf',
        '',
        '950 KB • Waiting...',
      ), trailing: SizedBox()),
      const BpSectionTitle('Recently Downloaded'),
      const _FileRow((
        'PDF',
        'Module 1 Certificate',
        '',
        '1.2 MB • Jun 15, 2024',
      )),
      const _FileRow((
        'PDF',
        'Workshop Certificate',
        '',
        '980 KB • May 10, 2024',
      )),
    ],
  );
}

/// Figma `Downloads / Failed` (`12549:76328`) with `Dialog — Retry`
/// (`12556:5038`).
class DownloadFailed extends StatelessWidget {
  const DownloadFailed({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Downloads',
    children: <Widget>[
      BpResultView(
        success: false,
        title: 'Download Failed',
        message: 'The file could not be downloaded. Please check your internet connection and try again.',
        details: const <(String, String)>[
          ('Error Code', 'ERR_NETWORK_TIMEOUT'),
        ],
        primary: 'Try Again',
        onPrimary: () async {
          final bool ok = await showBpDialog(
            context,
            icon: LucideIcons.refreshCw,
            title: 'Retry Download?',
            message: 'The download of "Advanced Raga Theory.pdf" failed previously. Would you like to try downloading again?',
            confirm: 'Retry Now',
          );
          if (ok && context.mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const DownloadProgress()),
            );
          }
        },
        secondary: 'Back to Downloads',
        onSecondary: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

/// Figma `Downloads / Queue` (`12549:77208`).
class DownloadQueue extends StatefulWidget {
  const DownloadQueue({super.key});

  @override
  State<DownloadQueue> createState() => _DownloadQueueState();
}

class _DownloadQueueState extends State<DownloadQueue> {
  bool _paused = false;
  bool _cleared = false;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Download Queue',
    children: <Widget>[
      const BpSectionTitle('Downloading'),
      BpCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Music Theory Workbook.pdf',
              style: Bp.sans(14, weight: Bp.semi),
            ),
            Text(
              _paused ? 'Paused' : '1.8 MB of 4.0 MB • 950 KB/s',
              style: Bp.sans(12, color: Bp.muted),
            ),
            const SizedBox(height: SvSpace.s8),
            const LinearProgressIndicator(
              value: 0.45,
              color: Bp.maroon,
              backgroundColor: Bp.sand,
            ),
          ],
        ),
      ),
      const BpSectionTitle('Queued (3)'),
      for (final (String n, String m) in const <(String, String)>[
        ('#2 Raga Classification Chart.pdf', '2.1 MB • Waiting...'),
        ('#3 Practice Session Notes.pdf', '890 KB • Waiting...'),
        ('#4 Exam Preparation Guide.pdf', '3.2 MB • Waiting...'),
      ])
        BpCard(radius: 12, child: BpKeyValue(n, m)),
      if (!_cleared) ...<Widget>[
        const BpSectionTitle('Completed Today'),
        const BpCard(
          radius: 12,
          child: BpKeyValue('Module 1 Certificate', '1.2 MB • 2:30 PM'),
        ),
        const BpCard(
          radius: 12,
          child: BpKeyValue('Shankarabharanam Notes', '450 KB • 1:15 PM'),
        ),
      ],
      Row(
        children: <Widget>[
          Expanded(
            child: BpButton(
              _paused ? 'Resume All' : 'Pause All',
              outlined: true,
              onPressed: () => setState(() => _paused = !_paused),
            ),
          ),
          const SizedBox(width: SvSpace.s12),
          Expanded(
            child: BpButton(
              'Clear Completed',
              onPressed: () => setState(() => _cleared = true),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Figma `Downloads / Offline Library` (`12549:76622`) with `Dialog —
/// Storage Warning` (`12549:77105`) and `Storage Full` (`12556:4860`).
class OfflineLibrary extends StatelessWidget {
  const OfflineLibrary({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Offline Library',
    trailing: PopupMenuButton<String>(
      tooltip: 'Storage states',
      icon: const Icon(LucideIcons.hardDrive, color: Bp.maroon),
      onSelected: (String v) async {
        if (v == 'warn') {
          final bool manage = await showBpDialog(
            context,
            icon: LucideIcons.triangleAlert,
            danger: true,
            title: 'Storage Almost Full',
            message: 'Your device storage is nearly full (4.8 GB of 5 GB used). Free up space by removing offline files to continue downloading.',
            confirm: 'Manage Storage',
          );
          if (manage && context.mounted) openModule(context, BpModule.storage);
        } else {
          bpOpen(context, const StorageFull());
        }
      },
      itemBuilder: (_) => const <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'warn',
          child: Text('Preview: storage warning'),
        ),
        PopupMenuItem<String>(
          value: 'full',
          child: Text('Preview: storage full'),
        ),
      ],
    ),
    children: <Widget>[
      const _StorageCard(title: 'Offline Storage', label: '56% used'),
      Text(
        'Available Offline • 4 files',
        style: Bp.sans(12, weight: Bp.semi, color: Bp.muted),
      ),
      for (final _File f in const <_File>[
        ('PDF', 'Shankarabharanam Notes', '', '450 KB • Jul 02, 2024'),
        ('PDF', 'Module 1 Certificate', '', '1.2 MB • Jun 15, 2024'),
        ('PDF', 'Tala Patterns Guide', '', '1.1 MB • Jun 28, 2024'),
        ('PDF', 'Workshop Certificate', '', '980 KB • May 10, 2024'),
      ])
        _FileRow(f),
      BpButton(
        'Remove All Offline Files',
        outlined: true,
        color: Bp.danger,
        onPressed: () => bpAct(
          context,
          action: 'Removing offline files',
          simulate: () => _toast(context, 'Preview: nothing was deleted.'),
        ),
      ),
      Text(
        'Last synced: Jul 23, 2026',
        textAlign: TextAlign.center,
        style: Bp.sans(10, color: Bp.muted),
      ),
    ],
  );
}

/// Figma `Downloads / Storage Full` (`12556:4860`).
class StorageFull extends StatelessWidget {
  const StorageFull({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Downloads',
    children: <Widget>[
      BpResultView(
        success: false,
        title: 'Storage Full',
        message: 'Your device storage is full (5.0 GB of 5.0 GB used). Remove offline files or clear cache to free up space for new downloads.',
        details: const <(String, String)>[('Storage Used', '5.0 GB / 5.0 GB')],
        primary: 'Manage Storage',
        onPrimary: () => openModule(context, BpModule.storage),
        secondary: 'Clear Cache',
        onSecondary: () => openModule(context, BpModule.storage),
      ),
    ],
  );
}

Widget _infoTable(List<(String, String)> rows) => BpTitledCard(
  title: 'Details',
  children: <Widget>[for (final (String k, String v) in rows) BpKeyValue(k, v)],
);

Widget _related(BuildContext context) => BpTitledCard(
  title: 'Related Resources',
  children: <Widget>[
    BpMenuItem(
      icon: LucideIcons.fileText,
      label: 'Tala Patterns Guide',
      description: '1.1 MB • PDF',
      onTap: () => bpOpen(context, const ResourceDetail()),
    ),
    BpMenuItem(
      icon: LucideIcons.fileText,
      label: 'Raga Reference Sheet',
      description: '780 KB • PDF',
      onTap: () => bpOpen(context, const ResourceUnavailable()),
    ),
  ],
);

/// Figma `Downloads / Resource Detail` (`12549:4434`).
class ResourceDetail extends StatelessWidget {
  const ResourceDetail({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Resource Detail',
    children: <Widget>[
      BpCard(
        sand: true,
        onTap: () => bpOpen(context, const ResourceViewer()),
        child: Column(
          children: <Widget>[
            const Icon(LucideIcons.fileText, size: 48, color: Bp.maroon),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Tap to preview document',
              style: Bp.sans(12, color: Bp.muted),
            ),
          ],
        ),
      ),
      BpTitledCard(
        title: 'Description',
        children: <Widget>[
          Text(
            'Comprehensive notes covering Raga Shankarabharanam — arohana, avarohana, characteristic phrases, and lakshana. Includes notation for key compositions studied in Grade 3.',
            style: Bp.sans(14),
          ),
        ],
      ),
      _infoTable(const <(String, String)>[
        ('File Name', 'Shankarabharanam Notes'),
        ('File Type', 'PDF'),
        ('Category', 'Course Notes'),
        ('Course', 'Carnatic Vocal — Grade 3'),
        ('Instructor', 'Your Vocal teacher'),
        ('Upload Date', 'Jul 02, 2024'),
        ('File Size', '450 KB'),
        ('Version', '1.2'),
        ('Availability', 'Available Offline'),
        ('Last Updated', 'Jul 15, 2024'),
        ('Format', 'PDF (.pdf)'),
      ]),
      _related(context),
      BpButton(
        'Open File',
        onPressed: () => bpOpen(context, const ResourceViewer()),
      ),
      BpButton(
        'Download Again',
        outlined: true,
        onPressed: () => _confirmDownload(context),
      ),
      BpButton(
        'Share Resource',
        outlined: true,
        onPressed: () => showResourceActions(context, 'Shankarabharanam Notes'),
      ),
    ],
  );
}

/// Figma `Downloads / Resource Viewer` (`12503:75127`).
class ResourceViewer extends StatefulWidget {
  const ResourceViewer({super.key});

  @override
  State<ResourceViewer> createState() => _ResourceViewerState();
}

class _ResourceViewerState extends State<ResourceViewer> {
  int _page = 1;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Document Viewer',
    children: <Widget>[
      Text('Shankarabharanam Notes', style: Bp.serif(20)),
      Text('680 KB • PDF • Jul 02, 2025', style: Bp.sans(12, color: Bp.muted)),
      BpCard(
        padding: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Raga Shankarabharanam', style: Bp.serif(18)),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Shankarabharanam is one of the most prominent Melakarta ragas in Carnatic music. It corresponds to the Bilaval thaaat in Hindustani classical tradition.',
              style: Bp.sans(14),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Arohana: S R2 G3 M1 P D2 N3 S',
              style: Bp.sans(14, weight: Bp.semi),
            ),
            Text(
              'Avarohana: S N3 D2 P M1 G3 R2 S',
              style: Bp.sans(14, weight: Bp.semi),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'The notes used are Shadjam, Chatusruti Rishabham, Antara Gandharam, Suddha Madhyamam, Pancham, Chatusruti Dhaivatam, Kakali Nishadam.',
              style: Bp.sans(14),
            ),
          ],
        ),
      ),
      Row(
        children: <Widget>[
          TextButton(
            onPressed: _page > 1 ? () => setState(() => _page--) : null,
            child: const Text('Prev'),
          ),
          Expanded(
            child: Text(
              'Page $_page of 12 • 100%',
              textAlign: TextAlign.center,
              style: Bp.sans(12, color: Bp.muted),
            ),
          ),
          TextButton(
            onPressed: _page < 12 ? () => setState(() => _page++) : null,
            child: const Text('Next'),
          ),
        ],
      ),
    ],
  );
}

/// Figma `Downloads / Audio Preview` (`12556:5093`): a player UI; no audio
/// file exists, so Play only simulates.
class AudioPreview extends StatefulWidget {
  const AudioPreview({super.key});

  @override
  State<AudioPreview> createState() => _AudioPreviewState();
}

class _AudioPreviewState extends State<AudioPreview> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Audio Preview',
    children: <Widget>[
      Container(
        padding: const EdgeInsets.all(SvSpace.s20),
        decoration: BoxDecoration(
          color: Bp.maroon,
          borderRadius: BorderRadius.circular(SvRadius.xl),
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                const BpBadge('MP3', fill: Bp.gold),
                const Spacer(),
                Text(
                  'Now Playing',
                  style: Bp.sans(10, weight: Bp.bold, color: Bp.gold),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s16),
            IconButton(
              tooltip: _playing ? 'Pause' : 'Play',
              iconSize: 56,
              onPressed: () => bpAct(
                context,
                action: 'Playing audio',
                simulate: () => setState(() => _playing = !_playing),
              ),
              icon: Icon(
                _playing ? LucideIcons.circlePause : LucideIcons.circlePlay,
                color: Bp.white,
              ),
            ),
            const LinearProgressIndicator(
              value: 154 / 402,
              color: Bp.gold,
              backgroundColor: Colors.white24,
            ),
            const SizedBox(height: SvSpace.s4),
            Row(
              children: <Widget>[
                Text('2:34', style: Bp.sans(10, color: Bp.white)),
                const Spacer(),
                Text('6:42', style: Bp.sans(10, color: Bp.white)),
              ],
            ),
          ],
        ),
      ),
      BpTitledCard(
        title: 'Description',
        children: <Widget>[
          Text(
            'Audio lesson covering the arohana, avarohana, and signature phrases of Raga Shankarabharanam. Includes vocal demonstrations and practice segments.',
            style: Bp.sans(14),
          ),
        ],
      ),
      _infoTable(const <(String, String)>[
        ('File Name', 'Raga Shankarabharanam — Lesson 5'),
        ('File Type', 'MP3'),
        ('Category', 'Audio Lesson'),
        ('Course', 'Carnatic Vocal — Grade 3'),
        ('Instructor', 'Your Vocal teacher'),
        ('Upload Date', 'Jul 10, 2024'),
        ('File Size', '8.2 MB'),
        ('Version', '1.0'),
        ('Availability', 'Downloaded'),
        ('Last Updated', 'Jul 10, 2024'),
        ('Format', 'MP3 (.mp3)'),
      ]),
      _related(context),
      BpButton(
        _playing ? 'Pause Audio' : 'Play Audio',
        onPressed: () => bpAct(
          context,
          action: 'Playing audio',
          simulate: () => setState(() => _playing = !_playing),
        ),
      ),
      BpButton(
        'Save Offline',
        outlined: true,
        onPressed: () => _confirmDownload(context),
      ),
      BpButton(
        'Share',
        outlined: true,
        onPressed: () =>
            showResourceActions(context, 'Raga Shankarabharanam — Lesson 5'),
      ),
    ],
  );
}

/// Figma `Downloads / Resource Unavailable` (`12549:77165`).
class ResourceUnavailable extends StatelessWidget {
  const ResourceUnavailable({super.key});

  @override
  Widget build(BuildContext context) => BpPage(
    title: 'Resource Detail',
    children: <Widget>[
      BpEmpty(
        icon: LucideIcons.triangleAlert,
        title: 'Resource Unavailable',
        message: 'This resource is no longer available for download. It may have been removed or updated by your instructor.',
        primary: 'Browse Content',
        onPrimary: () => Navigator.of(context).maybePop(),
        link: 'Contact Instructor',
        onLink: () => openModule(context, BpModule.support),
      ),
    ],
  );
}
