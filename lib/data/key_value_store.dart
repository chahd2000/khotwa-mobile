import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stockage clé/valeur minimal. Remplaçable par Firestore plus tard
/// sans toucher aux services.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);

  Future<dynamic> readJson(String key) async {
    final raw = await read(key);
    return raw == null ? null : jsonDecode(raw);
  }

  Future<void> writeJson(String key, Object? value) => write(key, jsonEncode(value));
}

/// Stockage sur le téléphone (SharedPreferences).
class SharedPrefsStore extends KeyValueStore {
  SharedPrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPrefsStore> open() async =>
      SharedPrefsStore(await SharedPreferences.getInstance());

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> delete(String key) => _prefs.remove(key);
}

/// Stockage en mémoire, utilisé par les tests.
class MemoryStore extends KeyValueStore {
  final Map<String, String> data = {};

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> delete(String key) async => data.remove(key);
}
