import 'package:cloud_functions/cloud_functions.dart';

import '../../../core/backend/backend.dart';
import '../domain/demo_request.dart';
import 'demo_request_repository.dart';

/// Sends requests through the `submitDemoRequest` Cloud Function, which
/// validates, rate-limits and stores them. Reports "submitted" only when
/// the function returns the stored request's reference.
class FunctionsDemoRequestRepository implements DemoRequestRepository {
  const FunctionsDemoRequestRepository();

  @override
  bool get isLive => true;

  @override
  Future<SubmissionResult> submit(DemoRequest request) async {
    try {
      final HttpsCallableResult<dynamic> r = await Backend.functions
          .httpsCallable('submitDemoRequest')
          // ponytail: synthetic until the academy approves consent and live
          // personal data is switched on server-side.
          .call(<String, dynamic>{...request.toJson(), 'synthetic': true});
      final Object? reference = (r.data as Map?)?['reference'];
      return reference is String
          ? DemoRequestSubmitted(reference)
          : const DemoRequestFailed();
    } on FirebaseFunctionsException catch (e) {
      return switch (e.code) {
        'unavailable' => const DemoRequestUnreachable(),
        'deadline-exceeded' => const DemoRequestFailed(unclear: true),
        _ => const DemoRequestFailed(),
      };
    } catch (_) {
      return const DemoRequestFailed();
    }
  }
}
