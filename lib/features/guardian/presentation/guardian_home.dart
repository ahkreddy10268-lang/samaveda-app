import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/preview/preview_mode.dart';
import '../../admin/data/academy_records.dart';
import '../../admin/data/academy_repository.dart';
import '../../identity/domain/session.dart';
import '../blueprint/parent_data.dart';
import '../blueprint/pp_home.dart';
import '../blueprint/pp_shell.dart';

/// Signed-in parent or guardian: the Figma page "Parent Experience - Product
/// Blueprint" (`12578:20014`, D80; supersedes the Family/Hub/Discover/
/// Account shell). Debug preview builds show the frames' sample; real
/// accounts read only the children the academy linked to them (the server
/// rules enforce the guardian link) and see the frames' empty states.
class GuardianHome extends StatefulWidget {
  const GuardianHome({
    super.key,
    required this.session,
    required this.repository,
    required this.onSignOut,
    this.data,
  });

  final ActiveSession session;
  final AcademyRepository repository;
  final VoidCallback onSignOut;

  /// Overrides the data source (tests).
  final ParentData? data;

  @override
  State<GuardianHome> createState() => _GuardianHomeState();
}

class _GuardianHomeState extends State<GuardianHome> {
  StreamSubscription<List<StudentRecord>>? _kids;
  StreamSubscription<List<GuardianLink>>? _links;
  StreamSubscription<bool>? _learnerSub;
  bool _learner = false;
  List<StudentRecord>? _students;
  List<GuardianLink>? _linkList;
  bool _failed = false;

  bool get _local => widget.data != null || PreviewMode.enabled;

  @override
  void initState() {
    super.initState();
    if (!_local) _listen();
  }

  /// A fresh query per attempt; "Try Again" re-runs both.
  void _listen() {
    _kids?.cancel();
    _links?.cancel();
    _learnerSub?.cancel();
    final String id = widget.session.guardianId ?? '_';
    _failed = false;
    _students = null;
    _linkList = null;
    void fail(Object _) => mounted ? setState(() => _failed = true) : null;
    _kids = widget.repository
        .childrenOf(id)
        .listen(
          (List<StudentRecord> v) => setState(() => _students = v),
          onError: fail,
        );
    _links = widget.repository
        .linksOfGuardian(id)
        .listen(
          (List<GuardianLink> v) => setState(() => _linkList = v),
          onError: fail,
        );
    // Optional: a failed read only hides "Me", it never blocks the family.
    _learnerSub = widget.repository
        .guardianIsLearner(id)
        .listen((bool v) => setState(() => _learner = v), onError: (_) {});
  }

  @override
  void dispose() {
    _kids?.cancel();
    _links?.cancel();
    _learnerSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ParentData? fixed =
        widget.data ?? (PreviewMode.enabled ? ParentData.preview : null);
    if (fixed != null) {
      return ParentShell(
        session: widget.session,
        data: fixed,
        onSignOut: widget.onSignOut,
      );
    }
    if (_failed) return ParentNetworkError(onRetry: () => setState(_listen));
    final List<StudentRecord>? kids = _students;
    final List<GuardianLink>? links = _linkList;
    if (kids == null || links == null) return const ParentLoading();
    return ParentShell(
      session: widget.session,
      data: ParentData.forAccount(
        guardianId: widget.session.guardianId ?? '_',
        students: kids,
        links: links,
        account: widget.session.label,
        learner: _learner,
      ),
      onSignOut: widget.onSignOut,
    );
  }
}
