import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../services/auth_service.dart';
import '../../state/app_state.dart';
import 'academic_form.dart';
import 'verify_code_screen.dart';
import 'widgets.dart';

/// Inscription en 3 étapes : identité → statut d'étude → profil académique.
/// Le compte n'est créé qu'après validation du code envoyé par e-mail.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  int _step = 0;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _formKey = GlobalKey<AcademicFormState>();
  StudyStatus? _status;
  String? _nameError, _emailError, _passwordError, _confirmError, _error;
  bool _busy = false;

  static const _titles = ['معلوماتك', 'مستواك الدراسي', 'معطياتك الدراسية'];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _error = null);
    if (_step == 0) {
      setState(() {
        _nameError = AuthService.validateName(_name.text);
        _emailError = AuthService.validateEmail(_email.text);
        _passwordError = AuthService.validatePassword(_password.text);
        _confirmError = _confirm.text != _password.text ? 'كلمتين العبور موش كيف كيف.' : null;
      });
      if ([_nameError, _emailError, _passwordError, _confirmError].any((e) => e != null)) return;
      setState(() => _step = 1);
    } else if (_step == 1) {
      if (_status == null) {
        setState(() => _error = 'اختار مستواك باش تكمّل.');
        return;
      }
      setState(() => _step = 2);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
    } else {
      setState(() {
        _step--;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    final profile = _formKey.currentState?.buildProfile();
    if (profile == null) return;
    setState(() => _busy = true);
    try {
      await context.read<AppState>().auth.requestSignUp(SignUpData(
            fullName: _name.text,
            email: _email.text,
            password: _password.text,
            profile: profile,
          ));
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(email: _email.text.trim(), purpose: CodePurpose.signup),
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
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_back),
            onPressed: _back,
          ),
          title: const Text('حساب جديد'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StepIndicator(step: _step, titles: _titles),
                const SizedBox(height: 14),
                KCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(_titles[_step], style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      if (_step == 0) _identity(),
                      if (_step == 1) _statusChoice(),
                      if (_step == 2) AcademicForm(key: _formKey, status: _status!),
                      FormError(_error),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _busy ? null : _next,
                        child: _busy
                            ? const SizedBox(
                                width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                            : Text(_step < 2 ? 'كمّل' : 'ابعثلي كود التأكيد'),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('عندك حساب؟'),
                    TextButton(
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                      child: const Text('سجّل دخولك'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _identity() => AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(
                labelText: 'الإسم واللقب',
                errorText: _nameError,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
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
              label: 'كلمة العبور (8 حروف وأرقام على الأقل)',
              errorText: _passwordError,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 14),
            PasswordField(controller: _confirm, label: 'عاود كلمة العبور', errorText: _confirmError),
          ],
        ),
      );

  Widget _statusChoice() {
    const details = {
      StudyStatus.bac: ('🎓', 'باكالوريا', 'احسب السكور FG واعمل اختبار الشعب.'),
      StudyStatus.prepa: ('📖', 'مرحلة تحضيرية', 'MP / PC / PT : قارن ترتيبك بمدارس المهندسين.'),
      StudyStatus.licence: ('💼', 'إجازة', 'مناظرات، ماسترات وقراية في الخارج.'),
    };
    return Column(
      children: [
        Text('الاختيار هذا يتسجّل مع حسابك.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        for (final s in StudyStatus.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _StatusCard(
              emoji: details[s]!.$1,
              title: details[s]!.$2,
              text: details[s]!.$3,
              selected: _status == s,
              onTap: () => setState(() {
                _status = s;
                _error = null;
              }),
            ),
          ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.emoji,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? AppColors.blueSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? AppColors.blue : AppColors.line, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(text, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? AppColors.blue : AppColors.faint,
                ),
              ],
            ),
          ),
        ),
      );
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.titles});

  final int step;
  final List<String> titles;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الخطوة ${step + 1} من ${titles.length}', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          KProgressBar((step + 1) / titles.length, color: AppColors.blue),
        ],
      );
}
