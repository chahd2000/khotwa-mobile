import 'dart:convert';

import '../models/auth_models.dart';
import '../models/orientation.dart';
import '../models/profile.dart';
import 'key_value_store.dart';

/// Base locale de Khotwa : une collection JSON par clé.
///
/// Tous les services passent par cette classe. En mode en ligne, les
/// données de l'étudiant vont dans Supabase (userStore + onSaveStudent),
/// sans changer les services (voir docs/SUPABASE.md).
class LocalDatabase {
  LocalDatabase(this.store, {KeyValueStore? userStore, this.onSaveStudent}) : _user = userStore ?? store;

  /// Stockage des données générales (comptes en mode local).
  final KeyValueStore store;

  /// Stockage des données propres à l'étudiant (lectures, cases cochées…).
  /// En mode en ligne, c'est la table Supabase `user_kv`.
  final KeyValueStore _user;

  /// En mode en ligne, enregistre le profil dans la table Supabase `profiles`.
  final Future<void> Function(Student student)? onSaveStudent;

  static const _students = 'kh_students';
  static const _pending = 'kh_pending';
  static const _codes = 'kh_codes';
  static const _sessions = 'kh_sessions';
  static const _currentSession = 'kh_current_session';
  static const _seq = 'kh_seq_student';

  // ------------------------------------------------------------ Students
  Future<List<Student>> students() async {
    final raw = await store.readJson(_students) as List? ?? const [];
    return raw.map((s) => Student.fromJson(Map<String, dynamic>.from(s as Map))).toList();
  }

  Future<Student?> studentByEmail(String email) async {
    final e = normalizeEmail(email);
    for (final s in await students()) {
      if (s.email == e) return s;
    }
    return null;
  }

