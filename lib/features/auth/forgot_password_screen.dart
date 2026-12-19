import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../services/auth_service.dart';
import '../../state/app_state.dart';
import 'widgets.dart';

/// Mot de passe oublié, en deux étapes sur le même écran :
/// 1. l'étudiant écrit son e-mail → un code à 6 chiffres est envoyé ;
/// 2. il tape le code et son nouveau mot de passe → il est connecté.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  /// E-mail déjà tapé sur l'écran de connexion (peut être vide).
  final String email;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  AuthException? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Étape 1 : demander le code.
  Future<void> _sendCode() async {
    final emailKey = AuthService.validateEmail(_email.text);
    if (emailKey != null) {
      setState(() => _error = AuthException(emailKey));
      return;
    }
    await _run(() async {
      await context.read<AppState>().backend.requestPasswordReset(_email.text);
      if (mounted) setState(() => _codeSent = true);
    });
  }

  /// Étape 2 : code + nouveau mot de passe.
  Future<void> _save() async {
    final state = context.read<AppState>();
    await _run(() async {
      final student = await state.backend.resetPassword(_email.text, _code.text, _password.text);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final done = context.tr('forgot.done');
      Navigator.of(context).popUntil((r) => r.isFirst);
      state.signIn(student);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    });
  }

  /// Affiche le chargement et l'erreur éventuelle autour d'une action.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AuthScaffold(
      showBack: true,
      child: AuthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.tr('forgot.title'), style: t.headlineSmall),
            const SizedBox(height: 4),
            Text(
              _codeSent ? context.tr('forgot.sent', {'email': _email.text.trim()}) : context.tr('forgot.subtitle'),
              style: t.bodySmall,
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _email,
              enabled: !_codeSent,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: context.tr('auth.email'),
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: context.tr('forgot.code'),
                  prefixIcon: const Icon(Icons.pin_outlined),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 14),
              PasswordField(controller: _password, label: context.tr('forgot.newPassword')),
            ],
            FormError(_error == null ? null : context.trError(_error!)),
            const SizedBox(height: 20),
            BusyButton(
              label: context.tr(_codeSent ? 'forgot.save' : 'forgot.send'),
              busy: _busy,
              onPressed: _codeSent ? _save : _sendCode,
            ),
          ],
        ),
      ),
    );
  }
}
