import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/common.dart';
import 'locale_controller.dart';
import 'strings.dart';

const _flags = {AppLanguage.ar: '🇹🇳', AppLanguage.fr: '🇫🇷', AppLanguage.en: '🇬🇧'};

/// Écran du tout premier lancement : choisir sa langue.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<LocaleController>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  Image.asset('assets/images/logo_full.png', height: 150),
                  const SizedBox(height: 28),
                  // Titre écrit dans les 3 langues : on ne sait pas encore laquelle lire.
                  Text('اختار اللغة · Choisis ta langue · Choose your language',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 20),
                  for (final l in AppLanguage.values)
                    _LanguageTile(
                      language: l,
                      selected: ctrl.language == l,
                      onTap: () => ctrl.choose(l),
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

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.language, required this.selected, required this.onTap});

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: selected ? AppColors.blueSoft : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: selected ? AppColors.blue : AppColors.line, width: selected ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Text(_flags[language]!, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      language.nativeName,
                      textDirection: language.isRtl ? TextDirection.rtl : TextDirection.ltr,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navy),
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: selected ? AppColors.blue : AppColors.line,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Bouton 🌐 des en-têtes : ouvre le choix de langue.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleController>().effective;
    return HeaderButton(
      tooltip: context.tr('lang.change'),
      onTap: () => showLanguageSheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, size: 20, color: AppColors.navy),
            const SizedBox(width: 6),
            Text(current.short, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
          ],
        ),
      ),
    );
  }
}

Future<void> showLanguageSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final ctrl = ctx.watch<LocaleController>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(ctx.tr('lang.title'), style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 14),
                for (final l in AppLanguage.values)
                  _LanguageTile(
                    language: l,
                    selected: ctrl.effective == l,
                    onTap: () {
                      ctrl.choose(l);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
