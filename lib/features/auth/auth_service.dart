import 'package:flutter/widgets.dart';

class AuthUser {
  const AuthUser({required this.id, this.name, this.email});
  final String id;
  final String? name;
  final String? email;
}

/// The user closed the Google sheet. Show nothing.
class AuthCancelled implements Exception {
  const AuthCancelled();
}

/// [message] is safe to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

abstract class AuthService {
  AuthUser? get currentUser;
  Stream<AuthUser?> get userChanges;
  Future<void> signInWithGoogle();
  Future<void> signOut();
  Future<void> deleteAccount();
}

class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.service, required this.user, required super.child});
  final AuthService service;
  final AuthUser? user;

  static AuthScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>();

  @override
  bool updateShouldNotify(AuthScope old) => old.user != user || old.service != service;
}
