import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/features/identity/data/identity_service.dart';

/// M06 rule: a network failure never signs the person out; only a server
/// rejection (disabled, revoked, deleted) ends the session.
class _User implements User {
  _User(this.failCode);
  final String failCode;

  @override
  String get uid => 'u1';

  @override
  Future<String> getIdToken([bool forceRefresh = false]) async =>
      throw FirebaseAuthException(code: failCode);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Auth implements FirebaseAuth {
  _Auth(this.currentUser);

  @override
  final User? currentUser;
  int signOuts = 0;

  @override
  Future<void> signOut() async => signOuts++;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('offline token refresh keeps the session', () async {
    final _Auth auth = _Auth(_User('network-request-failed'));
    await FirebaseIdentityService(auth: auth).recheck();
    expect(auth.signOuts, 0);
  });

  test('a disabled account is signed out', () async {
    final _Auth auth = _Auth(_User('user-disabled'));
    await FirebaseIdentityService(auth: auth).recheck();
    expect(auth.signOuts, 1);
  });
}
