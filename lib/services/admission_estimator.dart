import '../core/config/app_config.dart';
import '../models/academic_profile.dart';
import '../models/enums.dart';
import '../models/reference.dart';
import '../models/specialty.dart';
import 'fg_calculator.dart';

/// Estime la probabilité d'affectation (UML : AdmissionEstimator).
abstract class AdmissionEstimator {
  SpecialtyMatch estimate(AcademicProfile profile, Specialty specialty);
}

/// Bac : T = FG + matières de la formation, +7 % si la formation est dans
/// la même zone que le gouvernorat du bachelier et éligible. On compare T
/// au score du dernier orienté (repris de frontend/js/orient.js).
class BacAdmissionEstimator implements AdmissionEstimator {
  BacAdmissionEstimator({
    required this.sections,
    required this.regions,
    this.thresholds = AppConfig.bacThresholds,
    this.fg = const FGCalculator(),
  });

  final List<BacSectionInfo> sections;
  final List<Region> regions;
  final BacThresholds thresholds;
  final FGCalculator fg;

  String? _group(String regionId) {
    for (final r in regions) {
      if (r.id == regionId) return r.group;
    }
    return null;
  }

  AdmissionChance chanceFor(double diff) {
    if (diff >= thresholds.sure) return AdmissionChance.sure;
    if (diff >= thresholds.probable) return AdmissionChance.probable;
    if (diff >= thresholds.uncertain) return AdmissionChance.uncertain;
    return AdmissionChance.unlikely;
  }

  @override
  SpecialtyMatch estimate(AcademicProfile profile, Specialty specialty) {
    if (profile is! BacProfile) {
      return SpecialtyMatch(specialty: specialty, issue: MatchIssue.notEligible);
    }
    BacCriterion? criterion;
    for (final c in specialty.criteria) {
      if (c is BacCriterion && c.section == profile.section) criterion = c;
    }
    if (criterion == null) {
      return SpecialtyMatch(specialty: specialty, issue: MatchIssue.notEligible);
    }
    final section = sections.firstWhere((s) => s.section == profile.section);
    final grades = profile.gradeMap;
    final needed = [...section.coefficients.keys, ...criterion.extraCoefficients.keys];
    if (needed.any((k) => grades[k] == null)) {
      return SpecialtyMatch(specialty: specialty, criterion: criterion, issue: MatchIssue.missingData);
    }

    var t = fg.calculate(section, grades);
    criterion.extraCoefficients.forEach((k, c) => t += grades[k]! * c);
    final mine = _group(profile.region);
    final bonus = specialty.geoBonus && mine != null && mine == specialty.institution.regionGroup;
    if (bonus) t *= 1 + AppConfig.geoBonusRate;

    final diff = t - criterion.minScore;
    return SpecialtyMatch(
      specialty: specialty,
      criterion: criterion,
      chance: chanceFor(diff),
      margin: round2(diff),
      studentScore: round2(t),
      bonusApplied: bonus,
    );
  }
}

/// Prépa : rang de l'étudiant comparé au rang du dernier admis.
class PrepaAdmissionEstimator implements AdmissionEstimator {
  PrepaAdmissionEstimator({this.thresholds = AppConfig.prepaThresholds});

  final PrepaThresholds thresholds;

  AdmissionChance chanceFor(double ratio) {
    if (ratio <= thresholds.sure) return AdmissionChance.sure;
    if (ratio <= thresholds.probable) return AdmissionChance.probable;
    if (ratio <= thresholds.uncertain) return AdmissionChance.uncertain;
    return AdmissionChance.unlikely;
  }

  @override
  SpecialtyMatch estimate(AcademicProfile profile, Specialty specialty) {
    if (profile is! PrepaProfile) {
      return SpecialtyMatch(specialty: specialty, issue: MatchIssue.notEligible);
    }
    PrepaCriterion? criterion;
    for (final c in specialty.criteria) {
      if (c is PrepaCriterion && c.track == profile.track) criterion = c;
    }
    if (criterion == null) {
      return SpecialtyMatch(specialty: specialty, issue: MatchIssue.notEligible);
    }
    if (profile.rank < 1) {
      return SpecialtyMatch(specialty: specialty, criterion: criterion, issue: MatchIssue.missingData);
    }
    final ratio = profile.rank / criterion.maxRank;
    return SpecialtyMatch(
      specialty: specialty,
      criterion: criterion,
      chance: chanceFor(ratio),
      margin: (criterion.maxRank - profile.rank).toDouble(),
      studentRank: profile.rank,
    );
  }
}
