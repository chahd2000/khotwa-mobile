import 'package:flutter/widgets.dart';

/// Texte de contenu disponible en plusieurs langues.
///
/// Dans les fichiers JSON, un champ peut être une simple chaîne (arabe
/// tunisien) ou un objet {"ar": "...", "fr": "...", "en": "..."}.
/// S'il manque une langue, on affiche l'arabe, puis la première disponible.
class L10nText {
  const L10nText(this.values);

  final Map<String, String> values;

  factory L10nText.from(dynamic json) {
    if (json is Map) {
      return L10nText(json.map((k, v) => MapEntry(k as String, v as String)));
    }
    return L10nText({'ar': json as String});
  }

  static L10nText? maybe(dynamic json) => json == null ? null : L10nText.from(json);

  String of(String lang) => values[lang] ?? values['ar'] ?? values.values.first;

  /// Texte dans la langue de l'écran courant.
  String on(BuildContext context) => of(Localizations.localeOf(context).languageCode);

  /// Vrai si le texte est traduit dans cette langue (pas de repli).
  bool has(String lang) => values.containsKey(lang);

  /// Utile pour la recherche : toutes les langues à la suite.
  String get all => values.values.join(' ');
}

List<L10nText> l10nList(dynamic json) => (json as List).map(L10nText.from).toList();
