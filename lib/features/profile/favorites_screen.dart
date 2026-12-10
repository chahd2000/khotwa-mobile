import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../news/news_screen.dart';

/// Dates limites sauvegardées depuis les actualités.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile.saved'))),
      body: SafeArea(
        child: FutureBuilder<Set<int>>(
          key: ValueKey(state.version),
          future: state.content.favorites(state.student!),
          builder: (context, snap) {
            final favs = snap.data ?? const <int>{};
            final items = state.content.getNews().where((n) => favs.contains(n.id)).toList()
              ..sort((a, b) => (a.deadline ?? DateTime(9999)).compareTo(b.deadline ?? DateTime(9999)));
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                if (items.isEmpty)
                  EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    text: context.tr('saved.empty'),
                  ),
                for (final n in items) NewsCard(item: n, favorite: true),
              ],
            );
          },
        ),
      ),
    );
  }
}
