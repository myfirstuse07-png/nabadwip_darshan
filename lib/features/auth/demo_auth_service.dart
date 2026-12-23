import 'dart:async';
import 'auth_service.dart';

/// Fallback AuthService for testing the sign-in screen and Google authentication
/// when running without backend environment variables in debug mode.
class DemoAuthService implements AuthService {
  DemoAuthService([this._user]);

  AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get userChanges => _controller.stream;

  @override
  Future<void> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _user = const AuthUser(
      id: 'demo-google-user-id',
      name: 'Google User',
      email: 'user@gmail.com',
    );
    _controller.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    _user = null;
    _controller.add(null);
  }
}
