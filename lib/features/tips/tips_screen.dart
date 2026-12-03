import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import '../shell/page_header.dart';
import 'article_screen.dart';

/// Conseils : catégorie, durée de lecture, pastille lu / non lu.
class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  int? _category;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final tip = state.content.getWeeklyTip();
    final articles = state.catalog.articles.where((a) => _category == null || a.category.id == _category).toList();

    return SafeArea(
      child: FutureBuilder<Map<int, DateTime>>(
        key: ValueKey(state.version),
        future: state.content.readArticles(student),
        builder: (context, snap) {
          final read = snap.data ?? const <int, DateTime>{};
          final total = state.catalog.articles.length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [
              const PageHeader(title: 'نصائح وحياة جامعية', subtitle: 'أفكار صغيرة تعاونك كل يوم'),
              KCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('✅ المقروءة : ${read.length} من $total',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Pill.amber('نقاطك : ${student.points} ⭐'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    KProgressBar(total == 0 ? 0 : read.length / total),
                  ],
                ),
              ),
              const SectionTitle('نصيحة الأسبوع 💡'),
              _ArticleTile(article: tip.article, read: read.containsKey(tip.article.id), highlight: true),
              const SectionTitle('كل النصائح'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: const Text('الكل'),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                    ),
                    for (final c in state.catalog.articleCategories)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ChoiceChip(
                          label: Text(c.name),
                          selected: _category == c.id,
                          onSelected: (_) => setState(() => _category = c.id),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              for (final a in articles) _ArticleTile(article: a, read: read.containsKey(a.id)),
            ],
          );
        },
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.article, required this.read, this.highlight = false});

  final Article article;
  final bool read;
  final bool highlight;

  @override
  Widget build(BuildContext context) => KCard(
        accent: highlight ? AppColors.amber : null,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: article))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(
              background: highlight ? AppColors.amberSoft : AppColors.greySoft,
              child: Text(article.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, children: [
                    Pill(article.category.name),
                    read ? const Pill.green('✓ مقروءة') : const Pill('غير مقروءة'),
                  ]),
                  const SizedBox(height: 6),
                  Text(article.title, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.5)),
                  const SizedBox(height: 2),
                  Text('${article.readingLabel} قراءة', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.faint),
          ],
        ),
      );
}
