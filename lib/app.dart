import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';
import 'l10n/language_picker.dart';
import 'l10n/locale_controller.dart';
import 'state/app_state.dart';

class KhotwaApp extends StatelessWidget {
  const KhotwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AppState, bool>((s) => s.isLoggedIn);
    final lang = context.watch<LocaleController>();
    final Widget home;
    if (!lang.hasChosen) {
      home = const LanguageScreen(key: ValueKey('language'));
    } else if (loggedIn) {
      home = const MainShell(key: ValueKey('shell'));
    } else {
      home = const LoginScreen(key: ValueKey('login'));
    }
    return MaterialApp(
      title: 'Khotwa · خطوة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // L'arabe passe toute l'interface de droite à gauche ; FR et EN de gauche à droite.
      locale: lang.effective.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // La clé force une nouvelle pile de navigation à la connexion / déconnexion.
      home: home,
    );
  }
}
