import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/strings.dart';
import '../../services/auth_service.dart';
import '../../state/app_state.dart';
import 'signup_screen.dart';
import 'verify_code_screen.dart';
import 'widgets.dart';

/// Connexion : e-mail + mot de passe, puis code envoyé par e-mail.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _emailError;
  AuthException? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final emailKey = AuthService.validateEmail(_email.text);
    setState(() {
      _emailError = emailKey == null ? null : context.tr(emailKey);
      _error = null;
    });
    if (emailKey != null) return;
    if (_password.text.isEmpty) {
      setState(() => _error = const AuthException('err.passwordEmpty'));
      return;
    }
    setState(() => _busy = true);
    try {
      final purpose = await context.read<AppState>().backend.requestLogin(_email.text, _password.text);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VerifyCodeScreen(email: _email.text.trim(), purpose: purpose)),
      );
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
      child: Column(
        children: [
          const AuthHeader(),
          AuthCard(
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.tr('login.title'), style: t.headlineSmall),
                  const SizedBox(height: 4),
                  Text(context.tr('login.subtitle'), style: t.bodySmall),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: context.tr('auth.email'),
                      hintText: 'name@example.com',
                      errorText: _emailError,
                      prefixIcon: const Icon(Icons.alternate_email_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  PasswordField(
                    controller: _password,
                    label: context.tr('auth.password'),
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _submit(),
                  ),
                  FormError(_error == null ? null : context.trError(_error!)),
                  const SizedBox(height: 20),
                  BusyButton(label: context.tr('login.submit'), busy: _busy, onPressed: _submit),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shield_outlined, size: 15, color: AppColors.faint),
                      const SizedBox(width: 6),
                      Flexible(child: Text(context.tr('login.codeNote'), style: t.bodySmall, textAlign: TextAlign.center)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(context.tr('login.noAccount'), style: t.bodyMedium),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                child: Text(context.tr('login.createAccount')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
