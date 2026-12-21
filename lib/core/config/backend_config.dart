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
/// règles RLS de la base (supabase/migrations/20261209000000_profils_etudiants.sql), pas du secret de cette clé.
class BackendConfig {
  BackendConfig._();

  static const _rawUrl = String.fromEnvironment('SUPABASE_URL');
  static const _rawKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// URL nettoyée : on garde seulement https://xxxx.supabase.co, même si
  /// le secret contient un espace, un « / » final, « /rest/v1 » ou le lien
  /// du tableau de bord (supabase.com/dashboard/project/xxxx).
  static String get supabaseUrl => normalizeUrl(_rawUrl);
  static String get supabaseAnonKey => _rawKey.trim();

  static bool get isCloud => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static String normalizeUrl(String raw) {
    var u = raw.trim();
    if (u.isEmpty) return u;
    final dash = RegExp(r'supabase\.com/dashboard/project/([a-z0-9]+)').firstMatch(u);
    if (dash != null) return 'https://${dash.group(1)}.supabase.co';
    if (!u.startsWith('http')) u = 'https://$u';
    final uri = Uri.tryParse(u);
    if (uri == null || uri.host.isEmpty) return u;
    return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
  }
}
