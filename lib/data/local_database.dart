import 'dart:convert';

import '../models/auth_models.dart';
import '../models/orientation.dart';
import '../models/profile.dart';
import 'key_value_store.dart';

/// Base locale de Khotwa : une collection JSON par clé.
///
/// Tous les services passent par cette classe. Pour passer à Firebase,
/// on remplace cette classe par une version Firestore qui garde les
/// mêmes méthodes (voir docs/FIREBASE.md).
class LocalDatabase {
  LocalDatabase(this.store);

  final KeyValueStore store;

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

  Future<Student?> studentById(int id) async {
    for (final s in await students()) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<int> nextStudentId() async {
    final n = int.tryParse(await store.read(_seq) ?? '0') ?? 0;
    await store.write(_seq, '${n + 1}');
    return n + 1;
  }

  Future<void> saveStudent(Student student) async {
    final all = await students();
    final i = all.indexWhere((s) => s.id == student.id);
    if (i >= 0) {
      all[i] = student;
    } else {
      all.add(student);
    }
    await store.writeJson(_students, all.map((s) => s.toJson()).toList());
  }

  Future<void> deleteStudent(int id) async {
    final all = await students()
      ..removeWhere((s) => s.id == id);
    await store.writeJson(_students, all.map((s) => s.toJson()).toList());
    for (final key in _perStudentKeys) {
      await store.delete('$key$id');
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
  static const _mbti = 'kh_mbti_';

  static const _perStudentKeys = [
    _articleReads,
    _checklist,
    _notifRead,
    _settings,
    _attempts,
    _choices,
    _favorites,
    _mbti,
  ];

  /// ArticleRead : identifiant de l'article → date de lecture.
  Future<Map<int, DateTime>> articleReads(int studentId) async {
    final raw = await store.readJson('$_articleReads$studentId') as Map? ?? const {};
    return raw.map((k, v) => MapEntry(int.parse(k as String), DateTime.parse(v as String)));
  }

  Future<void> saveArticleReads(int studentId, Map<int, DateTime> reads) => store.writeJson(
      '$_articleReads$studentId', reads.map((k, v) => MapEntry('$k', v.toIso8601String())));

  /// ChecklistProgress : identifiant de la pièce → date où elle a été cochée.
  Future<Map<int, DateTime>> checkedPapers(int studentId) async {
    final raw = await store.readJson('$_checklist$studentId') as Map? ?? const {};
    return raw.map((k, v) => MapEntry(int.parse(k as String), DateTime.parse(v as String)));
  }

  Future<void> saveCheckedPapers(int studentId, Map<int, DateTime> papers) => store.writeJson(
      '$_checklist$studentId', papers.map((k, v) => MapEntry('$k', v.toIso8601String())));

  Future<Set<String>> readNotificationIds(int studentId) async {
    final raw = await store.readJson('$_notifRead$studentId') as List? ?? const [];
    return raw.cast<String>().toSet();
  }

  Future<void> saveReadNotificationIds(int studentId, Set<String> ids) =>
      store.writeJson('$_notifRead$studentId', ids.toList());

  Future<UserSettings> settings(int studentId) async {
    final raw = await store.readJson('$_settings$studentId');
    return raw == null
        ? const UserSettings()
        : UserSettings.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> saveSettings(int studentId, UserSettings s) =>
      store.writeJson('$_settings$studentId', s.toJson());

  Future<List<TestAttempt>> attempts(int studentId) async {
    final raw = await store.readJson('$_attempts$studentId') as List? ?? const [];
    return raw.map((a) => TestAttempt.fromJson(Map<String, dynamic>.from(a as Map))).toList();
  }

  Future<void> addAttempt(int studentId, TestAttempt attempt) async {
    final all = await attempts(studentId)
      ..add(attempt);
    await store.writeJson('$_attempts$studentId', all.map((a) => a.toJson()).toList());
  }

  Future<List<String>> choices(int studentId) async {
    final raw = await store.readJson('$_choices$studentId') as List? ?? const [];
    return raw.cast<String>().toList();
  }

  Future<void> saveChoices(int studentId, List<String> ids) =>
      store.writeJson('$_choices$studentId', ids);

  Future<Set<int>> favorites(int studentId) async {
    final raw = await store.readJson('$_favorites$studentId') as List? ?? const [];
    return raw.cast<int>().toSet();
  }

  Future<void> saveFavorites(int studentId, Set<int> ids) =>
      store.writeJson('$_favorites$studentId', ids.toList());

  Future<String?> mbtiType(int studentId) => store.read('$_mbti$studentId');

  Future<void> saveMbtiType(int studentId, String code) => store.write('$_mbti$studentId', code);
}

String normalizeEmail(String email) => email.trim().toLowerCase();

/// Petit utilitaire pour afficher un JSON lisible dans les journaux de debug.
String prettyJson(Object? o) => const JsonEncoder.withIndent('  ').convert(o);
