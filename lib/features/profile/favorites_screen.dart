import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../state/app_state.dart';
import '../news/news_screen.dart';

/// Dates limites sauvegardées depuis les actualités.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('الآجال المحفوظة')),
      body: SafeArea(
        child: FutureBuilder<Set<int>>(
          key: ValueKey(state.version),
          future: state.content.favorites(state.student!),
          builder: (context, snap) {
            final favs = snap.data ?? const <int>{};
            final items = state.content.getNews().where((n) => favs.contains(n.id)).toList()
              ..sort((a, b) => a.deadline.compareTo(b.deadline));
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (items.isEmpty)
                  const EmptyState(
                    icon: Icons.bookmark_border,
                    text: 'ما حفظت حتى أجل. افتح خبر واضغط على علامة الحفظ.',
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
