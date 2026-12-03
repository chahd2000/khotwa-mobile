import 'package:flutter/foundation.dart';

/// Interface d'envoi du code par e-mail (UML : EmailService).
abstract class EmailService {
  Future<void> sendVerificationCode(String email, String code);
}

/// Message reçu dans la boîte de démonstration.
class DevMail {
  const DevMail({required this.email, required this.code, required this.sentAt});

  final String email;
  final String code;
  final DateTime sentAt;
}

/// Mode simulé : aucun e-mail n'est réellement envoyé.
///
/// Le dernier code est publié dans [lastMail] pour que l'écran de
/// vérification l'affiche dans un encadré « وضع تجريبي ». À remplacer par
/// [SmtpEmailService] (ou Firebase) pour la version réelle.
class DevInboxEmailService implements EmailService {
  final ValueNotifier<DevMail?> lastMail = ValueNotifier<DevMail?>(null);

  @override
  Future<void> sendVerificationCode(String email, String code) async {
    lastMail.value = DevMail(email: email, code: code, sentAt: DateTime.now());
    debugPrint('[Khotwa · mode simulé] code pour $email : $code');
  }
}

/// Fonction d'envoi réelle, fournie par la couche réseau choisie
/// (serveur SMTP, Cloud Function, extension Firebase « Trigger Email »…).
typedef MailTransport = Future<void> Function({
  required String to,
  required String subject,
  required String text,
});

/// Envoi réel (UML : SmtpEmailService). Il ne contient que le message ;
/// le transport est injecté, ce qui garde les identifiants SMTP hors de
/// l'application. Voir docs/FIREBASE.md.
class SmtpEmailService implements EmailService {
  SmtpEmailService(this.transport);

  final MailTransport transport;

  @override
  Future<void> sendVerificationCode(String email, String code) => transport(
        to: email,
        subject: 'خطوة · كود التأكيد $code',
        text: 'مرحبا،\n\nالكود متاعك هو : $code\n'
            'صالح 5 دقايق، واستعملو مرة وحدة برك.\n'
            'كان موش إنت اللي طلبتو، تجاهل الرسالة هاذي.\n\nفريق خطوة',
      );
}
