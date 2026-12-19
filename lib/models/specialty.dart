import '../l10n/l10n_text.dart';
import 'enums.dart';

class Institution {
  const Institution({
    required this.name,
    required this.city,
    required this.region,
    required this.regionGroup,
    required this.type,
  });

  final L10nText name;
  final L10nText city;

  /// Identifiant du gouvernorat.
  final String region;

  /// Zone du bonus géographique.
  final String regionGroup;
  final String type;

  factory Institution.fromJson(Map<String, dynamic> j) => Institution(
        name: L10nText.from(j['name']),
        city: L10nText.from(j['city']),
        region: j['region'] as String,
        regionGroup: j['regionGroup'] as String,
        type: j['type'] as String,
      );
}

abstract class AdmissionCriterion {
  const AdmissionCriterion({required this.year, this.seats});

  final int year;
  final int? seats;

  static AdmissionCriterion fromJson(Map<String, dynamic> j) =>
      j['type'] == 'BAC' ? BacCriterion.fromJson(j) : PrepaCriterion.fromJson(j);
}

class BacCriterion extends AdmissionCriterion {
  const BacCriterion({
    required super.year,
    super.seats,
    required this.section,
    required this.minScore,
    required this.formula,
    required this.extraCoefficients,
  });

  final BacSection section;

  /// Score du dernier orienté (valeur d'exemple, à vérifier).
  final double minScore;

  /// Formule lisible, ex. « FG + 0.5×M ».
  final String formula;

  /// Matières ajoutées au FG pour cette formation.
  final Map<String, double> extraCoefficients;

  factory BacCriterion.fromJson(Map<String, dynamic> j) => BacCriterion(
        year: j['year'] as int,
        seats: j['seats'] as int?,
        section: BacSection.fromDataId(j['section'] as String),
        minScore: (j['minScore'] as num).toDouble(),
        formula: j['formula'] as String,
        extraCoefficients: (j['extraCoefficients'] as Map)
            .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      );
}

class PrepaCriterion extends AdmissionCriterion {
  const PrepaCriterion({
    required super.year,
    super.seats,
    required this.track,
    required this.maxRank,
    this.firstRank,
    this.estimated = false,
  });

  final PrepaTrack track;

  /// Rang du dernier admis (valeur d'exemple, à vérifier).
  final int maxRank;
  final int? firstRank;
  final bool estimated;

  factory PrepaCriterion.fromJson(Map<String, dynamic> j) => PrepaCriterion(
        year: j['year'] as int,
        seats: j['seats'] as int?,
        track: PrepaTrack.fromCode(j['track'] as String),
        maxRank: j['maxRank'] as int,
        firstRank: j['firstRank'] as int?,
        estimated: j['estimated'] as bool? ?? false,
      );
}

class Specialty {
  const Specialty({
    required this.id,
    required this.name,
    required this.target,
    required this.domainCodes,
    required this.institution,
    required this.geoBonus,
    required this.criteria,
  });

  final String id;
  final L10nText name;
  final StudyStatus target;

  /// Domaines auxquels la spécialité appartient (un seul pour le Bac).
  final List<String> domainCodes;
  final Institution institution;

  /// Éligible au bonus géographique de 7 %.
  final bool geoBonus;
  final List<AdmissionCriterion> criteria;

  factory Specialty.fromJson(Map<String, dynamic> j, StudyStatus target) => Specialty(
        id: j['id'] as String,
        name: L10nText.from(j['name']),
        target: target,
        domainCodes: j['domainCodes'] != null
            ? List<String>.from(j['domainCodes'] as List)
            : [j['domainCode'] as String],
        institution: Institution.fromJson(Map<String, dynamic>.from(j['institution'] as Map)),
        geoBonus: j['geoBonus'] as bool? ?? false,
        criteria: (j['criteria'] as List)
            .map((c) => AdmissionCriterion.fromJson(Map<String, dynamic>.from(c as Map)))
            .toList(),
      );

  /// Titre complet dans la langue [lang].
  String title(String lang) =>
      target == StudyStatus.bac ? '${institution.name.of(lang)} — ${name.of(lang)}' : name.of(lang);

  /// Identifiant stable de la ville (texte arabe), pour les filtres.
  String get cityKey => institution.city.of('ar');
}

class SpecialtyFilter {
  const SpecialtyFilter({this.domainCode, this.region, this.city, this.chance, this.query = ''});

  /// Domaine, ou null pour toutes les spécialités du statut.
  final String? domainCode;

  /// Texte recherché dans le nom de la spécialité, de l'établissement ou de la ville.
  final String query;

  /// Identifiant du gouvernorat, ou null pour tous.
  final String? region;

  /// Ville : valeur de [Specialty.cityKey].
  final String? city;
  final AdmissionChance? chance;

  SpecialtyFilter copyWith({
    String? region,
    String? city,
    AdmissionChance? chance,
    String? query,
    String? domainCode,
    bool clearDomain = false,
    bool clearRegion = false,
    bool clearCity = false,
    bool clearChance = false,
  }) =>
      SpecialtyFilter(
        domainCode: clearDomain ? null : (domainCode ?? this.domainCode),
        query: query ?? this.query,
        region: clearRegion ? null : (region ?? this.region),
        city: clearCity ? null : (city ?? this.city),
        chance: clearChance ? null : (chance ?? this.chance),
      );
}

/// Pourquoi une estimation n'a pas pu être faite.
enum MatchIssue {
  /// La section ou la filière de l'étudiant n'est pas acceptée.
  notEligible,

  /// Il manque des notes dans le profil.
  missingData,
}

/// Résultat de l'estimation pour une spécialité.
class SpecialtyMatch {
  const SpecialtyMatch({
    required this.specialty,
    this.criterion,
    this.chance,
    this.margin,
    this.issue,
    this.studentScore,
    this.bonusApplied = false,
    this.studentRank,
  });

  final Specialty specialty;
  final AdmissionCriterion? criterion;
  final AdmissionChance? chance;

  /// Bac : T − score minimum. Prépa : rang maximum − rang de l'étudiant.
  final double? margin;
  final MatchIssue? issue;

  /// Bac : score T de l'étudiant pour cette formation.
  final double? studentScore;
  final bool bonusApplied;

  /// Prépa : rang de l'étudiant.
  final int? studentRank;

  bool get isEstimated => chance != null;
}
