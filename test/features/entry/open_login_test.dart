// Runs only with the owner's open-login build flag:
//   flutter test --dart-define=OPEN_LOGIN=true test/features/entry/open_login_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hemanthreddy/core/preview/preview_mode.dart';
import 'package:hemanthreddy/features/entry/app_auth_port.dart';
import 'package:hemanthreddy/features/entry/entry_contract.dart';
import 'package:hemanthreddy/features/identity/data/preview_identity_service.dart';
import 'package:hemanthreddy/features/identity/domain/session.dart';

void main() {
  const bool skip = !PreviewMode.openLogin;

  Future<AppRole> signIn(
    String role, {
    String email = '',
    bool phone = false,
  }) async {
    PreviewMode.openRole = role;
    final PreviewIdentityService service = PreviewIdentityService();
    final AppAuthPort port = AppAuthPort(SharedSessionService(service));
    final AuthOutcome outcome = phone
        ? await port.sendPhoneCode('').then((AuthOutcome sent) {
            expect(sent, isA<AuthCodeSent>());
            return port.verifyPhoneCode('');
          })
        : await port.signInWithEmail(email, '');
    expect(outcome, isA<AuthSignedIn>(), reason: role);
    final Session s = await service.sessions().first;
    return (s as ActiveSession).role;
  }

  test('blank phone and code sign a parent in', () async {
    expect(await signIn('guardian', phone: true), AppRole.guardian);
  }, skip: skip);

  test('blank email and password sign each role in', () async {
    expect(await signIn('student'), AppRole.student);
    expect(await signIn('teacher'), AppRole.teacher);
    expect(await signIn('admin'), AppRole.admin);
    expect(await signIn('teacher', email: 'staff@x'), AppRole.staff);
  }, skip: skip);

  test('the explicit preview flag still refuses a backend', () {
    expect(
      () => PreviewMode.checkCompatible(preview: true, backendEnabled: true),
      throwsStateError,
    );
  });
}
