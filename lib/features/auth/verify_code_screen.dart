import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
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
  String? _error;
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
      final session = await state.auth.verifyCode(widget.email, _code.text, widget.purpose);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final welcome =
          widget.purpose == CodePurpose.signup ? 'مرحبا بيك في خطوة! 🌿' : 'تم تسجيل الدخول بنجاح';
      // Retour à la racine : l'app affiche alors l'accueil.
      Navigator.of(context).popUntil((r) => r.isFirst);
      await state.signIn(session);
      messenger.showSnackBar(SnackBar(content: Text(welcome)));
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
        _code.clear();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      await context.read<AppState>().auth.resendCode(widget.email, widget.purpose);
      if (!mounted) return;
      setState(() => _error = null);
      _code.clear();
      _startCountdown();
      showToast(context, 'بعثنالك كود جديد.');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.read<AppState>().devInbox;
    final titles = widget.purpose == CodePurpose.signup
        ? ('أكّد بريدك الإلكتروني', 'الحساب يتعمل كي تأكّد الكود.')
        : ('كود الدخول', 'لحماية حسابك، نطلبو كود جديد في كل دخول.');
    return Scaffold(
      appBar: AppBar(title: const Text('كود التأكيد')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (inbox != null) _DevInboxBanner(inbox: inbox, email: widget.email),
              KCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const IconTile(
                      background: AppColors.blueSoft,
                      size: 56,
                      child: Icon(Icons.mark_email_read_outlined, color: AppColors.blue, size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(titles.$1, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(
                      'بعثنا كود من ${AppConfig.codeLength} أرقام لـ',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      widget.email,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(titles.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _code,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      maxLength: AppConfig.codeLength,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 12),
                      decoration: const InputDecoration(counterText: '', hintText: '••••••'),
                      onChanged: (v) {
                        if (v.length == AppConfig.codeLength && !_busy) _verify();
                      },
                    ),
                    FormError(_error),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _verify,
                      child: _busy
                          ? const SizedBox(
                              width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                          : const Text('أكّد'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _wait > 0 ? null : _resend,
                      child: Text(_wait > 0 ? 'تنجم تطلب كود جديد بعد $_wait ثانية' : 'عاود ابعث الكود'),
                    ),
                    Text(
                      'الكود صالح ${AppConfig.codeValidity.inMinutes} دقايق، وعندك ${AppConfig.codeMaxAttempts} محاولات.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encadré du mode simulé : montre le code « reçu » par e-mail.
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
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.amberSoft,
              borderRadius: BorderRadius.circular(16),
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
                      const Text('وضع تجريبي : ما فماش إيميل حقيقي',
                          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.amberText)),
                      Text('الكود اللي كان باش يوصلك :', style: Theme.of(context).textTheme.bodySmall),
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
