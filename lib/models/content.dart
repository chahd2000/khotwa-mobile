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
    this.levels = StudyStatus.values,
    this.blocks = const [],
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

  /// Niveaux concernés (Bac, Prépa, Licence) : chaque étudiant ne voit que les siens.
  final List<StudyStatus> levels;

  /// Contenu enrichi : vidéos, témoignages, tests, outils, liens, numéros d'aide.
  final List<ArticleBlock> blocks;

  bool isFor(StudyStatus status) => levels.contains(status);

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
        levels: j['levels'] == null
            ? StudyStatus.values
            : [for (final l in j['levels'] as List) StudyStatus.fromCode(l as String)],
        blocks: [
          for (final b in j['blocks'] as List? ?? const [])
            if (ArticleBlock.fromJson(Map<String, dynamic>.from(b as Map)) case final block?) block,
        ],
      );
}

// ---------------------------------------------------------------------------
// Blocs de contenu d'un conseil
// ---------------------------------------------------------------------------

/// Un bloc de contenu riche dans un conseil. Le type vient du champ « type »
/// du JSON ; un type inconnu est ignoré (une ancienne app ne plante pas).
sealed class ArticleBlock {
  const ArticleBlock();

  static ArticleBlock? fromJson(Map<String, dynamic> j) => switch (j['type']) {
        'video' => VideoBlock.fromJson(j),
        'testimony' => TestimonyBlock.fromJson(j),
        'quiz' => QuizBlock.fromJson(j),
        'tool' => ToolBlock.fromJson(j),
        'tips' => TipsBlock.fromJson(j),
        'links' => LinksBlock.fromJson(j),
        'help' => HelpBlock.fromJson(j),
        'action' => ActionBlock.fromJson(j),
        _ => null,
      };
}

L10nText? _maybe(Object? v) => v == null ? null : L10nText.from(v);

/// Vidéo YouTube : miniature, titre, chaîne ; s'ouvre dans YouTube.
class VideoBlock extends ArticleBlock {
  const VideoBlock({required this.youtubeId, required this.title, this.by, this.lang, this.note});

  final String youtubeId;
  final String title;
  final String? by;

  /// Langue de la vidéo : fr, ar, en.
  final String? lang;
  final L10nText? note;

  String get url => 'https://www.youtube.com/watch?v=$youtubeId';
  String get thumbnail => 'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';

  factory VideoBlock.fromJson(Map<String, dynamic> j) => VideoBlock(
        youtubeId: j['youtube'] as String,
        title: j['title'] as String,
        by: j['by'] as String?,
        lang: j['lang'] as String?,
        note: _maybe(j['note']),
      );
}

/// Témoignage réel : qui, ce qu'il raconte (résumé), lien vers la source.
class TestimonyBlock extends ArticleBlock {
  const TestimonyBlock({required this.who, required this.text, this.url});

  final L10nText who;
  final L10nText text;
  final String? url;

  factory TestimonyBlock.fromJson(Map<String, dynamic> j) =>
      TestimonyBlock(who: L10nText.from(j['who']), text: L10nText.from(j['text']), url: j['url'] as String?);
}

/// Auto-évaluation : questions notées, puis un résultat selon le total.
class QuizBlock extends ArticleBlock {
  const QuizBlock({
    required this.title,
    this.intro,
    required this.questions,
    required this.options,
    required this.results,
  });

  final L10nText title;
  final L10nText? intro;
  final List<L10nText> questions;
  final List<QuizOption> options;
  final List<QuizResult> results;

  int get maxScore => questions.length * options.map((o) => o.score).reduce((a, b) => a > b ? a : b);

  /// Résultat correspondant à un total.
  QuizResult resultFor(int total) =>
      results.firstWhere((r) => total >= r.min && total <= r.max, orElse: () => results.last);

  factory QuizBlock.fromJson(Map<String, dynamic> j) => QuizBlock(
        title: L10nText.from(j['title']),
        intro: _maybe(j['intro']),
        questions: [for (final q in j['questions'] as List) L10nText.from(q)],
        options: [
          for (final o in j['options'] as List)
            QuizOption(label: L10nText.from((o as Map)['label']), score: o['score'] as int),
        ],
        results: [
          for (final r in j['results'] as List)
            QuizResult(
              min: (r as Map)['min'] as int,
              max: r['max'] as int,
              title: L10nText.from(r['title']),
              text: L10nText.from(r['text']),
            ),
        ],
      );
}

class QuizOption {
  const QuizOption({required this.label, required this.score});

  final L10nText label;
  final int score;
}

class QuizResult {
  const QuizResult({required this.min, required this.max, required this.title, required this.text});

  final int min;
  final int max;
  final L10nText title;
  final L10nText text;
}

/// Outil interactif dans l'app : minuteur Pomodoro, respiration guidée, budget.
class ToolBlock extends ArticleBlock {
  const ToolBlock(this.tool);

  /// pomodoro · breathing · budget
  final String tool;

  factory ToolBlock.fromJson(Map<String, dynamic> j) => ToolBlock(j['tool'] as String);
}

/// Liste d'astuces courtes.
class TipsBlock extends ArticleBlock {
  const TipsBlock({required this.title, required this.items});

  final L10nText title;
  final List<L10nText> items;

  factory TipsBlock.fromJson(Map<String, dynamic> j) =>
      TipsBlock(title: L10nText.from(j['title']), items: [for (final i in j['items'] as List) L10nText.from(i)]);
}

/// Liens officiels ou utiles.
class LinksBlock extends ArticleBlock {
  const LinksBlock({required this.title, required this.items});

  final L10nText title;
  final List<ArticleSource> items;

  factory LinksBlock.fromJson(Map<String, dynamic> j) => LinksBlock(
        title: L10nText.from(j['title']),
        items: [for (final i in j['items'] as List) ArticleSource.fromJson(Map<String, dynamic>.from(i as Map))],
      );
}

/// Numéros d'aide (appel en un appui).
class HelpBlock extends ArticleBlock {
  const HelpBlock({required this.title, required this.items});

  final L10nText title;
  final List<HelpLine> items;

  factory HelpBlock.fromJson(Map<String, dynamic> j) => HelpBlock(
        title: L10nText.from(j['title']),
        items: [
          for (final i in j['items'] as List)
            HelpLine(
              label: L10nText.from((i as Map)['label']),
              phone: i['phone'] as String,
              note: _maybe(i['note']),
            ),
        ],
      );
}

class HelpLine {
  const HelpLine({required this.label, required this.phone, this.note});

  final L10nText label;
  final String phone;
  final L10nText? note;
}

/// Bouton vers un écran de l'app : riasec · specialties · documents · chat · resources.
class ActionBlock extends ArticleBlock {
  const ActionBlock({required this.label, required this.target});

  final L10nText label;
  final String target;

  factory ActionBlock.fromJson(Map<String, dynamic> j) =>
      ActionBlock(label: L10nText.from(j['label']), target: j['target'] as String);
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
