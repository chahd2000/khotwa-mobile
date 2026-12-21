import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../tips/article_screen.dart';

/// Mes conseils lus : les conseils déjà lus, du plus récent au plus ancien,
/// avec un bouton vers tous les conseils.
class ReadTipsScreen extends StatelessWidget {
  const ReadTipsScreen({super.key, required this.openAllTips});

  /// Ouvre l'onglet Conseils.
  final VoidCallback openAllTips;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('readTips.title'))),
      body: SafeArea(
        child: FutureBuilder<Map<int, DateTime>>(
          key: ValueKey(state.version),
          future: state.db.articleReads(state.student!.id),
          builder: (context, snap) {
            if (!snap.hasData) return const Loading();
            final reads = snap.data!;
            final mine = state.content.articlesFor(state.student!.status);
            final read = mine.where((a) => reads.containsKey(a.id)).toList()
              ..sort((a, b) => reads[b.id]!.compareTo(reads[a.id]!));
            final total = mine.length;
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(context.tr('readTips.count', {'n': read.length, 'total': total}), style: t.bodyMedium),
                const SizedBox(height: 8),
                KProgressBar(total == 0 ? 0 : read.length / total),
                const SizedBox(height: 14),
                for (final a in read)
                  KCard(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: a))),
                    child: Row(
                      children: [
                        IconTile(
                          background: AppColors.amberSoft,
                          size: 48,
                          child: Text(a.emoji, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title.on(context), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.35)),
                              Text('${readingLabel(context, a.readingMinutes)} · ${a.category.name.on(context)}',
                                  style: t.bodySmall),
                            ],
                          ),
                        ),
                        const Icon(Icons.check_circle_rounded, color: AppColors.green),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    openAllTips();
                  },
                  icon: const Icon(Icons.lightbulb_rounded),
                  label: Text(context.tr(read.length < total ? 'readTips.more' : 'readTips.all')),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
