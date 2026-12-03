import '../models/academic_profile.dart';
import '../models/reference.dart';

/// Arrondi à 2 décimales, comme Math.round du site web (demi vers le haut).
double round2(double x) => (x * 100 + 0.5).floorToDouble() / 100;

/// Calcul de la formule globale (UML : FGCalculator).
///
/// FG = somme(note × coefficient) selon la section. Les coefficients
/// viennent du site web et restent des exemples à vérifier dans le guide
/// d'orientation officiel.
class FGCalculator {
  const FGCalculator();

  double calculate(BacSectionInfo section, Map<String, double> grades) {
    var total = 0.0;
    section.coefficients.forEach((subject, coef) {
      total += (grades[subject] ?? 0) * coef;
    });
    return round2(total);
  }

  /// Construit les SubjectGrade (avec leur coefficient FG) pour un profil.
  List<SubjectGrade> toSubjectGrades(BacSectionInfo section, Map<String, double> grades) => [
        for (final s in section.subjects)
          if (grades[s] != null)
            SubjectGrade(subject: s, grade: grades[s]!, coefficient: section.coefficients[s] ?? 0),
      ];

  /// Vérifie que toutes les matières de la section ont une note entre 0 et 20.
  /// Renvoie le code de la première matière invalide, ou null.
  String? firstInvalid(BacSectionInfo section, Map<String, double?> grades) {
    for (final s in section.subjects) {
      final g = grades[s];
      if (g == null || g < 0 || g > 20) return s;
    }
    return null;
  }
}
