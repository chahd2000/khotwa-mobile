import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/content.dart';
import '../../state/app_state.dart';

/// Détail d'une actualité, avec lien vers la source officielle.
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.item});

  final NewsItem item;

  Future<void> _openSource(BuildContext context) async {
    final url = item.sourceUrl;
    if (url == null) {
      showToast(context, 'الرابط الرسمي مازال ما تزادش.');
      return;
    }
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) showToast(context, 'ما نجمناش نحلّو الرابط.');
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final state = context.read<AppState>();
    final added = await state.content.toggleFavorite(state.student!, item.id);
    if (!context.mounted) return;
    state.refresh();
    showToast(context, added ? 'تحفظ الأجل في «محفوظاتي».' : 'تنحّى من «محفوظاتي».');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final urgent = state.content.isUrgent(item);
    final d = item.daysLeft(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الخبر'),
        actions: [
          FutureBuilder<Set<int>>(
            key: ValueKey(state.version),
            future: state.content.favorites(state.student!),
            builder: (context, snap) {
              final fav = snap.data?.contains(item.id) ?? false;
              return IconButton(
                tooltip: fav ? 'نحّي من المحفوظات' : 'احفظ الأجل',
                icon: Icon(fav ? Icons.bookmark : Icons.bookmark_border, color: AppColors.blue),
                onPressed: () => _toggleFavorite(context),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KCard(
              accent: urgent ? AppColors.red : null,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, children: [
                    if (urgent) const Pill.red('عاجل'),
                    Pill.blue(item.categoryName),
                    if (item.isExample) const Pill.amber('مثال'),
                  ]),
                  const SizedBox(height: 10),
                  Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(item.source, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 14),
                  Text(item.summary, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: urgent ? AppColors.redSoft : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: urgent ? AppColors.red : AppColors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            d < 0
                                ? 'تسكّرت (${formatDate(item.deadline)})'
                                : 'آخر أجل : ${formatDate(item.deadline)} · ${daysLeftLabel(d)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('اللي لازم تحضّرو :', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  for (final doc in item.requiredDocs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: Text(doc)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (item.publishedAt != null)
                    Text('تم التثبّت منو بتاريخ ${formatDate(item.publishedAt!)}',
                        style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openSource(context),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('المصدر الرسمي'),
                  ),
                ],
              ),
            ),
            const ExampleNote('المعلومة هاذي مثال. ما تعتمدش على أي أجل من غير ما تتثبّت من البلاغ الرسمي.'),
          ],
        ),
      ),
    );
  }
}
