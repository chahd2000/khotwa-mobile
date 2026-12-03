import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';

/// Mode lecture d'un article, avec « marquer comme lu » explicite.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  Future<void> _markRead(BuildContext context) async {
    final state = context.read<AppState>();
    final isNew = await state.content.markAsRead(state.student!, article);
    if (!context.mounted) return;
    state.refresh();
    showToast(context, isNew ? 'يعطيك الصحة! +${AppConfig.pointsPerArticle} نقاط ⭐' : 'المقال هذا مقري من قبل.');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final body = Theme.of(context).textTheme.bodyLarge;
    return Scaffold(
      appBar: AppBar(title: Text(article.category.name)),
      body: SafeArea(
        child: FutureBuilder<Map<int, DateTime>>(
          key: ValueKey(state.version),
          future: state.content.readArticles(state.student!),
          builder: (context, snap) {
            final read = snap.data?.containsKey(article.id) ?? false;
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                KCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Pill.blue('${article.category.name} · ${article.readingLabel}'),
                          const Spacer(),
                          Text(article.emoji, style: const TextStyle(fontSize: 32)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      Text(article.intro, style: body?.copyWith(color: AppColors.muted)),
                      for (final s in article.sections) ...[
                        const SizedBox(height: 18),
                        Text('${s.order}. ${s.heading}', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(s.body, style: body),
                      ],
                      const Divider(height: 32),
                      Text(
                        read ? 'كمّلت قراية المقال 👏' : 'كمّلت قراية المقال؟ علّمو كمقروء.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: read ? FilledButton.styleFrom(backgroundColor: AppColors.green) : null,
                          onPressed: () => _markRead(context),
                          icon: Icon(read ? Icons.check_circle : Icons.check_circle_outline),
                          label: Text(read ? 'مقروءة' : 'علّمها كمقروءة'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
