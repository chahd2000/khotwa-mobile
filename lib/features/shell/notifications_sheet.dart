import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/content.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../news/news_detail_screen.dart';
import '../tips/article_screen.dart';

/// Liste des notifications. À l'ouverture tout est marqué lu
/// (séquence Accueil 2/2) et la pastille disparaît.
Future<void> showNotificationsSheet(BuildContext context) async {
  final state = context.read<AppState>();
  final student = state.student;
  if (student == null) return;
  final list = await state.notifications.getNotifications(student);
  if (!context.mounted) return;
  await state.notifications.markAllRead(student);
  if (!context.mounted) return;
  state.refresh();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text('الإشعارات والتنبيهات', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const EmptyState(
              icon: Icons.notifications_off_outlined,
              text: 'ما عندكش إشعارات. تنجم تفعّلها من الإعدادات.',
            ),
          for (final n in list) _NotificationTile(n: n),
        ],
      ),
    ),
  );
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n});

  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final (icon, color, soft) = switch (n.type) {
      NotificationType.urgentNews => (Icons.priority_high_rounded, AppColors.red, AppColors.redSoft),
      NotificationType.deadline => (Icons.schedule_rounded, AppColors.blue, AppColors.blueSoft),
      NotificationType.tip => (Icons.lightbulb_outline, AppColors.amber, AppColors.amberSoft),
    };
    return KCard(
      accent: n.read ? null : color,
      padding: const EdgeInsets.all(12),
      onTap: () {
        Navigator.pop(context);
        if (n.newsId != null) {
          final item = state.content.getNewsDetail(n.newsId!);
          if (item != null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item)));
          }
        } else if (n.articleId != null) {
          final a = state.content.getArticle(n.articleId!);
          if (a != null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: a)));
          }
        }
      },
      child: Row(
        children: [
          IconTile(background: soft, size: 40, child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(n.message, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
