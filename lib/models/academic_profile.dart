import 'enums.dart';

/// Profil académique (classe abstraite de l'UML).
abstract class AcademicProfile {
  AcademicProfile({required this.updatedAt});

  final DateTime updatedAt;

  StudyStatus get status;

  Map<String, dynamic> toJson();

  static AcademicProfile fromJson(Map<String, dynamic> json) {
    switch (StudyStatus.fromCode(json['status'] as String)) {
      case StudyStatus.bac:
        return BacProfile.fromJson(json);
      case StudyStatus.prepa:
        return PrepaProfile.fromJson(json);
      case StudyStatus.licence:
        return LicenceProfile.fromJson(json);
    }
  }
}

class SubjectGrade {
  const SubjectGrade({
    required this.subject,
    required this.grade,
    required this.coefficient,
  });

  final String subject;
  final double grade;

  /// Coefficient dans la formule FG (0 si la matière ne compte pas dans le FG).
  final double coefficient;

  Map<String, dynamic> toJson() =>
      {'subject': subject, 'grade': grade, 'coefficient': coefficient};

  factory SubjectGrade.fromJson(Map<String, dynamic> j) => SubjectGrade(
        subject: j['subject'] as String,
        grade: (j['grade'] as num).toDouble(),
        coefficient: (j['coefficient'] as num).toDouble(),
      );
}

class BacProfile extends AcademicProfile {
  BacProfile({
    required this.section,
    required this.region,
    required this.grades,
    required this.fg,
    required super.updatedAt,
  });

  final BacSection section;

  /// Identifiant du gouvernorat (ex. « ariana »).
  final String region;
  final List<SubjectGrade> grades;
  final double fg;

  double get generalAverage => gradeOf('MG') ?? 0;

  double? gradeOf(String subject) {
    for (final g in grades) {
      if (g.subject == subject) return g.grade;
    }
    return null;
  }

  Map<String, double> get gradeMap => {for (final g in grades) g.subject: g.grade};

  @override
  StudyStatus get status => StudyStatus.bac;

  @override
  Map<String, dynamic> toJson() => {
        'status': status.code,
        'section': section.code,
        'region': region,
        'grades': grades.map((g) => g.toJson()).toList(),
        'fg': fg,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BacProfile.fromJson(Map<String, dynamic> j) => BacProfile(
        section: BacSection.fromCode(j['section'] as String),
        region: j['region'] as String,
        grades: (j['grades'] as List)
            .map((g) => SubjectGrade.fromJson(Map<String, dynamic>.from(g as Map)))
            .toList(),
        fg: (j['fg'] as num).toDouble(),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}

class PrepaProfile extends AcademicProfile {
  PrepaProfile({
    required this.track,
    required this.rank,
    required this.concoursYear,
    required super.updatedAt,
  });

  final PrepaTrack track;
  final int rank;
  final int concoursYear;

  @override
  StudyStatus get status => StudyStatus.prepa;

  @override
  Map<String, dynamic> toJson() => {
        'status': status.code,
        'track': track.code,
        'rank': rank,
        'concoursYear': concoursYear,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PrepaProfile.fromJson(Map<String, dynamic> j) => PrepaProfile(
        track: PrepaTrack.fromCode(j['track'] as String),
        rank: j['rank'] as int,
        concoursYear: j['concoursYear'] as int,
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}

/// Profil minimal : aucun test ni spécialité définis pour l'instant.
class LicenceProfile extends AcademicProfile {
  LicenceProfile({
    required this.field,
    required this.year,
    required super.updatedAt,
  });

  final String field;
  final int year;

  @override
  StudyStatus get status => StudyStatus.licence;

  @override
  Map<String, dynamic> toJson() => {
        'status': status.code,
        'field': field,
        'year': year,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory LicenceProfile.fromJson(Map<String, dynamic> j) => LicenceProfile(
        field: j['field'] as String? ?? '',
        year: j['year'] as int? ?? 1,
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}
