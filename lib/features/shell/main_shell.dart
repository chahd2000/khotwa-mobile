import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../chat/chat_screen.dart';
import '../documents/vault_screen.dart';
import '../home/home_screen.dart';
import '../news/news_screen.dart';
import '../profile/profile_screen.dart';
import '../tips/tips_screen.dart';

/// Barre d'onglets flottante à 5 entrées : Accueil, Actualités, Conseils,
/// Documents, Profil.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Permet à un écran de changer d'onglet (ex. « tout voir » sur l'accueil).
  static MainShellState of(BuildContext context) => context.findAncestorStateOfType<MainShellState>()!;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  /// Filtre demandé à l'onglet Actualités (ex. « urgent » ou une catégorie).
  String? newsFilter;

  static const home = 0, news = 1, tips = 2, documents = 3, profile = 4;

  @override
  void initState() {
    super.initState();
    // À l'ouverture : reprogrammer les rappels des actualités sauvegardées
    // (utile après une réinstallation ou une connexion sur un autre téléphone).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().syncReminders(context.lang);
      context.read<AppState>().checkRewards();
    });
  }

  void goTo(int index, {String? filter}) {
    setState(() {
      _index = index;
      if (filter != null) newsFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home_rounded, 'tab.home'),
      (Icons.newspaper_outlined, Icons.newspaper_rounded, 'tab.news'),
      (Icons.lightbulb_outline_rounded, Icons.lightbulb_rounded, 'tab.tips'),
      (Icons.folder_open_rounded, Icons.folder_rounded, 'tab.documents'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'tab.profile'),
    ];
    return Scaffold(
      extendBody: true,
      // Bouton du chatbot, au-dessus de la barre de navigation.
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 78),
        child: FloatingActionButton(
          tooltip: context.tr('chat.title'),
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
          child: const Icon(Icons.support_agent_rounded),
        ),
      ),
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          NewsScreen(initialFilter: newsFilter, key: ValueKey('news-$newsFilter')),
          const TipsScreen(),
          const VaultScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.line),
            boxShadow: const [BoxShadow(color: Color(0x1F1D3557), blurRadius: 30, offset: Offset(0, 12))],
          ),
          clipBehavior: Clip.antiAlias,
          child: NavigationBar(
            selectedIndex: _index,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (final it in items)
                NavigationDestination(icon: Icon(it.$1), selectedIcon: Icon(it.$2), label: context.tr(it.$3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marge basse des pages, pour ne pas passer sous la barre flottante.
const double kTabBarSpace = 110;
