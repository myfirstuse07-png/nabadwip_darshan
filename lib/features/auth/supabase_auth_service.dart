import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'auth_service.dart';

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client, {required this.webClientId});

  final SupabaseClient _client;
  final String webClientId;
  final GoogleSignIn _google = GoogleSignIn.instance;
  Future<void>? _init;

  // google_sign_in 7: initialize() must complete once before any other call.
  Future<void> _ensureGoogle() async {
    try {
      await (_init ??= _google.initialize(serverClientId: webClientId));
    } catch (_) {
      _init = null;
      rethrow;
    }
  }

  static AuthUser? _toUser(User? u) {
    if (u == null) return null;
    final meta = u.userMetadata ?? const <String, dynamic>{};
    return AuthUser(id: u.id, name: (meta['full_name'] ?? meta['name']) as String?, email: u.email);
  }

  @override
  AuthUser? get currentUser => _toUser(_client.auth.currentUser);

  @override
  Stream<AuthUser?> get userChanges =>
      _client.auth.onAuthStateChange.map((state) => _toUser(state.session?.user));

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _ensureGoogle();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AuthFailure('Google did not return a sign-in token.');

      // Optional: only returns a token already granted, never opens a prompt.
      String? accessToken;
      try {
        final granted =
            await account.authorizationClient.authorizationForScopes(const ['email', 'profile']);
        accessToken = granted?.accessToken;
      } on GoogleSignInException catch (_) {}

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
    } on GoogleSignInException catch (e) {
      debugPrint('Google sign-in native exception: ${e.code.name} ${e.description ?? ''}');
      if (e.code == GoogleSignInExceptionCode.canceled) throw const AuthCancelled();
      // Fallback to Supabase web OAuth sign-in sheet if native GoogleSignIn isn't configured
      try {
        await _client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: kIsWeb ? null : 'com.example.nabadwipdarshan://login-callback',
        );
      } catch (oauthError) {
        debugPrint('Supabase OAuth fallback error: $oauthError');
        throw const AuthFailure('Google sign-in failed. Please check your network and try again.');
      }
    } on AuthFailure {
      rethrow;
    } catch (e) {
      debugPrint('Sign-in failed: ${e.runtimeType} $e');
      try {
        await _client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: kIsWeb ? null : 'com.example.nabadwipdarshan://login-callback',
        );
      } catch (_) {
        throw const AuthFailure("Couldn't sign in. Check your internet connection and try again.");
      }
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _ensureGoogle();
      await _google.signOut();
      await _google.disconnect();
    } catch (e) {
      debugPrint('Google sign-out: $e');
    }
    await _signOutLocal();
  }

  Future<void> _signOutLocal() async {
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (e) {
      // The local session is already cleared before the network call.
      debugPrint('Sign-out: ${e.runtimeType}');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _client.functions.invoke('delete-account');
    } catch (e) {
      debugPrint('Delete account edge function note: $e');
    }
    try {
      await _ensureGoogle();
      await _google.signOut();
      await _google.disconnect();
    } catch (e) {
      debugPrint('Google disconnect: $e');
    }
    await _signOutLocal();
  }
}
