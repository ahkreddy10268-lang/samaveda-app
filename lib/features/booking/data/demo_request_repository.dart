import '../domain/demo_request.dart';

/// Sends free demo class requests to the academy.
///
/// Contract: return [DemoRequestSubmitted] only after the backend has
/// durably stored the request (e.g. a Firestore write acknowledged by the
/// server). Any doubt is a [DemoRequestFailed].
abstract interface class DemoRequestRepository {
  /// False while no backend is configured; screens then label the flow as a
  /// preview that will not be sent.
  bool get isLive;

  Future<SubmissionResult> submit(DemoRequest request);
}

/// Used until a backend is configured: never sends, never pretends to.
///
/// ponytail: replace with a Firestore-backed implementation once the
/// academy's Firebase project exists (see the Milestone 4 report).
class UnconnectedDemoRequestRepository implements DemoRequestRepository {
  const UnconnectedDemoRequestRepository();

  @override
  bool get isLive => false;

  @override
  Future<SubmissionResult> submit(DemoRequest request) async =>
      const DemoRequestNotConnected();
}
