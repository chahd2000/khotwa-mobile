import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_refresh.dart';
import '../../l10n/l10n_text.dart';
import '../../l10n/strings.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';
import '../shell/page_header.dart';
import 'news_detail_screen.dart';

/// Actualités : urgentes d'abord, puis par date limite.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, this.initialFilter});

  /// « urgent », une catégorie (« etranger »…), ou null pour tout.
  final String? initialFilter;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  late String _filter = widget.initialFilter ?? 'all';
  bool _mine = true;

  /// Filtre réellement affiché (« Tout » si la catégorie choisie n'a rien pour ce niveau).
  String _shown = 'all';
  bool _openOnly = true;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final now = DateTime.now();
    // Catégories proposées : seulement celles qui ont des actualités pour le
    // niveau de l'étudiant quand « Mon niveau » est coché. Ainsi, toucher une
    // catégorie affiche toujours quelque chose.
    final categories = <String, L10nText>{
      for (final n in state.catalog.news)
        if (!_mine || n.levels.contains(student.status)) n.category: n.categoryName,
    };
    final filter = _filter == 'all' || _filter == 'urgent' || categories.containsKey(_filter) ? _filter : 'all';
    _shown = filter;
    final q = _query.text.trim().toLowerCase();

    final list = state.content.getNews().where((n) {
      if (filter == 'urgent' && !state.content.isUrgent(n)) return false;
      if (filter != 'all' && filter != 'urgent' && n.category != filter) return false;
      if (_mine && !n.levels.contains(student.status)) return false;
      if (_openOnly && !n.isOpen(now)) return false;
      if (q.isNotEmpty && !'${n.title.all} ${n.source.all} ${n.summary.all}'.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: FutureBuilder<Set<int>>(
        key: ValueKey(state.version),
        future: state.content.favorites(student),
        builder: (context, snap) {
          final favs = snap.data ?? const <int>{};
          return ContentRefresh(
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, kTabBarSpace),
            children: [
              PageHeader(title: context.tr('news.title'), subtitle: context.tr('news.subtitle')),
              TextField(
                controller: _query,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: context.tr('news.search'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: context.tr('common.clear'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(_query.clear),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('all', context.tr('common.all')),
                    _chip('urgent', context.tr('news.urgent')),
                    for (final e in categories.entries) _chip(e.key, e.value.on(context)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: Text(context.tr('news.myLevel')),
                    selected: _mine,
                    selectedColor: AppColors.blueSoft,
                    labelStyle: TextStyle(color: _mine ? AppColors.blue : AppColors.navy, fontWeight: FontWeight.w700),
                    onSelected: (v) => setState(() {
                      _mine = v;
                      // La catégorie choisie n'existe pas pour mon niveau : retour à « Tout ».
                      if (v &&
                          _filter != 'all' &&
                          _filter != 'urgent' &&
                          !state.catalog.news.any((n) => n.category == _filter && n.levels.contains(student.status))) {
                        _filter = 'all';
                      }
                    }),
                  ),
                  FilterChip(
                    label: Text(context.tr('news.openOnly')),
                    selected: _openOnly,
                    selectedColor: AppColors.blueSoft,
                    labelStyle: TextStyle(color: _openOnly ? AppColors.blue : AppColors.navy, fontWeight: FontWeight.w700),
                    onSelected: (v) => setState(() => _openOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (list.isEmpty) EmptyState(icon: Icons.search_off_rounded, text: context.tr('news.empty')),
              for (final n in list) NewsCard(item: n, favorite: favs.contains(n.id)),
              ExampleNote(context.tr('news.note')),
            ],
            ),
          );
        },
      ),
    );
  }

  Widget _chip(String id, String label) {
    final selected = _shown == id;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: id == 'urgent' ? AppColors.red : AppColors.navy,
        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.navy, fontWeight: FontWeight.w700),
        onSelected: (_) => setState(() => _filter = id),
      ),
    );
  }
}

/// Carte d'actualité : badge urgent, source et date.
class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.item, this.favorite = false});

  final NewsItem item;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final urgent = state.content.isUrgent(item);
    final d = item.daysLeft(DateTime.now());
    final t = Theme.of(context).textTheme;
    return KCard(
      accent: urgent ? AppColors.red : null,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (urgent) ...[Pill.red(context.tr('news.urgent')), const SizedBox(width: 6)],
              Flexible(child: Pill.blue(item.categoryName.on(context))),
              const Spacer(),
              if (favorite) const Icon(Icons.bookmark_rounded, color: AppColors.blue, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.title.on(context), style: t.titleMedium),
          const SizedBox(height: 2),
          Text(item.source.on(context), style: t.bodySmall),
          const SizedBox(height: 8),
          Text(item.summary.on(context), style: t.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: urgent ? AppColors.redSoft : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_rounded, size: 16, color: urgent ? AppColors.red : AppColors.muted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    d == null
                        ? context.tr('days.ongoing')
                        : d < 0
                            ? '${context.tr('days.closed')} · ${formatDate(item.deadline!)}'
                            : '${context.tr('news.deadline')} ${formatDate(item.deadline!)} · ${daysLeftLabel(context, d)}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: urgent ? AppColors.red : AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
