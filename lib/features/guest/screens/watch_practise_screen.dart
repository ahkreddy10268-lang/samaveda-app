import 'package:material_ui/material_ui.dart';

import '../../../core/content/academy_channels.dart';
import '../../../core/platform/external_links.dart';
import '../../../design_system/design_system.dart';
import '../../branches/presentation/branches_screen.dart';

/// Watch & Practise — new (not a Stitch frame), built in the Stitch style
/// from the owner's 2026-12-18 brief: the official YouTube channel
/// (videos, playlists, Shorts open in YouTube), the academy's five public
/// practice sheets (open as PDFs from the website) and the social channels.
class WatchPractiseScreen extends StatelessWidget {
  const WatchPractiseScreen({super.key, required this.onBack});

  static const String title = 'Listen, Watch and Practise';

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SvSpace.screen,
            SvSpace.s8,
            SvSpace.screen,
            SvSpace.s48 + SvSpace.s64,
          ),
          children: <Widget>[
            BackLogoBar(onBack: onBack),
            const SizedBox(height: SvSpace.s16),
            Text(
              'WATCH & PRACTISE',
              style: SvType.overline.copyWith(color: c.accent),
            ),
            const SizedBox(height: SvSpace.s8),
            Semantics(
              header: true,
              child: Text(
                title,
                style: SvType.h1.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: SvSpace.s8),
            Text(
              'Performances and lessons on our YouTube channel, and practice '
              'sheets you can open any time.',
              style: SvType.body.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s16),
            const SvEntrance(index: 0, child: _ChannelHero()),
            const SizedBox(height: SvSpace.s12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _Tile(
                    icon: Icons.video_library_outlined,
                    label: 'Videos',
                    uri: AcademyChannels.youTubeVideos,
                  ),
                ),
                const SizedBox(width: SvSpace.s8),
                Expanded(
                  child: _Tile(
                    icon: Icons.playlist_play_rounded,
                    label: 'Playlists',
                    uri: AcademyChannels.youTubePlaylists,
                  ),
                ),
                const SizedBox(width: SvSpace.s8),
                Expanded(
                  child: _Tile(
                    icon: Icons.smart_display_outlined,
                    label: 'Shorts',
                    uri: AcademyChannels.youTubeShorts,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SvSpace.s32),
            const SvSectionHeader(title: 'Practice Material'),
            const SizedBox(height: SvSpace.s4),
            Text(
              'Carnatic practice sheets shared by the academy, in learning '
              'order. Each opens as a PDF.',
              style: SvType.caption.copyWith(color: c.textSecondaryAa),
            ),
            const SizedBox(height: SvSpace.s12),
            for (int i = 0; i < AcademyChannels.practiceSheets.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: SvSpace.s8),
                child: _SheetRow(
                  step: i + 1,
                  title: AcademyChannels.practiceSheets[i].$1,
                  uri: AcademyChannels.sheet(
                    AcademyChannels.practiceSheets[i].$2,
                  ),
                ),
              ),
            const SizedBox(height: SvSpace.s24),
            const StayConnectedCard(),
          ],
        ),
      ),
    );
  }
}

Future<void> _open(BuildContext context, Uri uri, String what) {
  SvHaptics.select();
  return ExternalLinks.open(
    context,
    uri,
    failure: 'Could not open $what on this device.',
  );
}

class _ChannelHero extends StatelessWidget {
  const _ChannelHero();

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Container(
      padding: const EdgeInsets.all(SvSpace.s20),
      decoration: BoxDecoration(
        color: c.brandFill,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        boxShadow: SvShadow.elevated,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: c.accentOnBrand,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 28,
                  color: c.heroFill,
                ),
              ),
              const SizedBox(width: SvSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'SaMaVeDa on YouTube',
                      style: SvType.h2.copyWith(color: c.onBrand),
                    ),
                    Text(
                      '@saamavedamusicacademy',
                      style: SvType.caption.copyWith(color: c.onBrand),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SvSpace.s12),
          Text(
            'Student performances, lessons and moments from the academy.',
            style: SvType.caption.copyWith(color: c.onBrand),
          ),
          const SizedBox(height: SvSpace.s16),
          SvPill(
            label: 'Open Our Channel',
            style: SvPillStyle.gold,
            trailingIcon: Icons.open_in_new_rounded,
            onPressed: () => _open(context, AcademyChannels.youTube, 'YouTube'),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.uri});

  final IconData icon;
  final String label;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: '$label on YouTube',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: c.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.xl),
            side: BorderSide(color: c.divider),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SvRadius.xl),
            ),
            onTap: () => _open(context, uri, 'YouTube'),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SvSpace.s8,
                vertical: SvSpace.s12,
              ),
              child: Column(
                children: <Widget>[
                  SvIconTile(icon),
                  const SizedBox(height: SvSpace.s8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: SvType.label.copyWith(color: c.textPrimary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.step, required this.title, required this.uri});

  final int step;
  final String title;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    return Semantics(
      button: true,
      label: 'Sheet $step: $title. Opens a PDF',
      excludeSemantics: true,
      child: SvPressScale(
        enabled: true,
        child: Material(
          color: c.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SvRadius.xl),
            side: BorderSide(color: c.divider),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SvRadius.xl),
            ),
            onTap: () => _open(context, uri, 'the PDF'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: SvTarget.min),
              child: Padding(
                padding: const EdgeInsets.all(SvSpace.s12),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.iconTile,
                        borderRadius: BorderRadius.circular(SvRadius.md),
                      ),
                      child: Text(
                        step.toString().padLeft(2, '0'),
                        style: SvType.label.copyWith(color: c.accent),
                      ),
                    ),
                    const SizedBox(width: SvSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: SvType.title.copyWith(color: c.textPrimary),
                          ),
                          Text(
                            'PDF · from the academy website',
                            style: SvType.caption.copyWith(
                              color: c.textSecondaryAa,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.picture_as_pdf_outlined, color: c.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Stay Connected": the academy's Instagram, Facebook and WhatsApp channel.
/// Shared by Watch & Practise, Contact and Community.
class StayConnectedCard extends StatelessWidget {
  const StayConnectedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final SvColors c = SvColors.of(context);
    Widget row(IconData icon, String label, String sub, Uri uri) => Padding(
      padding: const EdgeInsets.only(top: SvSpace.s8),
      child: SvNavRow(
        title: label,
        subtitle: sub,
        iconData: icon,
        trailing: Icon(Icons.open_in_new_rounded, size: 18, color: c.primary),
        onTap: () => _open(context, uri, label),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(SvSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SvRadius.x2l),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Follow SaMaVeDa',
              style: SvType.h2.copyWith(color: c.primary),
            ),
          ),
          const SizedBox(height: SvSpace.s4),
          Text(
            'News, performances and announcements from the academy.',
            style: SvType.caption.copyWith(color: c.textSecondaryAa),
          ),
          row(
            Icons.smart_display_outlined,
            'YouTube',
            '@saamavedamusicacademy',
            AcademyChannels.youTube,
          ),
          row(
            Icons.photo_camera_outlined,
            'Instagram',
            '@saamavedamusicacademy',
            AcademyChannels.instagram,
          ),
          row(
            Icons.facebook,
            'Facebook',
            'saamavedamusicacademy',
            AcademyChannels.facebook,
          ),
          row(
            Icons.campaign_outlined,
            'WhatsApp Channel',
            'Academy updates on WhatsApp',
            AcademyChannels.whatsAppChannel,
          ),
        ],
      ),
    );
  }
}
