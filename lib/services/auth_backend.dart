import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../models/enums.dart';
import 'auth_service.dart';

/// Résultat d'une connexion : soit l'étudiant est connecté, soit son compte
/// n'a jamais été confirmé et un code d'inscription vient de lui être envoyé.
class LoginResult {
  const LoginResult.signedIn(Student this.student) : needsSignupCode = false;
  const LoginResult.needsCode()
      : student = null,
        needsSignupCode = true;

  final Student? student;
  final bool needsSignupCode;
}

/// Ce que l'application attend d'un back-end d'authentification.
///
/// Deux versions existent :
/// - [SupabaseAuthBackend] (lib/services/supabase_backend.dart) : le vrai
///   back-end en ligne, avec envoi réel du code par e-mail ;
/// - [LocalAuthBackend] : tout reste sur le téléphone et le code s'affiche
///   à l'écran. Il sert aux tests et à la démo sans connexion.
abstract class AuthBackend {
  /// Vrai pour le back-end en ligne (Supabase).
  bool get isCloud;

  /// Inscription : garde les données en attente et envoie un code par e-mail.
  /// C'est le SEUL moment où un code est envoyé (avec le mot de passe oublié).
  Future<void> requestSignUp(SignUpData data);

  /// Connexion : e-mail + mot de passe, sans code.
  Future<LoginResult> signIn(String email, String password);

  /// Inscription : vérifie le code et renvoie l'étudiant connecté.
  Future<Student> verifyCode(String email, String code, CodePurpose purpose);

  /// Mot de passe oublié : envoie un code à l'adresse.
  Future<void> requestPasswordReset(String email);

  /// Mot de passe oublié : code + nouveau mot de passe, puis connexion.
  Future<Student> resetPassword(String email, String code, String newPassword);

  Future<void> resendCode(String email, CodePurpose purpose);

  /// Étudiant de la session enregistrée, s'il y en a une encore valable.
  Future<Student?> restore();

  Future<void> logout();

  Future<void> deleteAccount();
}

/// Back-end local : enveloppe [AuthService] et la base locale.
class LocalAuthBackend implements AuthBackend {
  LocalAuthBackend({required this.auth, required this.db});

  final AuthService auth;
  final LocalDatabase db;
  Session? _session;

  @override
  bool get isCloud => false;

  @override
  Future<void> requestSignUp(SignUpData data) => auth.requestSignUp(data);

  @override
  Future<LoginResult> signIn(String email, String password) async {
    _session = await auth.login(normalizeEmail(email), password);
    return LoginResult.signedIn(await _student());
  }

  @override
  Future<void> requestPasswordReset(String email) => auth.requestPasswordReset(normalizeEmail(email));

  @override
  Future<Student> resetPassword(String email, String code, String newPassword) async {
    _session = await auth.resetPassword(normalizeEmail(email), code, newPassword);
    return _student();
  }

  Future<Student> _student() async {
    final s = await db.studentById(_session!.studentId);
    if (s == null) throw const AuthException('err.login');
    return s;
  }

  @override
  Future<Student> verifyCode(String email, String code, CodePurpose purpose) async {
    _session = await auth.verifyCode(email, code, purpose);
    return _student();
  }

  @override
  Future<void> resendCode(String email, CodePurpose purpose) => auth.resendCode(email, purpose);

  @override
  Future<Student?> restore() async {
    final s = await auth.restoreSession();
    if (s == null) return null;
    final st = await db.studentById(s.studentId);
    if (st == null) {
      await db.setCurrentSessionToken(null);
      return null;
    }
    _session = s;
    return st;
  }

  @override
  Future<void> logout() async {
    final s = _session;
    if (s != null) await auth.logout(s);
    _session = null;
  }

  @override
  Future<void> deleteAccount() async {
    final s = _session;
    if (s != null) await auth.deleteAccount(s);
    _session = null;
  }
}
