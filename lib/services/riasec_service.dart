import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/l10n_text.dart';

/// Une question du test RIASEC (table riasec_questions).
class RiasecQuestion {
  const RiasecQuestion({required this.id, required this.dimension, required this.text});

  final int id;

  /// R, I, A, S, E ou C.
  final String dimension;
  final L10nText text;

  factory RiasecQuestion.fromRow(Map<String, dynamic> r) => RiasecQuestion(
        id: r['id'] as int,
        dimension: r['dimension'] as String,
        text: L10nText.from(r['text']),
      );
}

/// Un domaine ou une spécialité proposés par la fonction serveur.
class RiasecSuggestion {
  const RiasecSuggestion({required this.code, required this.name, this.place});

  /// Code du domaine, ou identifiant de la spécialité.
  final String code;
  final L10nText name;

  /// Établissement (spécialités seulement).
  final L10nText? place;
}

/// Résultat du test : code à 3 lettres, pourcentages et recommandations.
class RiasecResult {
  const RiasecResult({
    required this.code,
    required this.scores,
    this.domains = const [],
    this.specialties = const [],
  });

  /// Ex. « IRC ».
  final String code;

  /// Pourcentage par lettre, ex. {"R": 80, "I": 93, …}.
  final Map<String, int> scores;
  final List<RiasecSuggestion> domains;
  final List<RiasecSuggestion> specialties;

  static Map<String, int> _scores(dynamic raw) =>
      (raw as Map).map((k, v) => MapEntry(k as String, (v as num).round()));

  /// Réponse de la fonction serveur riasec-score.
  factory RiasecResult.fromFunction(Map<String, dynamic> j) => RiasecResult(
        code: j['code'] as String,
        scores: _scores(j['scores']),
        domains: [
          for (final d in j['recommended_domains'] as List)
            RiasecSuggestion(code: d['code'] as String, name: L10nText.from(d['name'])),
        ],
        specialties: [
          for (final s in j['recommended_specialties'] as List)
            RiasecSuggestion(
              code: s['id'] as String,
              name: L10nText.from(s['name']),
              place: s['institutions'] == null ? null : L10nText.from(s['institutions']['name']),
            ),
        ],
      );
}

/// Test RIASEC : questions lues dans la base, calcul fait par notre
/// fonction serveur (supabase/functions/riasec-score).
class RiasecService {
  RiasecService(this.client);

  final SupabaseClient client;

  /// Les questions, dans l'ordre du test.
  Future<List<RiasecQuestion>> questions() async {
    final rows = await client.from('riasec_questions').select().order('sort');
    return [for (final r in rows) RiasecQuestion.fromRow(r)];
  }

  /// Envoie les réponses (id de question → note de 1 à 5) au serveur.
  Future<RiasecResult> submit(Map<int, int> answers) async {
    final res = await client.functions.invoke('riasec-score', body: {
      'answers': [
        for (final e in answers.entries) {'question_id': e.key, 'score': e.value},
      ],
    });
    return RiasecResult.fromFunction(Map<String, dynamic>.from(res.data as Map));
  }

  /// Dernier résultat enregistré de l'étudiant connecté (sans les
  /// recommandations, recalculées en refaisant le test).
  Future<RiasecResult?> latest() async {
    final row = await client
        .from('riasec_attempts')
        .select('code, scores')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;
    return RiasecResult(code: row['code'] as String, scores: RiasecResult._scores(row['scores']));
  }
}
