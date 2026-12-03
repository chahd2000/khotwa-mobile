import 'enums.dart';

class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.requiredDocs,
    required this.source,
    required this.sourceUrl,
    required this.publishedAt,
    required this.deadline,
    required this.category,
    required this.categoryName,
    required this.levels,
    required this.urgentFlag,
    required this.isExample,
  });

  final int id;
  final String title;
  final String summary;

  /// Corps de l'actualité : pièces à préparer.
  final List<String> requiredDocs;
  final String source;
  final String? sourceUrl;

  /// Date de publication ou de dernière vérification.
  final DateTime? publishedAt;
  final DateTime deadline;
  final String category;
  final String categoryName;
  final List<StudyStatus> levels;

  /// Indicateur « urgent » posé dans les données (UML).
  final bool urgentFlag;
  final bool isExample;

  /// Nombre de jours avant la date limite (négatif si passée).
  int daysLeft(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(deadline.year, deadline.month, deadline.day);
    return end.difference(today).inDays;
  }

  bool isOpen(DateTime now) => daysLeft(now) >= 0;

  /// Urgent : indicateur posé, ou date limite dans 7 jours ou moins (règle du site).
  bool isUrgent(DateTime now, int withinDays) {
    final d = daysLeft(now);
    return d >= 0 && (urgentFlag || d <= withinDays);
  }

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        id: j['id'] as int,
        title: j['title'] as String,
        summary: j['summary'] as String,
        requiredDocs: List<String>.from(j['requiredDocs'] as List),
        source: j['source'] as String,
        sourceUrl: j['sourceUrl'] as String?,
        publishedAt: j['publishedAt'] == null ? null : DateTime.parse(j['publishedAt'] as String),
        deadline: DateTime.parse(j['deadline'] as String),
        category: j['category'] as String,
        categoryName: j['categoryName'] as String,
        levels: (j['levels'] as List).map((l) => StudyStatus.fromCode(l as String)).toList(),
        urgentFlag: j['urgent'] as bool? ?? false,
        isExample: j['isExample'] as bool? ?? true,
      );
}

class ArticleCategory {
  const ArticleCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ArticleCategory.fromJson(Map<String, dynamic> j) =>
      ArticleCategory(id: j['id'] as int, name: j['name'] as String);
}

class ArticleSection {
  const ArticleSection({required this.order, required this.heading, required this.body});

  final int order;
  final String heading;
  final String body;

  factory ArticleSection.fromJson(Map<String, dynamic> j) => ArticleSection(
        order: j['order'] as int,
        heading: j['heading'] as String,
        body: j['body'] as String,
      );
}

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.emoji,
    required this.category,
    required this.intro,
    required this.readingMinutes,
    required this.sections,
  });

  final int id;
  final String title;
  final String emoji;
  final ArticleCategory category;
  final String intro;
  final int readingMinutes;
  final List<ArticleSection> sections;

  String get readingLabel => readingMinutes == 1
      ? 'دقيقة وحدة'
      : readingMinutes == 2
          ? 'دقيقتين'
          : '$readingMinutes دقايق';

  factory Article.fromJson(Map<String, dynamic> j, Map<int, ArticleCategory> categories) => Article(
        id: j['id'] as int,
        title: j['title'] as String,
        emoji: j['emoji'] as String,
        category: categories[j['categoryId'] as int]!,
        intro: j['intro'] as String,
        readingMinutes: j['readingMinutes'] as int,
        sections: (j['sections'] as List)
            .map((s) => ArticleSection.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList(),
      );
}

/// Article mis en avant pour la semaine.
class WeeklyTip {
  const WeeklyTip({required this.article, required this.weekStart});

  final Article article;
  final DateTime weekStart;
}

/// « Notification » dans l'UML. Renommée pour éviter le conflit avec
/// la classe Notification de Flutter.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.read,
    this.newsId,
    this.articleId,
  });

  /// Identifiant stable, ex. « news-3 » ou « tip-2026-49 ».
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool read;
  final int? newsId;
  final int? articleId;
}
