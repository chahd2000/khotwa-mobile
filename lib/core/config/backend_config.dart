/// Connexion au back-end Supabase.
///
/// Les deux valeurs se trouvent dans Supabase → Project Settings → API.
/// Elles sont passées au lancement, sans être écrites dans le code :
///
///   flutter run --dart-define-from-file=env.json
///
/// avec un fichier env.json (non envoyé sur GitHub, voir env.example.json) :
///   { "SUPABASE_URL": "https://xxxx.supabase.co", "SUPABASE_ANON_KEY": "eyJ..." }
///
/// Sur GitHub, la CI les lit dans les « secrets » du dépôt pour fabriquer
/// l'APK. Sans ces valeurs, l'app démarre en mode local (code affiché à
/// l'écran), ce qui sert aux tests et à une démo sans Internet.
///
/// La clé « anon » est faite pour être dans une app : la sécurité vient des
/// règles RLS de la base (supabase/schema.sql), pas du secret de cette clé.
class BackendConfig {
  BackendConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isCloud => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
