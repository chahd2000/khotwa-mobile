import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_refresh.dart';
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';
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
    final tip = state.content.getWeeklyTip(student.status);
    // Seulement les conseils du niveau de l'étudiant (Bac, Prépa ou Licence).
    final mine = state.content.articlesFor(student.status);
    final categories = [
      for (final c in state.catalog.articleCategories)
        if (mine.any((a) => a.category.id == c.id)) c,
    ];
    final articles = mine.where((a) => _category == null || a.category.id == _category).toList();

    return SafeArea(
      bottom: false,
      child: FutureBuilder<Map<int, DateTime>>(
        key: ValueKey(state.version),
        future: state.content.readArticles(student),
        builder: (context, snap) {
          final all = snap.data ?? const <int, DateTime>{};
          final read = {for (final a in mine) if (all.containsKey(a.id)) a.id: all[a.id]!};
          final total = mine.length;
          return ContentRefresh(
              child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, kTabBarSpace),
            children: [
              PageHeader(title: context.tr('tips.title'), subtitle: context.tr('tips.subtitle')),
              KCard(
                child: Row(
                  children: [
                    SizedBox(
                      width: 58,
                      height: 58,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: total == 0 ? 0 : read.length / total,
                            strokeWidth: 6,
                            color: AppColors.green,
                            backgroundColor: AppColors.greySoft,
                            strokeCap: StrokeCap.round,
                          ),
                          Text('${read.length}/$total', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('tips.progress'), style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(context.tr('tips.progressText', {'n': read.length, 'total': total}),
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Pill.amber(context.tr('common.points', {'n': student.points}), icon: Icons.star_rounded),
                  ],
                ),
              ),
              SectionTitle(context.tr('home.weeklyTip')),
              _ArticleTile(article: tip.article, read: read.containsKey(tip.article.id), highlight: true),
              SectionTitle(context.tr('tips.all')),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip(null, context.tr('common.all')),
                    for (final c in categories) _chip(c.id, c.name.on(context)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final a in articles) _ArticleTile(article: a, read: read.containsKey(a.id)),
            ],
          ),
            );
        },
      ),
    );
  }

  Widget _chip(int? id, String label) {
    final selected = _category == id;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.navy,
        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
        onSelected: (_) => setState(() => _category = id),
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
        color: highlight ? AppColors.amberSoft : AppColors.surface,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: article))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(
              background: highlight ? Colors.white : AppColors.surfaceAlt,
              size: 54,
              child: Text(article.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    Pill(article.category.name.on(context)),
                    read
                        ? Pill.green(context.tr('tips.read'), icon: Icons.check_rounded)
                        : Pill(context.tr('tips.unread'), background: Colors.white, foreground: AppColors.faint),
                  ]),
                  const SizedBox(height: 8),
                  Text(article.title.on(context), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.45)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Meta(Icons.schedule_rounded, readingLabel(context, article.readingMinutes)),
                      // Ce que contient le conseil : vidéos, test, outil.
                      if (article.blocks.whereType<VideoBlock>().isNotEmpty)
                        _Meta(Icons.play_circle_outline_rounded,
                            context.tr('tips.videos', {'n': article.blocks.whereType<VideoBlock>().length})),
                      if (article.blocks.whereType<QuizBlock>().isNotEmpty) _Meta(Icons.quiz_outlined, context.tr('tips.hasQuiz')),
                      if (article.blocks.whereType<ToolBlock>().isNotEmpty) _Meta(Icons.handyman_outlined, context.tr('tips.hasTool')),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
          ],
        ),
      );
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.faint),
          const SizedBox(width: 4),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
