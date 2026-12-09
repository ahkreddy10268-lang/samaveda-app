import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import '../student/blueprint/bp_kit.dart';
import '../teacher/blueprint/tp_classes.dart' show dayLabel;
import '../teacher/blueprint/tp_kit.dart';
import 'family_repository.dart';

const Map<GrowthArea, IconData> growthIcons = <GrowthArea, IconData>{
  GrowthArea.shruti: LucideIcons.audioWaveform,
  GrowthArea.laya: LucideIcons.clock,
  GrowthArea.technique: LucideIcons.hand,
  GrowthArea.expression: LucideIcons.sparkles,
  GrowthArea.confidence: LucideIcons.smile,
  GrowthArea.overall: LucideIcons.sprout,
};

/// The six areas with each one's latest observation; a tap opens the area's
/// history (SE14). Shared by parent, student and teacher screens.
class GrowthAreas extends StatelessWidget {
  const GrowthAreas({super.key, required this.observations});

  final List<Observation> observations;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final GrowthArea a in GrowthArea.values) ...<Widget>[
        Builder(
          builder: (BuildContext context) {
            final List<Observation> mine = <Observation>[
              for (final Observation o in observations)
                if (o.area == a) o,
            ];
            return BpMenuItem(
              icon: growthIcons[a]!,
              label: a.label,
              description: mine.isEmpty
                  ? 'No observations yet'
                  : '${mine.first.text} · ${dayLabel(mine.first.date)}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GrowthAreaPage(area: a, observations: mine),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: SvSpace.s12),
      ],
    ],
  );
}

/// SE14 "Growth area — with history": every observation in one area.
class GrowthAreaPage extends StatelessWidget {
  const GrowthAreaPage({
    super.key,
    required this.area,
    required this.observations,
  });

  final GrowthArea area;
  final List<Observation> observations;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpHeader(title: area.label, subtitle: area.hint, size: 30),
      const SizedBox(height: SvSpace.s16),
      if (observations.isEmpty)
        BpCard(
          sand: true,
          child: Text(
            'No observations yet. The teacher’s written observations on '
            '${area.label} will appear here.',
            style: Bp.sans(14, color: Bp.muted),
          ),
        ),
      for (final Observation o in observations) ...<Widget>[
        BpCard(
          sand: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TpEyebrow(dayLabel(o.date).toUpperCase()),
              const SizedBox(height: 6),
              Text(o.text, style: Bp.sans(15)),
            ],
          ),
        ),
        const SizedBox(height: SvSpace.s12),
      ],
    ],
  );
}

/// Streams a child's observations into [builder] (with the loading and
/// error states every caller needs).
class ObservationsOf extends StatelessWidget {
  const ObservationsOf({
    super.key,
    required this.repository,
    required this.studentId,
    required this.builder,
  });

  final FamilyRepository repository;
  final String studentId;
  final Widget Function(List<Observation>) builder;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Observation>>(
    stream: repository.observations(studentId),
    builder: (BuildContext context, AsyncSnapshot<List<Observation>> s) {
      if (s.hasError) {
        return BpCard(
          sand: true,
          child: Text(
            "Observations couldn't be loaded. Check your connection and try again.",
            style: Bp.sans(14, color: Bp.muted),
          ),
        );
      }
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      return builder(s.data!);
    },
  );
}

/// P04 / parent "{name}'s progress" with real observations.
class ChildGrowth extends StatelessWidget {
  const ChildGrowth({
    super.key,
    required this.studentId,
    required this.firstName,
    required this.repository,
  });

  final String studentId;
  final String firstName;
  final FamilyRepository repository;

  @override
  Widget build(BuildContext context) => TpPage(
    back: true,
    children: <Widget>[
      TpHeader(title: 'Musical Growth', subtitle: firstName, size: 30),
      const SizedBox(height: SvSpace.s8),
      Text(
        "$firstName's teacher writes observations on each area in words. "
        'There are no marks or scores.',
        style: Bp.sans(14, color: Bp.muted),
      ),
      const SizedBox(height: SvSpace.s16),
      ObservationsOf(
        repository: repository,
        studentId: studentId,
        builder: (List<Observation> o) => GrowthAreas(observations: o),
      ),
    ],
  );
}
