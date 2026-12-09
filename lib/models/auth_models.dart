import 'academic_profile.dart';
import 'enums.dart';

class Student {
  Student({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.profile,
    required this.createdAt,
    this.points = 0,
  });

  /// Identifiant : uuid Supabase en mode en ligne, numéro en mode local.
  final String id;
  String fullName;
  final String email;
  /// Vides en mode en ligne : c'est Supabase Auth qui gère le mot de passe.
  final String passwordHash;
  final String passwordSalt;
  AcademicProfile profile;
  int points;
  final DateTime createdAt;

  StudyStatus get status => profile.status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'profile': profile.toJson(),
        'points': points,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        id: '${j['id']}',
        fullName: j['fullName'] as String,
        email: j['email'] as String,
        passwordHash: j['passwordHash'] as String? ?? '',
        passwordSalt: j['passwordSalt'] as String? ?? '',
        profile: AcademicProfile.fromJson(Map<String, dynamic>.from(j['profile'] as Map)),
        points: j['points'] as int? ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

/// Données d'inscription gardées en attente jusqu'à la validation du code.
class PendingRegistration {
  PendingRegistration({
    required this.email,
    required this.fullName,
    required this.passwordHash,
    required this.passwordSalt,
    required this.profile,
    required this.expiresAt,
  });

  final String email;
  final String fullName;
  final String passwordHash;
  final String passwordSalt;

  /// Correspond à « profileDataJson » dans l'UML.
  final AcademicProfile profile;
  final DateTime expiresAt;

  StudyStatus get status => profile.status;

  Map<String, dynamic> toJson() => {
        'email': email,
        'fullName': fullName,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'profile': profile.toJson(),
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory PendingRegistration.fromJson(Map<String, dynamic> j) => PendingRegistration(
        email: j['email'] as String,
        fullName: j['fullName'] as String,
        passwordHash: j['passwordHash'] as String,
        passwordSalt: j['passwordSalt'] as String,
        profile: AcademicProfile.fromJson(Map<String, dynamic>.from(j['profile'] as Map)),
        expiresAt: DateTime.parse(j['expiresAt'] as String),
      );
}

class VerificationCode {
  VerificationCode({
    required this.email,
    required this.codeHash,
    required this.purpose,
    required this.createdAt,
    required this.expiresAt,
    required this.maxAttempts,
    this.attempts = 0,
    this.consumed = false,
  });

  final String email;
  final String codeHash;
  final CodePurpose purpose;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int maxAttempts;
  int attempts;
  bool consumed;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  bool get attemptsExhausted => attempts >= maxAttempts;

  int get remainingAttempts {
    final left = maxAttempts - attempts;
    return left < 0 ? 0 : left;
  }

  void registerAttempt() => attempts++;

  Map<String, dynamic> toJson() => {
        'email': email,
        'codeHash': codeHash,
        'purpose': purpose.code,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'maxAttempts': maxAttempts,
        'attempts': attempts,
        'consumed': consumed,
      };

  factory VerificationCode.fromJson(Map<String, dynamic> j) => VerificationCode(
        email: j['email'] as String,
        codeHash: j['codeHash'] as String,
        purpose: CodePurpose.fromCode(j['purpose'] as String),
        createdAt: DateTime.parse(j['createdAt'] as String),
        expiresAt: DateTime.parse(j['expiresAt'] as String),
        maxAttempts: j['maxAttempts'] as int,
        attempts: j['attempts'] as int,
        consumed: j['consumed'] as bool,
      );
}

class Session {
  Session({
    required this.token,
    required this.studentId,
    required this.createdAt,
    required this.expiresAt,
    this.revoked = false,
  });

  final String token;
  final String studentId;
  final DateTime createdAt;
  final DateTime expiresAt;
  bool revoked;

  bool isActive(DateTime now) => !revoked && now.isBefore(expiresAt);

  Map<String, dynamic> toJson() => {
        'token': token,
        'studentId': studentId,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'revoked': revoked,
      };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
        token: j['token'] as String,
        studentId: '${j['studentId']}',
        createdAt: DateTime.parse(j['createdAt'] as String),
        expiresAt: DateTime.parse(j['expiresAt'] as String),
        revoked: j['revoked'] as bool? ?? false,
      );
}
