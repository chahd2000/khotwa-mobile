import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/config/app_config.dart';
import '../data/key_value_store.dart';
import '../data/local_database.dart';
import '../models/academic_profile.dart';
import '../models/auth_models.dart';
import '../models/enums.dart';
import 'auth_backend.dart';
import 'auth_service.dart';

/// Vrai back-end en ligne, avec Supabase (voir docs/BACKEND.md).
///
/// - **Comptes** : Supabase Auth. Le mot de passe est haché par le serveur
///   (bcrypt), jamais stocké dans l'app.
/// - **Code par e-mail** : Supabase envoie un vrai e-mail avec un code à
///   6 chiffres ({{ .Token }} dans les modèles d'e-mail). Inscription : le
///   compte reste « non confirmé » jusqu'au code (PendingRegistration).
///   Connexion : e-mail + mot de passe seulement, sans code.
///   Mot de passe oublié : un code (modèle « Reset Password ») puis le
///   nouveau mot de passe.
/// - **Données** : table `profiles` (un profil par étudiant) et table
///   `user_kv` (lectures, cases cochées, choix…), protégées par RLS :
///   chaque étudiant ne voit que ses propres lignes.
class SupabaseAuthBackend implements AuthBackend {
  SupabaseAuthBackend(this.client);

  final sb.SupabaseClient client;

  /// Essais par e-mail et par usage (la règle des 3 essais côté app).
  final Map<String, int> _attempts = {};

  @override
  bool get isCloud => true;

  String _attemptKey(String email, CodePurpose p) => '${normalizeEmail(email)}|${p.code}';

  sb.OtpType _otpType(CodePurpose p) => switch (p) {
        CodePurpose.signup => sb.OtpType.signup,
        CodePurpose.reset => sb.OtpType.recovery,
        CodePurpose.login => sb.OtpType.email,
      };

  /// Traduit une erreur Supabase en clé de message.
  AuthException _map(Object e) {
    if (e is AuthException) return e;
    if (e is sb.AuthException) {
      final m = e.message.toLowerCase();
      debugPrint('[Supabase auth] ${e.statusCode} ${e.code} ${e.message}');
      if (e.statusCode == '429' || m.contains('rate limit') || m.contains('security purposes')) {
        return AuthException('err.resendWait', {'s': AppConfig.resendDelay.inSeconds});
      }
      if (m.contains('invalid login') || m.contains('invalid credentials')) {
        return const AuthException(AuthService.genericLoginError);
      }
      if (m.contains('already registered') || m.contains('already been registered')) {
        return const AuthException('err.emailTaken');
      }
      if (m.contains('api key') || m.contains('apikey') || m.contains('jwt')) {
        return AuthException('err.server', {'m': 'clé Supabase (${e.message})'});
      }
      if (m.contains('email') && m.contains('invalid')) return const AuthException('err.emailInvalid');
      if (m.contains('password')) return const AuthException('err.passwordShort');
      // Seulement les vraies erreurs de code (OTP / token) : sinon on montre
      // le message réel du serveur pour pouvoir diagnostiquer.
      if ((m.contains('otp') || m.contains('token')) && (m.contains('expired') || m.contains('invalid'))) {
        return const AuthException('err.codeExpired');
      }
      return AuthException('err.server', {'m': e.message});
    }
    debugPrint('[Supabase] $e');
    return const AuthException('err.network');
  }

  @override
  Future<void> requestSignUp(SignUpData data) async {
    final error = AuthService.validateName(data.fullName) ??
        AuthService.validateEmail(data.email) ??
        AuthService.validatePassword(data.password);
    if (error != null) throw AuthException(error);
    final email = normalizeEmail(data.email);
    try {
      final res = await client.auth.signUp(
        email: email,
        password: data.password,
        // Données gardées avec le compte non confirmé (PendingRegistration).
        data: {'full_name': data.fullName.trim(), 'profile': data.profile.toJson()},
      );
      // Supabase ne signale pas un e-mail déjà confirmé (anti-énumération) :
      // il renvoie un utilisateur sans identité et n'envoie aucun e-mail.
      final identities = res.user?.identities;
      if (identities != null && identities.isEmpty) throw const AuthException('err.emailTaken');
      _attempts.remove(_attemptKey(email, CodePurpose.signup));
    } catch (e) {
      throw _map(e);
    }
  }

  /// Connexion : e-mail + mot de passe, vérifiés par Supabase Auth.
  @override
  Future<LoginResult> signIn(String email, String password) async {
    final e = normalizeEmail(email);
    final sb.User? user;
    try {
      final res = await client.auth.signInWithPassword(email: e, password: password);
      user = res.user;
    } on sb.AuthException catch (err) {
      final m = err.message.toLowerCase();
      if (err.code == 'email_not_confirmed' || m.contains('not confirmed')) {
        // Compte jamais confirmé : on renvoie le code d'inscription.
        try {
          await client.auth.resend(type: sb.OtpType.signup, email: e);
        } catch (_) {}
        _attempts.remove(_attemptKey(e, CodePurpose.signup));
        return const LoginResult.needsCode();
      }
      throw _map(err);
    } catch (err) {
      throw _map(err);
    }
    if (user == null) throw const AuthException(AuthService.genericLoginError);
    try {
      return LoginResult.signedIn(await _loadOrCreateProfile(user));
    } catch (err) {
      throw _map(err);
    }
  }

  /// Mot de passe oublié : Supabase envoie un code de récupération.
  @override
  Future<void> requestPasswordReset(String email) async {
    final e = normalizeEmail(email);
    final error = AuthService.validateEmail(e);
    if (error != null) throw AuthException(error);
    try {
      await client.auth.resetPasswordForEmail(e);
      _attempts.remove(_attemptKey(e, CodePurpose.reset));
    } catch (err) {
      throw _map(err);
    }
  }

