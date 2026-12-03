import 'enums.dart';

/// Section du Bac avec ses coefficients FG (données de référence).
class BacSectionInfo {
  const BacSectionInfo({
    required this.section,
    required this.name,
    required this.coefficients,
    required this.subjects,
  });

  final BacSection section;
  final String name;

  /// Coefficients de la formule globale, par matière.
  final Map<String, double> coefficients;

  /// Matières à saisir (FG + matières utiles aux formules des formations).
  final List<String> subjects;

  factory BacSectionInfo.fromJson(Map<String, dynamic> j) => BacSectionInfo(
        section: BacSection.fromDataId(j['id'] as String),
        name: j['name'] as String,
        coefficients: (j['coefficients'] as Map)
            .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
        subjects: List<String>.from(j['subjects'] as List),
      );
}

class Region {
  const Region({required this.id, required this.name, required this.group});

  final String id;
  final String name;

  /// Zone utilisée pour le bonus géographique (ex. « grand-tunis »).
  final String group;

  factory Region.fromJson(Map<String, dynamic> j) => Region(
        id: j['id'] as String,
        name: j['name'] as String,
        group: j['group'] as String,
      );
}

class Domain {
  const Domain({
    required this.id,
    required this.code,
    required this.target,
    required this.name,
    required this.description,
    required this.careers,
  });

  final String id;
  final String code;
  final StudyStatus target;
  final String name;
  final String description;
  final String careers;

  factory Domain.fromJson(Map<String, dynamic> j) => Domain(
        id: j['id'] as String,
        code: j['code'] as String,
        target: StudyStatus.fromCode(j['target'] as String),
        name: j['name'] as String,
        description: j['description'] as String,
        careers: j['careers'] as String,
      );
}
