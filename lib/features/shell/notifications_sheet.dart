import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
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
      maxChildSize: 0.92,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        children: [
          Text(ctx.tr('notif.title'), style: Theme.of(ctx).textTheme.headlineSmall),
          const SizedBox(height: 14),
          if (list.isEmpty) EmptyState(icon: Icons.notifications_off_outlined, text: ctx.tr('notif.empty')),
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
      NotificationType.tip => (Icons.lightbulb_outline_rounded, AppColors.amber, AppColors.amberSoft),
    };
    final news = n.newsId == null ? null : state.content.getNewsDetail(n.newsId!);
    final article = n.articleId == null ? null : state.content.getArticle(n.articleId!);
    final title = news?.title.on(context) ?? context.tr('notif.weeklyTip');
    final String message;
    if (news != null) {
      final d = n.daysLeft ?? 0;
      message = d == 0 ? context.tr('notif.deadlineToday') : context.tr('notif.deadlineIn', {'n': d});
    } else {
      message = article?.title.on(context) ?? '';
    }
    return KCard(
      accent: n.read ? null : color,
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.pop(context);
        if (news != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(item: news)));
        } else if (article != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: article)));
        }
      },
      child: Row(
        children: [
          IconTile(background: soft, size: 44, child: Icon(icon, color: color, size: 21)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(message, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
