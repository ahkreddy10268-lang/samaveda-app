import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

import '../../teacher/blueprint/tp_classes.dart' show dayLabel, timeLabel;
import '../data/academy_records.dart';
import 'admin_common.dart';
import 'admin_shell.dart' show AdminContext;

/// AE04/AE05: make-up class requests from families, confirmed or declined by
/// the branch. Confirming adds the student to that class.
class MakeupRequestsScreen extends StatelessWidget {
  const MakeupRequestsScreen({super.key, required this.ctx});

  final AdminContext ctx;

  Future<void> _decide(
    BuildContext context,
    MakeupRequest r, {
    required bool confirm,
  }) async {
    final String? note = await askNote(
      context,
      confirm ? 'Confirm this make-up?' : 'Decline this make-up?',
    );
    if (note == null || !context.mounted) return;
    await runPrivileged(
      context,
      ctx.identity,
      () => ctx.repository.decideMakeup(
        r.id,
        confirm: confirm,
        note: note.isEmpty ? null : note,
      ),
      success: confirm
          ? 'Make-up confirmed. ${r.studentName} is added to the class.'
          : 'Make-up declined. The family will see your note.',
    );
  }

  @override
  Widget build(BuildContext context) => DetailPage(
    title: 'Make-up requests',
    subtitle: 'Families asking for another class time',
    children: <Widget>[
      const SizedBox(height: SvSpace.s16),
      RecordStream<MakeupRequest>(
        stream: ctx.repository.makeupRequests(ctx.session),
        empty: 'No make-up requests waiting.',
        builder: (BuildContext context, List<MakeupRequest> list) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final MakeupRequest r in list)
              Card(
                margin: const EdgeInsets.only(bottom: SvSpace.s12),
                child: Padding(
                  padding: const EdgeInsets.all(SvSpace.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        r.studentName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${r.className} · ${dayLabel(r.date)}, '
                        '${timeLabel(r.startTime)}',
                      ),
                      Text(
                        'Missed ${dayLabel(r.missedDate)} · '
                        '${branchName(r.branchId)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: SvSpace.s8),
                      Wrap(
                        spacing: SvSpace.s8,
                        children: <Widget>[
                          SvPill(
                            label: 'Confirm',
                            onPressed: () => _decide(context, r, confirm: true),
                            expand: false,
                          ),
                          SvPill(
                            label: 'Decline',
                            onPressed: () =>
                                _decide(context, r, confirm: false),
                            style: SvPillStyle.outlined,
                            expand: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
