import 'dart:async';
import 'package:nabadwip_darshan/features/auth/auth_service.dart';

const testUser = AuthUser(id: 'u1', name: 'Test User', email: 'test@example.com');

class FakeAuthService implements AuthService {
  FakeAuthService([this._user]);
  AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();
  int signInCalls = 0;
  int deleteCalls = 0;
  Completer<void>? pendingSignIn;

  void emit(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  AuthUser? get currentUser => _user;
  @override
  Stream<AuthUser?> get userChanges => _controller.stream;
  @override
  Future<void> signInWithGoogle() async {
    signInCalls++;
    await pendingSignIn?.future;
  }

  @override
  Future<void> signOut() async => emit(null);
  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    emit(null);
  }
}
