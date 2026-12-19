import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/l10n_text.dart';
import '../models/enums.dart';

/// Une affirmation du test RIASEC (table riasec_questions).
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

/// Un des 6 profils de Holland et sa description (table riasec_dimensions).
class RiasecDimension {
  const RiasecDimension({
    required this.letter,
    required this.name,
    required this.summary,
    required this.strengths,
    required this.environments,
  });

  final String letter;
  final L10nText name;
  final L10nText summary;
  final L10nText strengths;
  final L10nText environments;

  factory RiasecDimension.fromRow(Map<String, dynamic> r) => RiasecDimension(
        letter: r['letter'] as String,
        name: L10nText.from(r['name']),
        summary: L10nText.from(r['summary']),
        strengths: L10nText.from(r['strengths']),
        environments: L10nText.from(r['environments']),
      );
}

/// Un domaine ou une spécialité proposés par la fonction serveur.
class RiasecSuggestion {
  const RiasecSuggestion({
    required this.code,
    required this.name,
    this.place,
    this.description,
    this.matchedLetters = const [],
  });

  /// Code du domaine, ou identifiant de la spécialité.
  final String code;
  final L10nText name;

  /// Établissement (spécialités seulement).
  final L10nText? place;

  /// Description du domaine (domaines seulement).
  final L10nText? description;

  /// Lettres du code de l'étudiant que ce domaine demande aussi : c'est la
  /// raison de la recommandation (domaines seulement).
  final List<String> matchedLetters;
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

  static List<RiasecSuggestion> _domains(dynamic raw) => [
        for (final d in (raw as List? ?? const []))
          RiasecSuggestion(
            code: d['code'] as String,
            name: L10nText.from(d['name']),
            description: L10nText.maybe(d['description']),
            matchedLetters: List<String>.from(d['matched_letters'] as List? ?? const []),
          ),
      ];

  static List<RiasecSuggestion> _specialties(dynamic raw) => [
        for (final s in (raw as List? ?? const []))
          RiasecSuggestion(
            code: s['id'] as String,
            name: L10nText.from(s['name']),
            place: s['institutions'] == null ? null : L10nText.from(s['institutions']['name']),
          ),
      ];

  /// Réponse de la fonction serveur riasec-score.
  factory RiasecResult.fromFunction(Map<String, dynamic> j) => RiasecResult(
        code: j['code'] as String,
        scores: _scores(j['scores']),
        domains: _domains(j['recommended_domains']),
        specialties: _specialties(j['recommended_specialties']),
      );

  /// Ligne de la table riasec_attempts.
  factory RiasecResult.fromAttempt(Map<String, dynamic> row) {
    final rec = row['recommendations'] as Map?;
    return RiasecResult(
      code: row['code'] as String,
      scores: _scores(row['scores']),
      domains: _domains(rec?['domains']),
      specialties: _specialties(rec?['specialties']),
    );
  }
}

/// Refus de la fonction serveur, avec son message.
class RiasecException implements Exception {
  const RiasecException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Test RIASEC : questions et descriptions lues dans la base, calcul fait
/// par notre fonction serveur (supabase/functions/riasec-score).
class RiasecService {
  RiasecService(this.client);

  final SupabaseClient client;

  /// Version du test : Prépa pour les élèves de prépa, Bac pour les autres.
  static String audienceFor(StudyStatus status) => status == StudyStatus.prepa ? 'PREPA' : 'BAC';

  /// Les affirmations du test, dans l'ordre.
  Future<List<RiasecQuestion>> questions(StudyStatus status) async {
    final rows = await client
        .from('riasec_questions')
        .select()
        .eq('audience', audienceFor(status))
        .eq('active', true) // questions mises de côté par l'équipe : pas affichées
        .order('sort');
    return [for (final r in rows) RiasecQuestion.fromRow(r)];
  }

  /// Les 6 profils et leur description, par lettre.
  Future<Map<String, RiasecDimension>> dimensions() async {
    final rows = await client.from('riasec_dimensions').select().order('sort');
    return {for (final r in rows) r['letter'] as String: RiasecDimension.fromRow(r)};
  }

  /// Envoie les réponses (id de question → note de 1 à 5) au serveur.
  /// En cas de refus, lance une [RiasecException] avec le message du serveur.
  Future<RiasecResult> submit(Map<int, int> answers) async {
    try {
      final res = await client.functions.invoke('riasec-score', body: {
        'answers': [
          for (final e in answers.entries) {'question_id': e.key, 'score': e.value},
        ],
      });
      return RiasecResult.fromFunction(Map<String, dynamic>.from(res.data as Map));
    } on FunctionException catch (e) {
      final details = e.details;
      throw RiasecException(details is Map ? '${details['error']}' : '$details');
    }
  }

  /// Dernier résultat enregistré de l'étudiant connecté.
  Future<RiasecResult?> latest() async {
    final row = await client
        .from('riasec_attempts')
        .select('code, scores, recommendations')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : RiasecResult.fromAttempt(row);
  }
}
