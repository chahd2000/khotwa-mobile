import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../services/auth_service.dart';
import '../../services/email_service.dart';
import '../../state/app_state.dart';
import 'widgets.dart';

/// Saisie du code à 6 chiffres (inscription ou connexion).
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key, required this.email, required this.purpose});

  final String email;
  final CodePurpose purpose;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _code = TextEditingController();
  AuthException? _error;
  bool _busy = false;
  int _wait = AppConfig.resendDelay.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _wait = AppConfig.resendDelay.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
      if (_wait == 0) t.cancel();
    });
  }

  Future<void> _verify() async {
    final state = context.read<AppState>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final student = await state.backend.verifyCode(widget.email, _code.text, widget.purpose);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final welcome = context.tr(widget.purpose == CodePurpose.signup ? 'verify.welcome' : 'verify.loggedIn');
      // Retour à la racine : l'app affiche alors l'accueil.
      Navigator.of(context).popUntil((r) => r.isFirst);
      state.signIn(student);
      messenger.showSnackBar(SnackBar(content: Text(welcome)));
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _error = e);
        _code.clear();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      await context.read<AppState>().backend.resendCode(widget.email, widget.purpose);
      if (!mounted) return;
      setState(() => _error = null);
      _code.clear();
      _startCountdown();
      showToast(context, context.tr('verify.resent'), icon: Icons.mark_email_unread_rounded);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final inbox = state.devInbox;
    final t = Theme.of(context).textTheme;
    final signup = widget.purpose == CodePurpose.signup;
    return AuthScaffold(
      showBack: true,
      title: context.tr('verify.title'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (inbox != null) _DevInboxBanner(inbox: inbox, email: widget.email),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: IconTile(
                    background: AppColors.blueSoft,
                    size: 68,
                    child: Icon(Icons.mark_email_read_rounded, color: AppColors.blue, size: 32),
                  ),
                ),
                const SizedBox(height: 16),
                Text(context.tr(signup ? 'verify.signupTitle' : 'verify.loginTitle'),
                    style: t.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(context.tr('verify.sentTo', {'n': AppConfig.codeLength}),
                    textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: AppColors.muted)),
                Text(widget.email,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 4),
                Text(context.tr(signup ? 'verify.signupNote' : 'verify.loginNote'),
                    textAlign: TextAlign.center, style: t.bodySmall),
                if (state.isCloud) ...[
                  const SizedBox(height: 4),
                  Text(context.tr('verify.spam'), textAlign: TextAlign.center, style: t.bodySmall),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: _code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  maxLength: AppConfig.codeLength,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 14),
                  decoration: const InputDecoration(counterText: '', hintText: '••••••', fillColor: AppColors.surfaceAlt),
                  onChanged: (v) {
                    if (v.length == AppConfig.codeLength && !_busy) _verify();
                  },
                ),
                FormError(_error == null ? null : context.trError(_error!)),
                const SizedBox(height: 18),
                BusyButton(label: context.tr('verify.submit'), busy: _busy, onPressed: _verify),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _wait > 0 ? null : _resend,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(_wait > 0 ? context.tr('verify.resendIn', {'s': _wait}) : context.tr('verify.resend')),
                ),
                Text(
                  context.tr('verify.rules', {
                    'min': AppConfig.codeValidity.inMinutes,
                    'n': AppConfig.codeMaxAttempts,
                  }),
                  textAlign: TextAlign.center,
                  style: t.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Encadré du mode local : montre le code « reçu » par e-mail.
class _DevInboxBanner extends StatelessWidget {
  const _DevInboxBanner({required this.inbox, required this.email});

  final DevInboxEmailService inbox;
  final String email;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DevMail?>(
        valueListenable: inbox.lastMail,
        builder: (context, mail, _) {
          if (mail == null || mail.email != email.trim().toLowerCase()) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.amberSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.amber),
            ),
            child: Row(
              children: [
                const Icon(Icons.science_outlined, color: AppColors.amberText),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('verify.demoTitle'),
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.amberText)),
                      Text(context.tr('verify.demoText'), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                SelectableText(
                  mail.code,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 4),
                ),
              ],
            ),
          );
        },
      );
}
