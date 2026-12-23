import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/config/env.dart';
import 'features/auth/auth_service.dart';
import 'features/auth/supabase_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthService? authService;
  if (Env.hasBackendConfig) {
    if (Env.supabasePublishableKey.startsWith('sb_secret_')) {
      throw StateError('A Supabase SECRET key was passed to the app. Use the publishable key.');
    }
    await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabasePublishableKey);
    authService = SupabaseAuthService(Supabase.instance.client, webClientId: Env.googleWebClientId);
  } else if (kReleaseMode) {
    throw StateError('Release build is missing SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY or '
        'GOOGLE_WEB_CLIENT_ID.');
  }
  runApp(NabadwipDarshanApp(authService: authService));
}
