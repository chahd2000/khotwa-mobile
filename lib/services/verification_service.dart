import 'dart:math';

import '../core/config/app_config.dart';
import '../core/utils/security.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../models/enums.dart';
import 'email_service.dart';

enum VerifyStatus { valid, wrong, expired, tooManyAttempts }

class VerifyResult {
  const VerifyResult(this.status, {this.remainingAttempts = 0});

  final VerifyStatus status;
  final int remainingAttempts;

  bool get isValid => status == VerifyStatus.valid;
}

/// Émet et vérifie les codes à usage unique (UML : VerificationService).
///
/// Règles : 6 chiffres, valable 5 min, 3 essais, renvoi après 60 s,
/// stocké haché (jamais en clair).
class VerificationService {
  VerificationService({
    required this.db,
    required this.email,
    Clock? clock,
    Random? random,
  })  : clock = clock ?? systemClock,
        random = random ?? Random.secure();

  final LocalDatabase db;
  final EmailService email;
  final Clock clock;
  final Random random;

  static String hashCode6(String email, CodePurpose purpose, String code) =>
      sha256Hex('khotwa|${normalizeEmail(email)}|${purpose.code}|$code');

  Future<void> sendCode(String emailAddress, CodePurpose purpose) async {
    final now = clock();
    final code = randomDigits(random, AppConfig.codeLength);
    await db.replaceCode(VerificationCode(
      email: normalizeEmail(emailAddress),
      codeHash: hashCode6(emailAddress, purpose, code),
      purpose: purpose,
      createdAt: now,
      expiresAt: now.add(AppConfig.codeValidity),
      maxAttempts: AppConfig.codeMaxAttempts,
    ));
    await email.sendVerificationCode(normalizeEmail(emailAddress), code);
  }

  Future<VerifyResult> verify(String emailAddress, String code, CodePurpose purpose) async {
    final c = await db.latestCode(emailAddress, purpose.code);
    if (c == null || c.consumed || c.isExpired(clock())) {
      return const VerifyResult(VerifyStatus.expired);
    }
    if (c.attemptsExhausted) {
      return const VerifyResult(VerifyStatus.tooManyAttempts);
    }
    final ok = constantTimeEquals(c.codeHash, hashCode6(emailAddress, purpose, code.trim()));
    if (ok) {
      c.consumed = true;
      await db.updateCode(c);
      return const VerifyResult(VerifyStatus.valid);
    }
    c.registerAttempt();
    await db.updateCode(c);
    if (c.attemptsExhausted) {
      return const VerifyResult(VerifyStatus.tooManyAttempts);
    }
    return VerifyResult(VerifyStatus.wrong, remainingAttempts: c.remainingAttempts);
  }

  /// Vrai si le délai de 60 s depuis le dernier envoi est passé.
  Future<bool> canResend(String emailAddress, CodePurpose purpose) async =>
      await secondsBeforeResend(emailAddress, purpose) == 0;

  Future<int> secondsBeforeResend(String emailAddress, CodePurpose purpose) async {
    final c = await db.latestCode(emailAddress, purpose.code);
    if (c == null) return 0;
    final wait = c.createdAt.add(AppConfig.resendDelay).difference(clock()).inSeconds;
    return wait > 0 ? wait : 0;
  }
}
