/// Configuración inyectada desde `.env` mediante:
///   flutter run --dart-define-from-file=.env
/// No se usa Supabase Auth. Los dos roles están quemados en la app.
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Acepta tanto la "anon key" clásica como la "publishable key" nueva.
  static String get supabaseKey =>
      anonKey.isNotEmpty ? anonKey : publishableKey;

  /// Los tests de widget desactivan Supabase para no dejar timers de
  /// GoTrue/Realtime pendientes al desmontar el árbol.
  static bool enableSupabase = true;

  static bool get hasSupabase =>
      enableSupabase && supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
