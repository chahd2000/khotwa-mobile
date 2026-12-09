import 'package:flutter/material.dart';

import '../data/key_value_store.dart';

/// Langues proposées par Khotwa.
enum AppLanguage {
  ar('ar', 'TN', 'الدارجة التونسية', 'عربي'),
  fr('fr', null, 'Français', 'FR'),
  en('en', null, 'English', 'EN');

  const AppLanguage(this.code, this.country, this.nativeName, this.short);

  final String code;
  final String? country;

  /// Nom de la langue écrit dans la langue elle-même.
  final String nativeName;

  /// Libellé court affiché sur le bouton de langue.
  final String short;

  Locale get locale => Locale(code, country);

  bool get isRtl => this == AppLanguage.ar;

  static AppLanguage? fromCode(String? code) {
    for (final l in AppLanguage.values) {
      if (l.code == code) return l;
    }
    return null;
  }
}

/// Langue choisie par l'utilisateur, enregistrée sur le téléphone.
///
/// Au tout premier lancement, [language] est null : l'app affiche l'écran
/// de choix de langue. Ensuite, l'icône 🌐 en haut permet d'en changer.
class LocaleController extends ChangeNotifier {
  LocaleController(this._store, this._language);

  static const _key = 'kh_language';

  final KeyValueStore _store;
  AppLanguage? _language;

  AppLanguage? get language => _language;

  bool get hasChosen => _language != null;

  /// Langue effective (arabe tunisien par défaut avant le choix).
  AppLanguage get effective => _language ?? AppLanguage.ar;

  static Future<LocaleController> load(KeyValueStore store) async =>
      LocaleController(store, AppLanguage.fromCode(await store.read(_key)));

  Future<void> choose(AppLanguage language) async {
    _language = language;
    notifyListeners();
    await _store.write(_key, language.code);
  }
}
