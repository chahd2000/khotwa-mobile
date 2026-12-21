import '../core/config/app_config.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../models/content.dart';
import '../models/enums.dart';

/// Actualités et conseils (UML : ContentService).
class ContentService {
  ContentService({
    required this.db,
    required this.news,
    required this.articles,
    Clock? clock,
  }) : clock = clock ?? systemClock;

  final LocalDatabase db;
  final List<NewsItem> news;
  final List<Article> articles;
  final Clock clock;

  bool isUrgent(NewsItem n) => n.isUrgent(clock(), AppConfig.urgentWithinDays);

  /// Urgentes d'abord, puis ouvertes par date limite, puis fermées.
  List<NewsItem> getNews() {
    final now = clock();
    int group(NewsItem n) => isUrgent(n) ? 0 : (n.isOpen(now) ? 1 : 2);
    return [...news]..sort((a, b) {
        final g = group(a).compareTo(group(b));
        if (g != 0) return g;
        final da = a.deadline, db = b.deadline;
        // Sans date unique : après les offres datées.
        if (da == null || db == null) return da == null ? (db == null ? 0 : 1) : -1;
        return group(a) == 2 ? db.compareTo(da) : da.compareTo(db);
      });
  }

  /// Les [n] prochaines actualités ouvertes pour le niveau de l'étudiant.
  List<NewsItem> getLatestNews(int n, StudyStatus status) {
    final now = clock();
    return getNews().where((x) => x.isOpen(now) && x.levels.contains(status)).take(n).toList();
  }

  NewsItem? getNewsDetail(int id) {
    for (final n in news) {
      if (n.id == id) return n;
    }
    return null;
  }

  Future<Map<int, DateTime>> readArticles(Student student) => db.articleReads(student.id);

  Article? getArticle(int id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// Enregistre la lecture une seule fois et ajoute les points.
  /// Renvoie vrai si c'était une nouvelle lecture.
  Future<bool> markAsRead(Student student, Article article) async {
    final reads = await db.articleReads(student.id);
    if (reads.containsKey(article.id)) return false;
    reads[article.id] = clock();
    await db.saveArticleReads(student.id, reads);
    student.points += AppConfig.pointsPerArticle;
    await db.saveStudent(student);
    return true;
  }

  /// Conseils d'un niveau (Bac, Prépa ou Licence).
  List<Article> articlesFor(StudyStatus status) => [for (final a in articles) if (a.isFor(status)) a];

  /// Conseil de la semaine : tourne chaque semaine dans les conseils du niveau
  /// de l'étudiant (tous les conseils si aucun niveau n'est donné).
  WeeklyTip getWeeklyTip([StudyStatus? status]) {
    final now = clock();
    final jan1 = DateTime(now.year, 1, 1);
    final week = now.difference(jan1).inDays ~/ 7;
    final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final pool = status == null ? articles : articlesFor(status);
    final list = pool.isEmpty ? articles : pool;
    return WeeklyTip(article: list[week % list.length], weekStart: weekStart);
  }

  // ---- Favoris (dates limites sauvegardées, repris du site web) ----
  Future<Set<int>> favorites(Student s) => db.favorites(s.id);

  Future<bool> toggleFavorite(Student s, int newsId) async {
    final f = await db.favorites(s.id);
    final added = f.add(newsId);
    if (!added) f.remove(newsId);
    await db.saveFavorites(s.id, f);
    return added;
  }
}
