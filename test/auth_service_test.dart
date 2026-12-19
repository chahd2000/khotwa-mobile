import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/data/key_value_store.dart';
import 'package:khotwa_tn/data/local_database.dart';
import 'package:khotwa_tn/models/academic_profile.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/services/auth_service.dart';
import 'package:khotwa_tn/services/verification_service.dart';

import 'helpers.dart';

void main() {
  late FakeClock clock;
  late CapturingEmailService mail;
  late LocalDatabase db;
  late AuthService auth;

  const email = 'Amira@Example.tn';
  const password = 'motdepasse1';

  SignUpData signUp() => SignUpData(
        fullName: 'Amira Trabelsi',
        email: email,
        password: password,
        profile: PrepaProfile(track: PrepaTrack.mp, rank: 120, concoursYear: 2026, updatedAt: DateTime(2026)),
      );

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 3, 10));
    mail = CapturingEmailService();
    db = LocalDatabase(MemoryStore());
    auth = AuthService(
      db: db,
      verification: VerificationService(db: db, email: mail, clock: clock.call),
      clock: clock.call,
    );
  });

  test('inscription : le compte n’existe qu’après le code', () async {
    await auth.requestSignUp(signUp());
    expect(mail.last, matches(RegExp(r'^\d{6}$')));
    expect(await db.studentByEmail(email), isNull, reason: 'en attente seulement');
    expect(await db.pending(email), isNotNull);

    final session = await auth.verifyCode(email, mail.last, CodePurpose.signup);
    final student = await db.studentByEmail(email);
    expect(student, isNotNull);
    expect(student!.email, 'amira@example.tn');
    expect(student.passwordHash, isNot(contains(password)));
    expect(session.studentId, student.id);
    expect(await db.pending(email), isNull);
  });

  test('le code est stocké haché, jamais en clair', () async {
    await auth.requestSignUp(signUp());
    final raw = await db.store.read('kh_codes');
    expect(raw, isNot(contains(mail.last)));
  });

  test('e-mail déjà utilisé refusé', () async {
    await auth.requestSignUp(signUp());
    await auth.verifyCode(email, mail.last, CodePurpose.signup);
    await expectLater(auth.requestSignUp(signUp()), throwsA(isA<AuthException>()));
  });

  test('code faux : essais restants, puis blocage au 3e', () async {
    await auth.requestSignUp(signUp());
    final good = mail.last;
    final wrong = good == '000000' ? '111111' : '000000';
    await expectLater(
      auth.verifyCode(email, wrong, CodePurpose.signup),
      throwsA(isA<AuthException>()
          .having((e) => e.key, 'key', 'err.codeWrong')
          .having((e) => e.args['n'], 'restants', 2)),
    );
    await expectLater(auth.verifyCode(email, wrong, CodePurpose.signup), throwsA(isA<AuthException>()));
    await expectLater(
      auth.verifyCode(email, wrong, CodePurpose.signup),
      throwsA(isA<AuthException>().having((e) => e.key, 'key', 'err.codeTooMany')),
    );
    // Même le bon code est refusé après 3 essais.
    await expectLater(auth.verifyCode(email, good, CodePurpose.signup), throwsA(isA<AuthException>()));
  });

  test('code expiré après 5 minutes', () async {
    await auth.requestSignUp(signUp());
    clock.advance(const Duration(minutes: 5, seconds: 1));
    await expectLater(
      auth.verifyCode(email, mail.last, CodePurpose.signup),
      throwsA(isA<AuthException>().having((e) => e.key, 'key', 'err.codeExpired')),
    );
  });

  test('renvoi possible seulement après 60 s, et l’ancien code ne marche plus', () async {
    await auth.requestSignUp(signUp());
    final first = mail.last;
    await expectLater(auth.resendCode(email, CodePurpose.signup), throwsA(isA<AuthException>()));
    clock.advance(const Duration(seconds: 60));
    await auth.resendCode(email, CodePurpose.signup);
    expect(mail.codes.length, 2);
    if (mail.last != first) {
      await expectLater(auth.verifyCode(email, first, CodePurpose.signup), throwsA(isA<AuthException>()));
    }
    await auth.verifyCode(email, mail.last, CodePurpose.signup);
  });

  test('connexion : erreur générique, et AUCUN code (le code ne sert qu’à l’inscription)', () async {
    await auth.requestSignUp(signUp());
    await auth.verifyCode(email, mail.last, CodePurpose.signup);

    await expectLater(
      auth.login(email, 'mauvais123'),
      throwsA(isA<AuthException>().having((e) => e.key, 'key', AuthService.genericLoginError)),
    );
    await expectLater(
      auth.login('inconnu@example.tn', password),
      throwsA(isA<AuthException>().having((e) => e.key, 'key', AuthService.genericLoginError)),
    );

    final before = mail.codes.length;
    final session = await auth.login(email, password);
    expect(session.isActive(clock()), isTrue);
    expect(mail.codes.length, before, reason: 'pas de code à la connexion');
  });

  test('mot de passe oublié : code puis nouveau mot de passe', () async {
    await auth.requestSignUp(signUp());
    await auth.verifyCode(email, mail.last, CodePurpose.signup);

    // Adresse inconnue : aucun e-mail, aucune erreur (on ne révèle rien).
    final before = mail.codes.length;
    await auth.requestPasswordReset('inconnu@example.tn');
    expect(mail.codes.length, before);

    await auth.requestPasswordReset(email);
    expect(mail.codes.length, before + 1);
    await expectLater(auth.resetPassword(email, mail.last, 'court'), throwsA(isA<AuthException>()));
    final session = await auth.resetPassword(email, mail.last, 'nouveau2026');
    expect(session.isActive(clock()), isTrue);

    await expectLater(auth.login(email, password), throwsA(isA<AuthException>()));
    expect((await auth.login(email, 'nouveau2026')).isActive(clock()), isTrue);
  });

  test('déconnexion : la session est invalidée', () async {
    await auth.requestSignUp(signUp());
    final session = await auth.verifyCode(email, mail.last, CodePurpose.signup);
    expect(await auth.restoreSession(), isNotNull);
    await auth.logout(session);
    expect(await auth.restoreSession(), isNull);
    expect((await db.session(session.token))!.isActive(clock()), isFalse);
  });

  test('validation des champs', () {
    expect(AuthService.validateEmail('pas-un-mail'), isNotNull);
    expect(AuthService.validateEmail('a@b.tn'), isNull);
    expect(AuthService.validatePassword('court1'), isNotNull);
    expect(AuthService.validatePassword('seulementdeslettres'), isNotNull);
    expect(AuthService.validatePassword('lettres123'), isNull);
  });
}
