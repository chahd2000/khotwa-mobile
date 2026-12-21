import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/data/key_value_store.dart';
import 'package:khotwa_tn/data/local_database.dart';
import 'package:khotwa_tn/models/content.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/services/content_service.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalog();
  final content = ContentService(
    db: LocalDatabase(MemoryStore()),
    news: catalog.news,
    articles: catalog.articles,
    clock: () => DateTime(2026, 12, 21),
  );

  test('chaque niveau a ses propres conseils', () {
    for (final s in StudyStatus.values) {
      final mine = content.articlesFor(s);
      expect(mine.length, greaterThanOrEqualTo(6), reason: '$s');
      expect(mine.every((a) => a.isFor(s)), isTrue);
    }
    // Un conseil prépa n'apparaît pas pour un bachelier.
    expect(content.articlesFor(StudyStatus.bac).any((a) => a.levels.length == 1 && a.levels.first == StudyStatus.prepa),
        isFalse);
  });

  test('le conseil de la semaine vient du niveau de l\'étudiant', () {
    for (final s in StudyStatus.values) {
      expect(content.getWeeklyTip(s).article.isFor(s), isTrue, reason: '$s');
    }
  });

  test('chaque niveau a des actualités', () {
    for (final s in StudyStatus.values) {
      expect(catalog.news.any((n) => n.levels.contains(s)), isTrue, reason: '$s');
    }
  });

  test('les blocs riches sont bien lus', () {
    final blocks = catalog.articles.expand((a) => a.blocks).toList();
    expect(blocks.whereType<VideoBlock>().length, greaterThanOrEqualTo(15));
    expect(blocks.whereType<QuizBlock>(), isNotEmpty);
    expect(blocks.whereType<TestimonyBlock>(), isNotEmpty);
    expect(blocks.whereType<HelpBlock>(), isNotEmpty);
    expect(blocks.whereType<ToolBlock>().map((t) => t.tool).toSet(), {'pomodoro', 'breathing', 'budget'});
    // Chaque vidéo a un identifiant YouTube valide (11 caractères).
    for (final v in blocks.whereType<VideoBlock>()) {
      expect(RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(v.youtubeId), isTrue, reason: v.title);
    }
  });

  test('le conseil Pomodoro contient le vrai minuteur', () {
    final pomodoro = catalog.articles.firstWhere((a) => a.id == 4);
    expect(pomodoro.blocks.whereType<ToolBlock>().single.tool, 'pomodoro');
  });

  test('un test donne le bon résultat selon le total', () {
    final quiz = catalog.articles.expand((a) => a.blocks).whereType<QuizBlock>().first;
    expect(quiz.resultFor(0), quiz.results.first);
    expect(quiz.resultFor(quiz.maxScore), quiz.results.last);
    // Les résultats couvrent tous les totaux possibles, sans trou.
    for (var total = 0; total <= quiz.maxScore; total++) {
      expect(quiz.results.where((r) => total >= r.min && total <= r.max), hasLength(1), reason: 'total $total');
    }
  });

  test('un type de bloc inconnu est ignoré', () {
    expect(ArticleBlock.fromJson({'type': 'hologramme'}), isNull);
  });
}
