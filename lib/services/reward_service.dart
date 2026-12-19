import '../data/local_database.dart';
import '../models/auth_models.dart';

/// Un niveau du système de points, avec son badge.
class RewardLevel {
  const RewardLevel({required this.minPoints, required this.emoji, required this.key});

  /// Points nécessaires pour l'atteindre.
  final int minPoints;
  final String emoji;

  /// Clé des textes : reward.level.<key> (nom) et reward.level.<key>.text (description).
  final String key;
}

/// Points et badges : ils encouragent l'étudiant à faire ce qui l'aide
/// vraiment (lire les conseils, faire le test, préparer ses papiers…).
///
/// Chaque récompense « une fois » n'est donnée qu'une seule fois : la liste
/// des récompenses déjà gagnées est gardée avec les données de l'étudiant.
class RewardService {
  RewardService({required this.db});

  final LocalDatabase db;

  /// Points de chaque action (les conseils lus : AppConfig.pointsPerArticle).
  static const riasecPoints = 30;
  static const dossierPoints = 20;
  static const newsSavedPoints = 10;
  static const chatPoints = 10;

  /// Les 5 niveaux, du premier au dernier.
  static const levels = [
    RewardLevel(minPoints: 0, emoji: '🌱', key: 'starter'),
    RewardLevel(minPoints: 50, emoji: '🔎', key: 'curious'),
    RewardLevel(minPoints: 100, emoji: '🧭', key: 'explorer'),
    RewardLevel(minPoints: 180, emoji: '🎒', key: 'ready'),
    RewardLevel(minPoints: 250, emoji: '🏆', key: 'champion'),
  ];

  /// Niveau atteint avec [points].
  static RewardLevel levelFor(int points) => levels.lastWhere((l) => points >= l.minPoints);

  /// Niveau suivant, ou null au dernier niveau.
  static RewardLevel? nextLevel(int points) {
    for (final l in levels) {
      if (l.minPoints > points) return l;
    }
    return null;
  }

  /// Avancement vers le niveau suivant, de 0 à 1 (1 au dernier niveau).
  static double progressToNext(int points) {
    final current = levelFor(points);
    final next = nextLevel(points);
    if (next == null) return 1;
    return (points - current.minPoints) / (next.minPoints - current.minPoints);
  }

  /// Récompenses déjà gagnées (ex. « riasec », « dossier_4 »).
  Future<Set<String>> earned(Student s) => db.rewards(s.id);

  /// Donne [points] pour [key] si ce n'est pas déjà fait. Renvoie vrai si c'est nouveau.
  Future<bool> award(Student s, String key, int points) async {
    final got = await db.rewards(s.id);
    if (!got.add(key)) return false;
    await db.saveRewards(s.id, got);
    s.points += points;
    await db.saveStudent(s);
    return true;
  }
}
