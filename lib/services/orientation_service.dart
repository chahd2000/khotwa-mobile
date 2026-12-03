import '../models/enums.dart';
import '../models/orientation.dart';
import '../models/reference.dart';

/// Calcule les domaines les plus adaptés (UML : OrientationService).
///
/// Chaque réponse choisie porte des poids (OptionWeight) vers des domaines.
/// On additionne les poids par domaine, puis on garde le top N (5 pour
/// le Bac, 3 pour la Prépa). Score affiché : poids du domaine divisé par
/// le nombre de réponses, en pourcentage plafonné à 100 (comme le site).
class OrientationService {
  const OrientationService();

  List<DomainResult> computeTopDomains(
    TestAttempt attempt,
    OrientationTest test,
    List<Domain> domains,
  ) {
    final totals = <String, double>{};
    final firstSeen = <String, int>{};
    var order = 0;
    for (final answer in attempt.answers) {
      final q = test.questions.firstWhere((q) => q.id == answer.questionId);
      final option = q.options.firstWhere((o) => o.id == answer.optionId);
      for (final w in option.weights) {
        totals[w.domainCode] = (totals[w.domainCode] ?? 0) + w.weight;
        firstSeen.putIfAbsent(w.domainCode, () => order++);
      }
    }
    final answered = attempt.answers.isEmpty ? 1 : attempt.answers.length;
    final codes = totals.keys.toList()
      ..sort((a, b) {
        final c = totals[b]!.compareTo(totals[a]!);
        return c != 0 ? c : firstSeen[a]!.compareTo(firstSeen[b]!);
      });

    final results = <DomainResult>[];
    for (final code in codes) {
      if (results.length >= test.topN) break;
      Domain? domain;
      for (final d in domains) {
        if (d.code == code && d.target == test.targetStatus) domain = d;
      }
      if (domain == null) continue;
      var pct = (100 * totals[code]! / answered).roundToDouble();
      if (pct > 100) pct = 100;
      results.add(DomainResult(domain: domain, score: pct, rank: results.length + 1));
    }
    return results;
  }

  /// MBTI : on compte les lettres E/I, S/N, T/F, J/P ; en cas d'égalité
  /// la première lettre de la paire l'emporte (règle du site web).
  String computeMbti(List<Question> questions, Map<int, int> answers) {
    final count = <String, int>{};
    answers.forEach((questionId, optionId) {
      final q = questions.firstWhere((q) => q.id == questionId);
      final o = q.options.firstWhere((o) => o.id == optionId);
      for (final w in o.weights) {
        count[w.domainCode] = (count[w.domainCode] ?? 0) + 1;
      }
    });
    const pairs = [
      ['E', 'I'],
      ['S', 'N'],
      ['T', 'F'],
      ['J', 'P'],
    ];
    return pairs.map((p) => (count[p[1]] ?? 0) > (count[p[0]] ?? 0) ? p[1] : p[0]).join();
  }

  bool hasTest(StudyStatus status) => status != StudyStatus.licence;
}
