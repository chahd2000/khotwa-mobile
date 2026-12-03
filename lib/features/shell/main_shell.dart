import 'package:flutter/material.dart';

import '../home/home_screen.dart';
import '../news/news_screen.dart';
import '../profile/profile_screen.dart';
import '../tips/tips_screen.dart';
import 'coming_soon_screen.dart';

/// Barre d'onglets à 5 entrées : Accueil, Actualités, Conseils, Documents, Profil.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Permet à un écran de changer d'onglet (ex. « كل الأخبار » sur l'accueil).
  static MainShellState of(BuildContext context) => context.findAncestorStateOfType<MainShellState>()!;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  /// Filtre demandé à l'onglet Actualités (ex. « urgent » ou une catégorie).
  String? newsFilter;

  static const home = 0, news = 1, tips = 2, documents = 3, profile = 4;

  void goTo(int index, {String? filter}) {
    setState(() {
      _index = index;
      if (filter != null) newsFilter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          NewsScreen(initialFilter: newsFilter, key: ValueKey('news-$newsFilter')),
          const TipsScreen(),
          const ComingSoonScreen(
            title: 'خزنة الوثائق 🗂️',
            subtitle: 'حضّر أوراقك الإدارية خطوة بخطوة.',
            icon: Icons.folder_open_outlined,
            planned: [
              'CIN، Passeport، CTI، Bourse',
              'قائمة الوثائق اللي لازمك تحضّرها',
              'تقدّم كل ملف والتقدّم الكلّي',
              'المعاليم ومكان الإيداع والمصدر الرسمي',
            ],
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.newspaper_outlined), selectedIcon: Icon(Icons.newspaper_rounded), label: 'أخبار'),
          NavigationDestination(
              icon: Icon(Icons.lightbulb_outline), selectedIcon: Icon(Icons.lightbulb_rounded), label: 'نصائح'),
          NavigationDestination(
              icon: Icon(Icons.folder_open_outlined), selectedIcon: Icon(Icons.folder_rounded), label: 'الوثائق'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_rounded), label: 'حسابي'),
        ],
      ),
    );
  }
}
