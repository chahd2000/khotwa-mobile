import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/source_card.dart';
import '../../l10n/strings.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import '../profile/points_screen.dart';

/// Détail d'une actualité, avec lien vers la source officielle.
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.item});

  final NewsItem item;

  Future<void> _toggleFavorite(BuildContext context) async {
    final state = context.read<AppState>();
    final added = await state.content.toggleFavorite(state.student!, item.id);
    if (!context.mounted) return;
    final lang = context.lang;
    state.refresh();
    // Date limite à venir : on prévient l'étudiant la veille et le jour même.
    final remind = added && (item.daysLeft(DateTime.now()) ?? -1) >= 0;
    showToast(context, context.tr(remind ? 'news.savedReminder' : (added ? 'news.saved' : 'news.unsaved')),
        icon: added ? Icons.bookmark_added_rounded : Icons.bookmark_remove_rounded);
    if (remind) await state.reminders?.scheduler.requestPermission().catchError((_) {});
    await state.syncReminders(lang);
    if (added && context.mounted) await celebrateRewards(context); // +10 points la première fois
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final urgent = state.content.isUrgent(item);
    final d = item.daysLeft(DateTime.now());
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('news.detail')),
        actions: [
          FutureBuilder<Set<int>>(
            key: ValueKey(state.version),
            future: state.content.favorites(state.student!),
            builder: (context, snap) {
              final fav = snap.data?.contains(item.id) ?? false;
              return IconButton(
                tooltip: context.tr(fav ? 'news.unsave' : 'news.save'),
                icon: Icon(fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: AppColors.blue),
                onPressed: () => _toggleFavorite(context),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (urgent) Pill.red(context.tr('news.urgent')),
              Pill.blue(item.categoryName.on(context)),
              if (item.isExample) Pill.amber(context.tr('common.example')),
            ]),
            const SizedBox(height: 12),
            Text(item.title.on(context), style: t.headlineSmall),
            const SizedBox(height: 4),
            Text(item.source.on(context), style: t.bodySmall?.copyWith(fontSize: 13.5)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: urgent
                    ? const LinearGradient(colors: [AppColors.red, Color(0xFFF26B75)])
                    : AppColors.brandGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('news.deadline'), style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12.5)),
                        Text(item.deadline == null ? context.tr('days.ongoing') : formatDate(item.deadline!),
                            // Une date s'écrit toujours de gauche à droite, même en arabe.
                            textDirection: item.deadline == null ? null : TextDirection.ltr,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  if (d != null) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(99)),
                    child: Text(daysLeftLabel(context, d),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(item.summary.on(context), style: t.bodyLarge),
            const SizedBox(height: 18),
            KCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('news.toPrepare'), style: t.titleMedium),
                  const SizedBox(height: 10),
                  for (final doc in item.requiredDocs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.green),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(doc.on(context))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SourceCard(label: item.source.on(context), url: item.sourceUrl, checkedAt: AppConfig.sourcesCheckedAt),
            if (item.isExample) ExampleNote(context.tr('news.detailNote')),
          ],
        ),
      ),
    );
  }
}
