import 'package:flutter/foundation.dart';

/// Roles from server-set custom claims. Never derived on the client.
enum AppRole {
  admin,
  staff,
  teacher,
  guardian,
  student;

  static AppRole? parse(Object? claim) {
    for (final AppRole r in values) {
      if (r.name == claim) return r;
    }
    return null;
  }

  /// Can open the academy administration area (actions still checked
  /// server-side; staff are branch-scoped).
  bool get isAdministrative => this == admin || this == staff;
}

/// Where the signed-in person stands. Screens switch on this.
sealed class Session {
  const Session();
}

class SessionLoading extends Session {
  const SessionLoading();
}

class SignedOut extends Session {
  const SignedOut();
}

/// A recognised account with a role.
@immutable
class ActiveSession extends Session {
  const ActiveSession({
    required this.uid,
    required this.role,
    this.label,
    this.branches = const <String>[],
    this.guardianId,
    this.studentId,
  });

  final String uid;
  final AppRole role;

  /// Email, phone or display name for headers.
  final String? label;
  final List<String> branches;
  final String? guardianId;
  final String? studentId;
}

/// Signed in, but the academy has not invited this phone/email.
class UnapprovedSession extends Session {
  const UnapprovedSession(this.identifier);
  final String identifier;
}

class DisabledSession extends Session {
  const DisabledSession();
}

/// The session could not be refreshed (revoked, deleted or expired).
class ExpiredSession extends Session {
  const ExpiredSession();
}

/// A sign-in problem with a message safe to show.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}
