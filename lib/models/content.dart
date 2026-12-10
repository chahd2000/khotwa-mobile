import '../l10n/l10n_text.dart';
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
  final L10nText title;
  final L10nText summary;

  /// Pièces à préparer.
  final List<L10nText> requiredDocs;

  /// Organisme qui publie l'information.
  final L10nText source;
  final String? sourceUrl;

  /// Date de publication ou de dernière vérification.
  final DateTime? publishedAt;
  /// Date limite ; null = pas de date unique (portail ouvert selon le
  /// calendrier officiel, à vérifier sur la source).
  final DateTime? deadline;
  final String category;
  final L10nText categoryName;
  final List<StudyStatus> levels;

  /// Indicateur « urgent » posé dans les données (UML).
  final bool urgentFlag;
  final bool isExample;

  /// Nombre de jours avant la date limite (négatif si passée).
  int? daysLeft(DateTime now) {
    final dl = deadline;
    if (dl == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(dl.year, dl.month, dl.day);
    return end.difference(today).inDays;
  }

  bool isOpen(DateTime now) {
    final d = daysLeft(now);
    return d == null || d >= 0;
  }

  /// Urgent : indicateur posé, ou date limite dans 7 jours ou moins (règle du site).
  bool isUrgent(DateTime now, int withinDays) {
    final d = daysLeft(now);
    return d != null && d >= 0 && (urgentFlag || d <= withinDays);
  }

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        id: j['id'] as int,
        title: L10nText.from(j['title']),
        summary: L10nText.from(j['summary']),
        requiredDocs: l10nList(j['requiredDocs']),
        source: L10nText.from(j['source']),
        sourceUrl: j['sourceUrl'] as String?,
        publishedAt: j['publishedAt'] == null ? null : DateTime.parse(j['publishedAt'] as String),
        deadline: j['deadline'] == null ? null : DateTime.parse(j['deadline'] as String),
        category: j['category'] as String,
        categoryName: L10nText.from(j['categoryName']),
        levels: (j['levels'] as List).map((l) => StudyStatus.fromCode(l as String)).toList(),
        urgentFlag: j['urgent'] as bool? ?? false,
        isExample: j['isExample'] as bool? ?? true,
      );
}

class ArticleCategory {
  const ArticleCategory({required this.id, required this.name});

  final int id;
  final L10nText name;

  factory ArticleCategory.fromJson(Map<String, dynamic> j) =>
      ArticleCategory(id: j['id'] as int, name: L10nText.from(j['name']));
}

class ArticleSection {
  const ArticleSection({required this.order, required this.heading, required this.body});

  final int order;
  final L10nText heading;
  final L10nText body;

  factory ArticleSection.fromJson(Map<String, dynamic> j) => ArticleSection(
        order: j['order'] as int,
        heading: L10nText.from(j['heading']),
        body: L10nText.from(j['body']),
      );
}

/// Référence citée par un article (livre, étude, site officiel).
class ArticleSource {
  const ArticleSource({required this.label, this.url});

  final L10nText label;
  final String? url;

  factory ArticleSource.fromJson(Map<String, dynamic> j) =>
      ArticleSource(label: L10nText.from(j['label']), url: j['url'] as String?);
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
    this.sources = const [],
  });

  final int id;
  final L10nText title;
  final String emoji;
  final ArticleCategory category;
  final L10nText intro;
  final int readingMinutes;
  final List<ArticleSection> sections;

  /// Sources vérifiables de l'article (vide tant qu'elles ne sont pas fournies).
  final List<ArticleSource> sources;

  factory Article.fromJson(Map<String, dynamic> j, Map<int, ArticleCategory> categories) => Article(
        id: j['id'] as int,
        title: L10nText.from(j['title']),
        emoji: j['emoji'] as String,
        category: categories[j['categoryId'] as int]!,
        intro: L10nText.from(j['intro']),
        readingMinutes: j['readingMinutes'] as int,
        sections: (j['sections'] as List)
            .map((s) => ArticleSection.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList(),
        sources: (j['sources'] as List? ?? const [])
            .map((s) => ArticleSource.fromJson(Map<String, dynamic>.from(s as Map)))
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
/// la classe Notification de Flutter. Le texte affiché est construit par
/// l'écran, dans la langue choisie, à partir du type et des liens.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.read,
    this.newsId,
    this.articleId,
    this.daysLeft,
  });

  /// Identifiant stable, ex. « news-3 » ou « tip-2026-49 ».
  final String id;
  final NotificationType type;
  final DateTime createdAt;
  final bool read;
  final int? newsId;
  final int? articleId;

  /// Jours avant la date limite (actualités).
  final int? daysLeft;
}