  /// Vérifie le code de récupération, enregistre le nouveau mot de passe
  /// et ouvre la session.
  @override
  Future<Student> resetPassword(String email, String code, String newPassword) async {
    final error = AuthService.validatePassword(newPassword);
    if (error != null) throw AuthException(error);
    final student = await verifyCode(email, code, CodePurpose.reset);
    try {
      await client.auth.updateUser(sb.UserAttributes(password: newPassword));
    } catch (err) {
      throw _map(err);
    }
    return student;
  }

  @override
  Future<Student> verifyCode(String email, String code, CodePurpose purpose) async {
    final e = normalizeEmail(email);
    if (!RegExp('^[0-9]{${AppConfig.codeLength}}\$').hasMatch(code.trim())) {
      throw const AuthException('err.codeFormat', {'n': AppConfig.codeLength});
    }
    final key = _attemptKey(e, purpose);
    if ((_attempts[key] ?? 0) >= AppConfig.codeMaxAttempts) throw const AuthException('err.codeTooMany');
    sb.User? user;
    try {
      final res = await client.auth.verifyOTP(email: e, token: code.trim(), type: _otpType(purpose));
      user = res.user ?? client.auth.currentUser;
    } on sb.AuthException catch (err) {
      final n = (_attempts[key] ?? 0) + 1;
      _attempts[key] = n;
      debugPrint('[Supabase verify] ${err.message}');
      if (n >= AppConfig.codeMaxAttempts) throw const AuthException('err.codeTooMany');
      throw AuthException('err.codeWrong', {'n': AppConfig.codeMaxAttempts - n});
    } catch (err) {
      throw _map(err);
    }
    _attempts.remove(key);
    if (user == null) throw const AuthException('err.login');
    try {
      return await _loadOrCreateProfile(user);
    } catch (err) {
      throw _map(err);
    }
  }

  @override
  Future<void> resendCode(String email, CodePurpose purpose) async {
    final e = normalizeEmail(email);
    try {
      switch (purpose) {
        case CodePurpose.signup:
          await client.auth.resend(type: sb.OtpType.signup, email: e);
        case CodePurpose.reset:
          await client.auth.resetPasswordForEmail(e);
        case CodePurpose.login:
          await client.auth.signInWithOtp(email: e, shouldCreateUser: false);
      }
      _attempts.remove(_attemptKey(e, purpose));
    } catch (err) {
      throw _map(err);
    }
  }

  @override
  Future<Student?> restore() async {
    final user = client.auth.currentUser;
    if (client.auth.currentSession == null || user == null) return null;
    try {
      final row = await client.from('profiles').select().eq('id', user.id).maybeSingle();
      return row == null ? null : _fromRow(row);
    } catch (e) {
      debugPrint('[Supabase restore] $e');
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      debugPrint('[Supabase logout] $e');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      // Fonction SQL « delete_my_account » (supabase/migrations/20261209000000_profils_etudiants.sql).
      await client.rpc('delete_my_account');
    } catch (err) {
      throw _map(err);
    }
    await logout();
  }

  /// Enregistre le profil dans la table `profiles`.
  Future<void> saveProfile(Student s) async {
    await client.from('profiles').upsert({
      'id': s.id,
      'full_name': s.fullName,
      'email': s.email,
      'status': s.status.code,
      'profile': s.profile.toJson(),
      'points': s.points,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<Student> _loadOrCreateProfile(sb.User user) async {
    final row = await client.from('profiles').select().eq('id', user.id).maybeSingle();
    if (row != null) return _fromRow(row);
    // Première connexion après l'inscription : on crée le profil à partir
    // des données gardées avec le compte.
    final meta = user.userMetadata ?? const {};
    final profileJson = meta['profile'];
    if (profileJson is! Map) throw const AuthException('err.signupExpired');
    final student = Student(
      id: user.id,
      fullName: (meta['full_name'] as String?) ?? (user.email ?? ''),
      email: user.email ?? '',
      passwordHash: '',
      passwordSalt: '',
      profile: AcademicProfile.fromJson(Map<String, dynamic>.from(profileJson)),
      createdAt: DateTime.now(),
    );
    await saveProfile(student);
    return student;
  }

  Student _fromRow(Map<String, dynamic> row) => Student(
        id: row['id'] as String,
        fullName: row['full_name'] as String? ?? '',
        email: row['email'] as String? ?? '',
        passwordHash: '',
        passwordSalt: '',
        profile: AcademicProfile.fromJson(Map<String, dynamic>.from(row['profile'] as Map)),
        points: (row['points'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(row['created_at'] as String? ?? '') ?? DateTime.now(),
      );
}

/// Données propres à l'étudiant dans la table `user_kv` (clé → texte JSON).
/// Un petit cache évite de relire le réseau à chaque affichage.
class SupabaseKvStore extends KeyValueStore {
  SupabaseKvStore(this.client);

  final sb.SupabaseClient client;
  final Map<String, String?> _cache = {};

  @override
  Future<String?> read(String key) async {
    if (_cache.containsKey(key)) return _cache[key];
    final row = await client.from('user_kv').select('value').eq('key', key).maybeSingle();
    final v = row?['value'] as String?;
    _cache[key] = v;
    return v;
  }

  @override
  Future<void> write(String key, String value) async {
    _cache[key] = value;
    final uid = client.auth.currentUser?.id;
    if (uid == null) return;
    await client.from('user_kv').upsert({
      'user_id': uid,
      'key': key,
      'value': value,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> delete(String key) async {
    _cache.remove(key);
    await client.from('user_kv').delete().eq('key', key);
  }

  /// À appeler à la déconnexion pour ne rien garder du compte précédent.
  void clearCache() => _cache.clear();
}
