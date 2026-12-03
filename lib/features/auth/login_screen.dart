import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../models/enums.dart';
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
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _emailError = AuthService.validateEmail(_email.text);
      _error = null;
    });
    if (_emailError != null) return;
    if (_password.text.isEmpty) {
      setState(() => _error = 'اكتب كلمة العبور.');
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<AppState>().auth.requestLogin(_email.text, _password.text);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(email: _email.text.trim(), purpose: CodePurpose.login),
        ),
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const AuthHeader(),
                  KCard(
                    padding: const EdgeInsets.all(22),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('مرحبا بيك من جديد 👋', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text('سجّل دخولك واكتشف مسارك', style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            autofillHints: const [AutofillHints.email],
                            decoration: InputDecoration(
                              labelText: 'البريد الإلكتروني',
                              hintText: 'name@example.com',
                              errorText: _emailError,
                              prefixIcon: const Icon(Icons.mail_outline),
                            ),
                          ),
                          const SizedBox(height: 14),
                          PasswordField(
                            controller: _password,
                            label: 'كلمة العبور',
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => _submit(),
                          ),
                          FormError(_error),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                                : const Text('تسجيل الدخول'),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'باش نبعثولك كود تأكيد في الإيميل في كل دخول.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('ما عندكش حساب؟'),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignUpScreen()),
                        ),
                        child: const Text('اعمل حساب'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
