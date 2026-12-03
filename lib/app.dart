import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';
import 'state/app_state.dart';

class KhotwaApp extends StatelessWidget {
  const KhotwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AppState, bool>((s) => s.isLoggedIn);
    return MaterialApp(
      title: 'خطوة · Khotwa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Arabe tunisien : l'interface entière passe de droite à gauche.
      locale: const Locale('ar', 'TN'),
      supportedLocales: const [Locale('ar', 'TN'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // La clé force une nouvelle pile de navigation à la connexion / déconnexion.
      home: loggedIn ? const MainShell(key: ValueKey('shell')) : const LoginScreen(key: ValueKey('login')),
    );
  }
}
