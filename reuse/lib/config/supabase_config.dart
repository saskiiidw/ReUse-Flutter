/// Konfigurasi Supabase.
/// Nilai default diambil dari `--dart-define`, atau dapat diisi langsung
/// untuk pengujian lokal (pastikan tidak di-commit ke git).
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://junivbasitakdkbdowea.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_JCeEcQSykFHq4ELowNOiDQ_Z42ZI9Nk',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
