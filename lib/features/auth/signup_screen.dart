import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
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
  String? _nameError, _emailError, _passwordError, _confirmError;
  AuthException? _error;
  bool _busy = false;

  static const _titles = ['signup.step1', 'signup.step2', 'signup.step3'];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _t(String? key) => key == null ? null : context.tr(key);

  void _next() {
    setState(() => _error = null);
    if (_step == 0) {
      setState(() {
        _nameError = _t(AuthService.validateName(_name.text));
        _emailError = _t(AuthService.validateEmail(_email.text));
        _passwordError = _t(AuthService.validatePassword(_password.text));
        _confirmError = _confirm.text != _password.text ? context.tr('err.passwordMatch') : null;
      });
      if ([_nameError, _emailError, _passwordError, _confirmError].any((e) => e != null)) return;
      setState(() => _step = 1);
    } else if (_step == 1) {
      if (_status == null) {
        setState(() => _error = const AuthException('err.chooseStatus'));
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
      await context.read<AppState>().backend.requestSignUp(SignUpData(
            fullName: _name.text,
            email: _email.text,
            password: _password.text,
            profile: profile,
          ));
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VerifyCodeScreen(email: _email.text.trim(), purpose: CodePurpose.signup)),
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
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthScaffold(
        showBack: true,
        title: context.tr('signup.title'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepIndicator(step: _step, count: _titles.length),
            const SizedBox(height: 16),
            AuthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.tr(_titles[_step]), style: t.headlineSmall),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: switch (_step) {
                        0 => _identity(),
                        1 => _statusChoice(),
                        _ => AcademicForm(key: _formKey, status: _status!),
                      },
                    ),
                  ),
                  FormError(_error == null ? null : context.trError(_error!)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (_step > 0) ...[
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(onPressed: _back, child: Text(context.tr('common.back'))),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 3,
                        child: BusyButton(
                          label: context.tr(_step < 2 ? 'common.continue' : 'signup.sendCode'),
                          busy: _busy,
                          onPressed: _next,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.tr('signup.haveAccount'), style: t.bodyMedium),
                TextButton(
                  onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: Text(context.tr('signup.login')),
                ),
              ],
            ),
          ],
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
                labelText: context.tr('auth.fullName'),
                errorText: _nameError,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 14),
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
              label: context.tr('auth.passwordNew'),
              errorText: _passwordError,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: 14),
            PasswordField(controller: _confirm, label: context.tr('auth.passwordConfirm'), errorText: _confirmError),
          ],
        ),
      );

  Widget _statusChoice() {
    const icons = {
      StudyStatus.bac: Icons.school_rounded,
      StudyStatus.prepa: Icons.menu_book_rounded,
      StudyStatus.licence: Icons.work_outline_rounded,
    };
    return Column(
      children: [
        Text(context.tr('signup.statusNote'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        for (final s in StudyStatus.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _StatusCard(
              icon: icons[s]!,
              title: context.tr(s.labelKey),
              text: context.tr('signup.status.${s.name}'),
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
    required this.icon,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.blueSoft : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: selected ? AppColors.blue : AppColors.line, width: selected ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  IconTile(
                    background: selected ? AppColors.blue : AppColors.surfaceAlt,
                    size: 46,
                    child: Icon(icon, color: selected ? Colors.white : AppColors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                        Text(text, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: selected ? AppColors.blue : AppColors.line),
                ],
              ),
            ),
          ),
        ),
      );
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('signup.stepOf', {'n': step + 1, 'total': count}),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i <= step ? Colors.white : const Color(0x55FFFFFF),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                if (i < count - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      );
}
