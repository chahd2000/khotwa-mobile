import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/models/orientation.dart';
import 'package:khotwa_tn/services/orientation_service.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalog();
  const service = OrientationService();

  TestAttempt firstOptionEverywhere(OrientationTest t) => TestAttempt(
        testId: t.id,
        takenAt: DateTime(2026),
        answers: [
          for (final q in t.questions) Answer(questionId: q.id, optionId: 0, answeredAt: DateTime(2026)),
        ],
      );

  test('Bac : top 5, mêmes domaines et scores que le site web', () {
    final t = catalog.testFor(StudyStatus.bac)!;
    expect(t.topN, 5);
    final r = service.computeTopDomains(firstOptionEverywhere(t), t, catalog.domains);
    expect(r.map((x) => x.domain.code), ['ing', 'sci', 'inf', 'ges', 'san']);
    expect(r.map((x) => x.score), [40, 35, 30, 20, 20]);
    expect(r.map((x) => x.rank), [1, 2, 3, 4, 5]);
  });

  test('Prépa : top 3', () {
    final t = catalog.testFor(StudyStatus.prepa)!;
    final r = service.computeTopDomains(firstOptionEverywhere(t), t, catalog.domains);
    expect(t.topN, 3);
    expect(r.length, 3);
    expect(r.every((x) => x.domain.target == StudyStatus.prepa), isTrue);
  });

  test('Licence : pas de test', () {
    expect(catalog.testFor(StudyStatus.licence), isNull);
    expect(service.hasTest(StudyStatus.licence), isFalse);
  });

  test('MBTI : égalité → première lettre de la paire', () {
    final qs = catalog.mbtiQuestions;
    final answers = {for (final q in qs) q.id: 0};
    final code = service.computeMbti(qs, answers);
    expect(code.length, 4);
    expect(catalog.mbtiTypes.any((t) => t.code == code), isTrue);
  });
}
