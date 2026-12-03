import '../data/local_database.dart';
import '../models/academic_profile.dart';
import '../models/auth_models.dart';
import '../models/profile.dart';
import 'content_service.dart';

/// Profil de l'étudiant (UML : ProfileService).
///
/// Avancement : résumé du profil, modification du nom et du profil
/// académique, paramètres. L'aide (HelpEntry) arrive dans la suite du projet.
class ProfileService {
  ProfileService({required this.db, required this.content});

  final LocalDatabase db;
  final ContentService content;

  Future<ProfileSummary> getProfile(Student s) async {
    final reads = await db.articleReads(s.id);
    return ProfileSummary(
      fullName: s.fullName,
      email: s.email,
      status: s.status,
      points: s.points,
      academicLine: academicLine(s.profile),
      articlesRead: reads.length,
      articlesTotal: content.articles.length,
    );
  }

  /// Ligne courte qui résume le profil académique.
  static String academicLine(AcademicProfile p) {
    if (p is BacProfile) return 'السكور FG : ${p.fg}';
    if (p is PrepaProfile) return 'ترتيبي : #${p.rank} · ${p.track.code}';
    if (p is LicenceProfile) {
      return p.field.isEmpty ? 'الإجازة · العام ${p.year}' : '${p.field} · العام ${p.year}';
    }
    return '';
  }

  Future<UserSettings> getSettings(Student s) => db.settings(s.id);

  Future<void> updateSettings(Student s, UserSettings settings) => db.saveSettings(s.id, settings);

  Future<void> updateAcademicProfile(Student s, AcademicProfile profile) async {
    s.profile = profile;
    await db.saveStudent(s);
  }

  Future<void> updateName(Student s, String fullName) async {
    s.fullName = fullName.trim();
    await db.saveStudent(s);
  }
}
