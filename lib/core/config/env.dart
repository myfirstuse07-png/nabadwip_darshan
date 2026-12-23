/// Public client configuration, injected with --dart-define-from-file.
/// Never add a secret or service_role key here.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ktewkoiihpjqjbqmnihq.supabase.co',
  );
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_ceR3Y1AGx9jD3ePrRvmRDA_6yYAoDdE',
  );
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '438688733187-9n0svijmunif0rlo68e2j4tgk9nu3227.apps.googleusercontent.com',
  );
  static const privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: 'https://example.com/privacy',
  );
  static const termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://example.com/terms',
  );

  static bool get hasBackendConfig =>
      supabaseUrl != '' && supabasePublishableKey != '' && googleWebClientId != '';
}