  Future<Student?> studentById(String id) async {
    for (final s in await students()) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<String> nextStudentId() async {
    final n = int.tryParse(await store.read(_seq) ?? '0') ?? 0;
    await store.write(_seq, '${n + 1}');
    return '${n + 1}';
  }

  Future<void> saveStudent(Student student) async {
    if (onSaveStudent != null) return onSaveStudent!(student);
    final all = await students();
    final i = all.indexWhere((s) => s.id == student.id);
    if (i >= 0) {
      all[i] = student;
    } else {
      all.add(student);
    }
    await store.writeJson(_students, all.map((s) => s.toJson()).toList());
  }

  Future<void> deleteStudent(String id) async {
    final all = await students()
      ..removeWhere((s) => s.id == id);
    await store.writeJson(_students, all.map((s) => s.toJson()).toList());
    for (final key in _perStudentKeys) {
      await _user.delete('$key$id');
    }
    final sessions = (await _sessionsList())..removeWhere((s) => s.studentId == id);
    await _saveSessions(sessions);
  }

  // ----------------------------------------------- PendingRegistration
  Future<PendingRegistration?> pending(String email) async {
    final raw = await store.readJson(_pending) as Map? ?? const {};
    final p = raw[normalizeEmail(email)];
    return p == null ? null : PendingRegistration.fromJson(Map<String, dynamic>.from(p as Map));
  }

  Future<void> savePending(PendingRegistration p) async {
    final raw = Map<String, dynamic>.from(await store.readJson(_pending) as Map? ?? const {});
    raw[p.email] = p.toJson();
    await store.writeJson(_pending, raw);
  }

  Future<void> deletePending(String email) async {
    final raw = Map<String, dynamic>.from(await store.readJson(_pending) as Map? ?? const {});
    raw.remove(normalizeEmail(email));
    await store.writeJson(_pending, raw);
  }

  // -------------------------------------------------- VerificationCode
  Future<List<VerificationCode>> _codesList() async {
    final raw = await store.readJson(_codes) as List? ?? const [];
    return raw.map((c) => VerificationCode.fromJson(Map<String, dynamic>.from(c as Map))).toList();
  }

  Future<VerificationCode?> latestCode(String email, String purposeCode) async {
    final e = normalizeEmail(email);
    VerificationCode? best;
    for (final c in await _codesList()) {
      if (c.email == e && c.purpose.code == purposeCode) {
        if (best == null || c.createdAt.isAfter(best.createdAt)) best = c;
      }
    }
    return best;
  }

  /// Enregistre un nouveau code et supprime les anciens du même e-mail et usage.
  Future<void> replaceCode(VerificationCode code) async {
    final all = (await _codesList())
      ..removeWhere((c) => c.email == code.email && c.purpose == code.purpose);
    all.add(code);
    await store.writeJson(_codes, all.map((c) => c.toJson()).toList());
  }

  Future<void> updateCode(VerificationCode code) async {
    final all = await _codesList();
    final i = all.indexWhere((c) =>
        c.email == code.email && c.purpose == code.purpose && c.createdAt == code.createdAt);
    if (i >= 0) all[i] = code;
    await store.writeJson(_codes, all.map((c) => c.toJson()).toList());
  }

  // ---------------------------------------------------------- Sessions
  Future<List<Session>> _sessionsList() async {
    final raw = await store.readJson(_sessions) as List? ?? const [];
    return raw.map((s) => Session.fromJson(Map<String, dynamic>.from(s as Map))).toList();
  }

  Future<void> _saveSessions(List<Session> all) =>
      store.writeJson(_sessions, all.map((s) => s.toJson()).toList());

  Future<void> saveSession(Session session) async {
    final all = (await _sessionsList())..removeWhere((s) => s.token == session.token);
    all.add(session);
    await _saveSessions(all);
  }

  Future<Session?> session(String token) async {
    for (final s in await _sessionsList()) {
      if (s.token == token) return s;
    }
    return null;
  }

  Future<String?> currentSessionToken() => store.read(_currentSession);

  Future<void> setCurrentSessionToken(String? token) =>
      token == null ? store.delete(_currentSession) : store.write(_currentSession, token);

  // ------------------------------------------- Données par étudiant
  static const _articleReads = 'kh_reads_';
  static const _checklist = 'kh_checklist_';
  static const _notifRead = 'kh_notif_read_';
  static const _settings = 'kh_settings_';
  static const _attempts = 'kh_attempts_';
  static const _choices = 'kh_choices_';
  static const _favorites = 'kh_favorites_';
  static const _rewards = 'kh_rewards_';

  static const _perStudentKeys = [
    _articleReads,
    _checklist,
    _notifRead,
    _settings,
    _attempts,
    _choices,
    _favorites,
    _rewards,
  ];

  /// ArticleRead : identifiant de l'article → date de lecture.
  Future<Map<int, DateTime>> articleReads(String studentId) async {
    final raw = await _user.readJson('$_articleReads$studentId') as Map? ?? const {};
    return raw.map((k, v) => MapEntry(int.parse(k as String), DateTime.parse(v as String)));
  }

  Future<void> saveArticleReads(String studentId, Map<int, DateTime> reads) => _user.writeJson(
      '$_articleReads$studentId', reads.map((k, v) => MapEntry('$k', v.toIso8601String())));

  /// ChecklistProgress : identifiant de la pièce → date où elle a été cochée.
  Future<Map<int, DateTime>> checkedPapers(String studentId) async {
    final raw = await _user.readJson('$_checklist$studentId') as Map? ?? const {};
    return raw.map((k, v) => MapEntry(int.parse(k as String), DateTime.parse(v as String)));
  }

  Future<void> saveCheckedPapers(String studentId, Map<int, DateTime> papers) => _user.writeJson(
      '$_checklist$studentId', papers.map((k, v) => MapEntry('$k', v.toIso8601String())));

  Future<Set<String>> readNotificationIds(String studentId) async {
    final raw = await _user.readJson('$_notifRead$studentId') as List? ?? const [];
    return raw.cast<String>().toSet();
  }

  Future<void> saveReadNotificationIds(String studentId, Set<String> ids) =>
      _user.writeJson('$_notifRead$studentId', ids.toList());

  Future<UserSettings> settings(String studentId) async {
    final raw = await _user.readJson('$_settings$studentId');
    return raw == null
        ? const UserSettings()
        : UserSettings.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> saveSettings(String studentId, UserSettings s) =>
      _user.writeJson('$_settings$studentId', s.toJson());

  Future<List<TestAttempt>> attempts(String studentId) async {
    final raw = await _user.readJson('$_attempts$studentId') as List? ?? const [];
    return raw.map((a) => TestAttempt.fromJson(Map<String, dynamic>.from(a as Map))).toList();
  }

  Future<void> addAttempt(String studentId, TestAttempt attempt) async {
    final all = await attempts(studentId)
      ..add(attempt);
    await _user.writeJson('$_attempts$studentId', all.map((a) => a.toJson()).toList());
  }

  Future<List<String>> choices(String studentId) async {
    final raw = await _user.readJson('$_choices$studentId') as List? ?? const [];
    return raw.cast<String>().toList();
  }

  Future<void> saveChoices(String studentId, List<String> ids) =>
      _user.writeJson('$_choices$studentId', ids);

  Future<Set<int>> favorites(String studentId) async {
    final raw = await _user.readJson('$_favorites$studentId') as List? ?? const [];
    return raw.cast<int>().toSet();
  }

  Future<void> saveFavorites(String studentId, Set<int> ids) =>
      _user.writeJson('$_favorites$studentId', ids.toList());

  /// Récompenses déjà gagnées (voir RewardService).
  Future<Set<String>> rewards(String studentId) async {
    final raw = await _user.readJson('$_rewards$studentId') as List? ?? const [];
    return raw.cast<String>().toSet();
  }

  Future<void> saveRewards(String studentId, Set<String> keys) =>
      _user.writeJson('$_rewards$studentId', keys.toList());


}

String normalizeEmail(String email) => email.trim().toLowerCase();

/// Petit utilitaire pour afficher un JSON lisible dans les journaux de debug.
String prettyJson(Object? o) => const JsonEncoder.withIndent('  ').convert(o);
