import '../models/academic_profile.dart';
import '../models/enums.dart';
import '../models/specialty.dart';
import 'admission_estimator.dart';

/// Recherche et classement des spécialités d'un domaine
/// (UML : SpecialtySearchService).
class SpecialtySearchService {
  SpecialtySearchService({
    required this.specialties,
    required this.bacEstimator,
    required this.prepaEstimator,
  });

  final List<Specialty> specialties;
  final BacAdmissionEstimator bacEstimator;
  final PrepaAdmissionEstimator prepaEstimator;

  AdmissionEstimator _estimatorFor(StudyStatus status) =>
      status == StudyStatus.bac ? bacEstimator : prepaEstimator;

  /// Spécialités du domaine (ou de tous les domaines si [domainCode] est null)
  /// pour le statut de l'étudiant, avant filtres région / ville / probabilité.
  List<Specialty> inDomain(StudyStatus status, String? domainCode) => specialties
      .where((s) => s.target == status && (domainCode == null || s.domainCodes.contains(domainCode)))
      .toList();

  /// Minuscules sans accents, pour chercher « medecine » dans « Médecine ».
  static String _plain(String s) {
    const from = 'àâäáãçéèêëíìîïñóòôöõúùûüÿ';
    const to = 'aaaaaceeeeiiiinooooouuuuy';
    final lower = s.toLowerCase();
    final b = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      b.write(i < 0 ? ch : to[i]);
    }
    return b.toString();
  }

  /// Vrai si tous les mots de [query] sont dans le nom, l'établissement ou la ville.
  static bool matchesQuery(Specialty s, String query) {
    final words = _plain(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return true;
    final text = _plain([
      ...s.name.values.values,
      ...s.institution.name.values.values,
      ...s.institution.city.values.values,
    ].join(' '));
    return words.every(text.contains);
  }

  SpecialtyMatch estimate(Specialty s, AcademicProfile profile) =>
      _estimatorFor(profile.status).estimate(profile, s);

  List<SpecialtyMatch> search(SpecialtyFilter filter, AcademicProfile profile) {
    final estimator = _estimatorFor(profile.status);
    final matches = inDomain(profile.status, filter.domainCode)
        .where((s) => matchesQuery(s, filter.query))
        .where((s) => filter.region == null || s.institution.region == filter.region)
        .where((s) => filter.city == null || s.cityKey == filter.city)
        .map((s) => estimator.estimate(profile, s))
        .where((m) => filter.chance == null || m.chance == filter.chance)
        .toList();
    matches.sort(compareMatches);
    return matches;
  }

  /// Tri : estimées d'abord, de la plus sûre à la moins sûre ; à chance égale,
  /// la plus grande marge d'abord ; puis non éligibles et données manquantes.
  static int compareMatches(SpecialtyMatch a, SpecialtyMatch b) {
    int rank(SpecialtyMatch m) {
      if (m.chance != null) return m.chance!.index;
      return m.issue == MatchIssue.notEligible ? 10 : 11;
    }

    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    final ma = a.margin ?? double.negativeInfinity;
    final mb = b.margin ?? double.negativeInfinity;
    final m = mb.compareTo(ma);
    if (m != 0) return m;
    return a.specialty.id.compareTo(b.specialty.id);
  }
}
