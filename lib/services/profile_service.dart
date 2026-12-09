import '../core/config/app_config.dart';
import '../data/local_database.dart';
import '../models/academic_profile.dart';
import '../models/auth_models.dart';
import '../models/enums.dart';
import '../models/orientation.dart';
import '../models/profile.dart';
import 'content_service.dart';
import 'document_vault_service.dart';

/// Profil, paramètres, aide, choix ordonnés (UML : ProfileService).
class ProfileService {
  ProfileService({
    required this.db,
    required this.content,
    required this.vault,
    required this.help,
  });

  final LocalDatabase db;
  final ContentService content;
  final DocumentVaultService vault;
  final List<HelpEntry> help;

  Future<ProfileSummary> getProfile(Student s) async {
    final reads = await db.articleReads(s.id);
    final progress = await vault.getOverallProgress(s);
    return ProfileSummary(
      fullName: s.fullName,
      email: s.email,
      status: s.status,
      points: s.points,
      articlesRead: reads.length,
      articlesTotal: content.articles.length,
      documentsPercent: (progress.percent() * 100).round(),
    );
  }

  Future<UserSettings> getSettings(Student s) => db.settings(s.id);

  Future<void> updateSettings(Student s, UserSettings settings) => db.saveSettings(s.id, settings);

  List<HelpEntry> getHelpEntries() => help;

  Future<void> updateAcademicProfile(Student s, AcademicProfile profile) async {
    s.profile = profile;
    await db.saveStudent(s);
  }

  Future<void> updateName(Student s, String fullName) async {
    s.fullName = fullName.trim();
    await db.saveStudent(s);
  }

  // ---- Tests ----
  Future<TestAttempt?> lastAttempt(Student s, String testId) async {
    final all = (await db.attempts(s.id)).where((a) => a.testId == testId).toList();
    return all.isEmpty ? null : all.last;
  }

  Future<void> saveAttempt(Student s, TestAttempt a) => db.addAttempt(s.id, a);

  Future<String?> mbtiType(Student s) => db.mbtiType(s.id);

  Future<void> saveMbti(Student s, String code) => db.saveMbtiType(s.id, code);

  // ---- Choix ordonnés (« mes vœux ») ----
  int maxChoices(StudyStatus status) => status == StudyStatus.bac
      ? AppConfig.maxChoicesBac
      : status == StudyStatus.prepa
          ? AppConfig.maxChoicesPrepa
          : 0;

  Future<List<String>> choices(Student s) => db.choices(s.id);

  /// Ajoute une spécialité. Renvoie une clé d'erreur traduisible, ou null si c'est fait.
  Future<String?> addChoice(Student s, String specialtyId) async {
    final list = await db.choices(s.id);
    if (list.contains(specialtyId)) return 'choices.already';
    final max = maxChoices(s.status);
    if (list.length >= max) return 'choices.full';
    list.add(specialtyId);
    await db.saveChoices(s.id, list);
    return null;
  }

  Future<void> removeChoice(Student s, String specialtyId) async {
    final list = await db.choices(s.id)
      ..remove(specialtyId);
    await db.saveChoices(s.id, list);
  }

  Future<void> moveChoice(Student s, int from, int to) async {
    final list = await db.choices(s.id);
    if (from < 0 || from >= list.length || to < 0 || to >= list.length) return;
    final item = list.removeAt(from);
    list.insert(to, item);
    await db.saveChoices(s.id, list);
  }
}
