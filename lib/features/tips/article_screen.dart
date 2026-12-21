import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/source_card.dart';
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import 'article_blocks.dart';

/// Mode lecture d'un article, avec « marquer comme lu » explicite.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  Future<void> _markRead(BuildContext context) async {
    final state = context.read<AppState>();
    final isNew = await state.content.markAsRead(state.student!, article);
    if (!context.mounted) return;
    state.refresh();
    showToast(
      context,
      isNew ? context.tr('tips.markedRead', {'n': AppConfig.pointsPerArticle}) : context.tr('tips.alreadyRead'),
      icon: isNew ? Icons.star_rounded : Icons.check_circle_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    final lang = context.lang;
    final translated = article.title.has(lang);
    return Scaffold(
      appBar: AppBar(title: Text(article.category.name.on(context))),
      body: SafeArea(
        child: FutureBuilder<Map<int, DateTime>>(
          key: ValueKey(state.version),
          future: state.content.readArticles(state.student!),
          builder: (context, snap) {
            final read = snap.data?.containsKey(article.id) ?? false;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  children: [
                    IconTile(background: AppColors.amberSoft, size: 60, child: Text(article.emoji, style: const TextStyle(fontSize: 28))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(spacing: 6, runSpacing: 6, children: [
                        Pill.blue(article.category.name.on(context)),
                        Pill(readingLabel(context, article.readingMinutes), icon: Icons.schedule_rounded),
                        if (read) Pill.green(context.tr('tips.read'), icon: Icons.check_rounded),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(article.title.on(context), style: t.headlineSmall),
                if (!translated) ExampleNote(context.tr('content.notTranslated')),
                const SizedBox(height: 12),
                Text(article.intro.on(context), style: t.bodyLarge?.copyWith(color: AppColors.muted)),
                for (final s in article.sections) ...[
                  const SizedBox(height: 22),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(9)),
                        child: Text('${s.order}', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(s.heading.on(context), style: t.titleMedium)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(s.body.on(context), style: t.bodyLarge),
                ],
                // Vidéos, témoignages, tests, outils, liens et numéros d'aide.
                for (final b in article.blocks) ArticleBlockView(b),
                const SizedBox(height: 24),
                Text(context.tr('tips.sources'), style: t.titleMedium),
                const SizedBox(height: 10),
                if (article.sources.isEmpty)
                  SourceCard(label: context.tr('source.none'), url: null)
                else
                  for (final src in article.sources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SourceCard(label: src.label.on(context), url: src.url),
                    ),
                const SizedBox(height: 20),
                Text(context.tr(read ? 'tips.doneReading' : 'tips.finished'), style: t.bodySmall, textAlign: TextAlign.center),
                const SizedBox(height: 10),
                FilledButton.icon(
                  style: read ? FilledButton.styleFrom(backgroundColor: AppColors.green) : null,
                  onPressed: () => _markRead(context),
                  icon: Icon(read ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                  label: Text(context.tr(read ? 'tips.read' : 'tips.markRead')),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
