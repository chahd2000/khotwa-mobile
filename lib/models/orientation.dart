import '../l10n/l10n_text.dart';
import 'enums.dart';
import 'reference.dart';

class OptionWeight {
  const OptionWeight({required this.domainCode, required this.weight});

  final String domainCode;
  final double weight;

  factory OptionWeight.fromJson(Map<String, dynamic> j) => OptionWeight(
        domainCode: j['domain'] as String,
        weight: (j['weight'] as num).toDouble(),
      );
}

class AnswerOption {
  const AnswerOption({required this.id, required this.text, required this.weights});

  final int id;
  final L10nText text;
  final List<OptionWeight> weights;

  factory AnswerOption.fromJson(Map<String, dynamic> j) => AnswerOption(
        id: j['id'] as int,
        text: L10nText.from(j['text']),
        weights: (j['weights'] as List)
            .map((w) => OptionWeight.fromJson(Map<String, dynamic>.from(w as Map)))
            .toList(),
      );
}

class Question {
  const Question({
    required this.id,
    required this.order,
    required this.text,
    required this.options,
  });

  final int id;
  final int order;
  final L10nText text;
  final List<AnswerOption> options;

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: j['id'] as int,
        order: j['order'] as int,
        text: L10nText.from(j['text']),
        options: (j['options'] as List)
            .map((o) => AnswerOption.fromJson(Map<String, dynamic>.from(o as Map)))
            .toList(),
      );
}

class OrientationTest {
  const OrientationTest({
    required this.id,
    required this.targetStatus,
    required this.topN,
    required this.title,
    required this.questions,
  });

  final String id;
  final StudyStatus targetStatus;

  /// 5 pour le Bac, 3 pour la Prépa.
  final int topN;
  final L10nText title;
  final List<Question> questions;

  factory OrientationTest.fromJson(Map<String, dynamic> j) => OrientationTest(
        id: j['id'] as String,
        targetStatus: StudyStatus.fromCode(j['targetStatus'] as String),
        topN: j['topN'] as int,
        title: L10nText.from(j['title']),
        questions: (j['questions'] as List)
            .map((q) => Question.fromJson(Map<String, dynamic>.from(q as Map)))
            .toList(),
      );
}

class Answer {
  const Answer({required this.questionId, required this.optionId, required this.answeredAt});

  final int questionId;
  final int optionId;
  final DateTime answeredAt;

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'optionId': optionId,
        'answeredAt': answeredAt.toIso8601String(),
      };

  factory Answer.fromJson(Map<String, dynamic> j) => Answer(
        questionId: j['questionId'] as int,
        optionId: j['optionId'] as int,
        answeredAt: DateTime.parse(j['answeredAt'] as String),
      );
}

class DomainResult {
  const DomainResult({required this.domain, required this.score, required this.rank});

  final Domain domain;

  /// Pourcentage (0–100) des réponses qui favorisent ce domaine.
  final double score;
  final int rank;
}

/// Tentative de test, enregistrée avec ses résultats.
class TestAttempt {
  TestAttempt({
    required this.testId,
    required this.takenAt,
    required this.answers,
    this.results = const [],
  });

  final String testId;
  final DateTime takenAt;
  final List<Answer> answers;

  /// Résultats sauvegardés : code du domaine et score, dans l'ordre du classement.
  List<MapEntry<String, double>> results;

  Map<String, dynamic> toJson() => {
        'testId': testId,
        'takenAt': takenAt.toIso8601String(),
        'answers': answers.map((a) => a.toJson()).toList(),
        'results': results.map((e) => {'domain': e.key, 'score': e.value}).toList(),
      };

  factory TestAttempt.fromJson(Map<String, dynamic> j) => TestAttempt(
        testId: j['testId'] as String,
        takenAt: DateTime.parse(j['takenAt'] as String),
        answers: (j['answers'] as List)
            .map((a) => Answer.fromJson(Map<String, dynamic>.from(a as Map)))
            .toList(),
        results: (j['results'] as List? ?? const [])
            .map((r) => MapEntry(
                  (r as Map)['domain'] as String,
                  (r['score'] as num).toDouble(),
                ))
            .toList(),
      );
}

/// Test de personnalité MBTI (repris du site web, hors UML).
class MbtiType {
  const MbtiType({required this.code, required this.name, required this.careers});

  final String code;
  final L10nText name;
  final L10nText careers;

  factory MbtiType.fromJson(Map<String, dynamic> j) => MbtiType(
        code: j['code'] as String,
        name: L10nText.from(j['name']),
        careers: L10nText.from(j['careers']),
      );
}
