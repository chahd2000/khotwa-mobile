import 'dart:math';

import '../core/config/app_config.dart';
import '../core/utils/security.dart';
import '../data/local_database.dart';
import '../models/academic_profile.dart';
import '../models/auth_models.dart';
import '../models/enums.dart';
import 'verification_service.dart';

/// Erreur à montrer à l'étudiant.
///
/// [key] est une clé de traduction (lib/l10n/strings.dart) et [args]
/// ses paramètres : l'écran l'affiche dans la langue choisie.
class AuthException implements Exception {
  const AuthException(this.key, [this.args = const {}]);

  final String key;
  final Map<String, Object> args;

  @override
  String toString() => '$key $args';
}

class SignUpData {
  const SignUpData({
    required this.fullName,
    required this.email,
    required this.password,
    required this.profile,
  });

  final String fullName;
  final String email;
  final String password;
  final AcademicProfile profile;
}

/// Inscription et connexion avec code e-mail (UML : AuthService).
class AuthService {
  AuthService({
    required this.db,
    required this.verification,
    Clock? clock,
    Random? random,
  })  : clock = clock ?? systemClock,
        random = random ?? Random.secure();

  final LocalDatabase db;
  final VerificationService verification;
  final Clock clock;
  final Random random;

  static const genericLoginError = 'err.login';
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? validateEmail(String email) {
    if (email.trim().isEmpty) return 'err.emailEmpty';
    if (!_emailPattern.hasMatch(email.trim())) return 'err.emailInvalid';
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < 8) return 'err.passwordShort';
    if (!RegExp(r'[0-9]').hasMatch(password) || !RegExp(r'[A-Za-z]').hasMatch(password)) {
      return 'err.passwordMix';
    }
    return null;
  }

  static String? validateName(String name) {
    if (name.trim().length < 3) return 'err.name';
    return null;
  }

  /// Étape 1 de l'inscription : données gardées en attente, code envoyé.
  Future<void> requestSignUp(SignUpData data) async {
    final error = validateName(data.fullName) ??
        validateEmail(data.email) ??
        validatePassword(data.password);
    if (error != null) throw AuthException(error);

    final email = normalizeEmail(data.email);
    if (await db.studentByEmail(email) != null) {
      throw const AuthException('err.emailTaken');
    }
    final salt = randomToken(random);
    await db.savePending(PendingRegistration(
      email: email,
      fullName: data.fullName.trim(),
      passwordHash: hashPassword(data.password, salt),
      passwordSalt: salt,
      profile: data.profile,
      expiresAt: clock().add(AppConfig.pendingValidity),
    ));
    await verification.sendCode(email, CodePurpose.signup);
  }

  /// Connexion : e-mail + mot de passe, sans code (le code ne sert qu'à
  /// l'inscription et au mot de passe oublié).
  Future<Session> login(String email, String password) async {
    final student = await db.studentByEmail(email);
    if (student == null ||
        !constantTimeEquals(student.passwordHash, hashPassword(password, student.passwordSalt))) {
      throw const AuthException(genericLoginError);
    }
    return _openSession(student);
  }

  /// Mot de passe oublié, étape 1 : envoie un code si le compte existe.
  /// Rien ne change à l'écran si l'adresse est inconnue (on ne révèle pas
  /// quels comptes existent).
  Future<void> requestPasswordReset(String email) async {
    final student = await db.studentByEmail(email);
    if (student != null) await verification.sendCode(student.email, CodePurpose.reset);
  }

  /// Mot de passe oublié, étape 2 : code + nouveau mot de passe.
  Future<Session> resetPassword(String email, String code, String newPassword) async {
    final error = validatePassword(newPassword);
    if (error != null) throw AuthException(error);
    await _checkCode(email, code, CodePurpose.reset);
    final s = await db.studentByEmail(email);
    if (s == null) throw const AuthException(genericLoginError);
    final salt = randomToken(random);
    final updated = Student(
      id: s.id,
      fullName: s.fullName,
      email: s.email,
      passwordHash: hashPassword(newPassword, salt),
      passwordSalt: salt,
      profile: s.profile,
      createdAt: s.createdAt,
      points: s.points,
    );
    await db.saveStudent(updated);
    return _openSession(updated);
  }

  Future<void> _checkCode(String email, String code, CodePurpose purpose) async {
    if (!RegExp('^[0-9]{${AppConfig.codeLength}}\$').hasMatch(code.trim())) {
      throw const AuthException('err.codeFormat', {'n': AppConfig.codeLength});
    }
    final result = await verification.verify(email, code, purpose);
    switch (result.status) {
      case VerifyStatus.wrong:
        throw AuthException('err.codeWrong', {'n': result.remainingAttempts});
      case VerifyStatus.expired:
        throw const AuthException('err.codeExpired');
      case VerifyStatus.tooManyAttempts:
        throw const AuthException('err.codeTooMany');
      case VerifyStatus.valid:
        break;
    }
  }

  /// Inscription, étape 2 : vérifie le code. Si valide, crée le compte
  /// puis ouvre une session. Sinon lève une [AuthException] explicite.
  Future<Session> verifyCode(String email, String code, CodePurpose purpose) async {
    await _checkCode(email, code, purpose);

    final Student student;
    if (purpose == CodePurpose.signup) {
      final p = await db.pending(email);
      if (p == null || !clock().isBefore(p.expiresAt)) {
        throw const AuthException('err.signupExpired');
      }
      student = Student(
        id: await db.nextStudentId(),
        fullName: p.fullName,
        email: p.email,
        passwordHash: p.passwordHash,
        passwordSalt: p.passwordSalt,
        profile: p.profile,
        createdAt: clock(),
      );
      await db.saveStudent(student);
      await db.deletePending(email);
    } else {
      final s = await db.studentByEmail(email);
      if (s == null) throw const AuthException(genericLoginError);
      student = s;
    }
    return _openSession(student);
  }

  /// Renvoi du code, seulement après le délai d'attente.
  Future<void> resendCode(String email, CodePurpose purpose) async {
    final wait = await verification.secondsBeforeResend(email, purpose);
    if (wait > 0) throw AuthException('err.resendWait', {'s': wait});
    if (purpose == CodePurpose.signup && await db.pending(email) == null) {
      throw const AuthException('err.signupExpired');
    }
    await verification.sendCode(email, purpose);
  }

  Future<Session> _openSession(Student student) async {
    final now = clock();
    final session = Session(
      token: randomToken(random, 32),
      studentId: student.id,
      createdAt: now,
      expiresAt: now.add(AppConfig.sessionValidity),
    );
    await db.saveSession(session);
    await db.setCurrentSessionToken(session.token);
    return session;
  }

  /// Session enregistrée sur le téléphone, si elle est encore active.
  Future<Session?> restoreSession() async {
    final token = await db.currentSessionToken();
    if (token == null) return null;
    final s = await db.session(token);
    if (s == null || !s.isActive(clock())) {
      await db.setCurrentSessionToken(null);
      return null;
    }
    return s;
  }

  /// Déconnexion : la session est invalidée, un nouveau code sera demandé.
  Future<void> logout(Session session) async {
    session.revoked = true;
    await db.saveSession(session);
    await db.setCurrentSessionToken(null);
  }

  Future<void> deleteAccount(Session session) async {
    await db.deleteStudent(session.studentId);
    await db.setCurrentSessionToken(null);
  }
}
