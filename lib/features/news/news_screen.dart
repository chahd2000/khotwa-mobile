import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';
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
    final categories = <String, String>{for (final n in state.catalog.news) n.category: n.categoryName};
    final q = _query.text.trim().toLowerCase();

    final list = state.content.getNews().where((n) {
      if (_filter == 'urgent' && !state.content.isUrgent(n)) return false;
      if (_filter != 'all' && _filter != 'urgent' && n.category != _filter) return false;
      if (_mine && !n.levels.contains(student.status)) return false;
      if (_openOnly && !n.isOpen(now)) return false;
      if (q.isNotEmpty && !'${n.title} ${n.source} ${n.summary}'.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    return SafeArea(
      child: FutureBuilder<Set<int>>(
        key: ValueKey(state.version),
        future: state.content.favorites(student),
        builder: (context, snap) {
          final favs = snap.data ?? const <int>{};
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [
              const PageHeader(title: 'أخبار وفرص 📰', subtitle: 'منح، مناظرات وآجال، في بلاصة وحدة.'),
              TextField(
                controller: _query,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'لوّج على عرض ولا منحة…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'امسح',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_query.clear),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('all', 'الكل'),
                    _chip('urgent', 'عاجل'),
                    for (final e in categories.entries) _chip(e.key, e.value),
                  ],
                ),
              ),
              Row(
                children: [
                  FilterChip(
                    label: const Text('على قد مستواي'),
                    selected: _mine,
                    onSelected: (v) => setState(() => _mine = v),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('المفتوحة برك'),
                    selected: _openOnly,
                    onSelected: (v) => setState(() => _openOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  text: 'ما فماش عروض بالفلاتر هاذم. شيل «على قد مستواي» ولا بدّل البحث.',
                ),
              for (final n in list) NewsCard(item: n, favorite: favs.contains(n.id)),
              const ExampleNote('الأخبار أمثلة من النسخة التجريبية. تثبّت ديما من المصدر الرسمي وتاريخ النشر.'),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String id, String label) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: _filter == id,
          selectedColor: id == 'urgent' ? AppColors.redSoft : AppColors.blueSoft,
          onSelected: (_) => setState(() => _filter = id),
        ),
      );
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
    return KCard(
      accent: urgent ? AppColors.red : null,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (urgent) const Padding(padding: EdgeInsetsDirectional.only(end: 6), child: Pill.red('عاجل')),
              Pill.blue(item.categoryName),
              const Spacer(),
              if (favorite) const Icon(Icons.bookmark, color: AppColors.blue, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(item.title, style: Theme.of(context).textTheme.titleMedium),
          Text(item.source, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(item.summary, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: urgent ? AppColors.red : AppColors.faint),
              const SizedBox(width: 4),
              Text(
                d < 0 ? 'تسكّرت' : 'آخر أجل : ${formatDate(item.deadline)} (${daysLeftLabel(d)})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: urgent ? AppColors.red : AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
