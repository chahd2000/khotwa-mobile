import '../core/config/app_config.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../models/content.dart';
import '../models/enums.dart';
import 'content_service.dart';

/// Notifications de l'étudiant (UML : NotificationService).
///
/// Sans back-office, les notifications sont produites à partir du contenu :
/// actualité urgente, date limite proche (selon le niveau), conseil de la
/// semaine. L'état lu / non lu est enregistré par étudiant.
class NotificationService {
  NotificationService({required this.db, required this.content, Clock? clock})
      : clock = clock ?? systemClock;

  final LocalDatabase db;
  final ContentService content;
  final Clock clock;

  Future<List<AppNotification>> getNotifications(Student student) async {
    final settings = await db.settings(student.id);
    if (!settings.notificationsEnabled) return const [];
    final read = await db.readNotificationIds(student.id);
    final now = clock();
    final out = <AppNotification>[];

    for (final n in content.getNews()) {
      if (!n.isOpen(now) || !n.levels.contains(student.status)) continue;
      final d = n.daysLeft(now);
      final urgent = content.isUrgent(n);
      if (!urgent && d > AppConfig.deadlineNotifyWithinDays) continue;
      final id = 'news-${n.id}';
      out.add(AppNotification(
        id: id,
        title: n.title,
        message: d == 0 ? 'آخر أجل اليوم' : 'آخر أجل بعد $d ${d == 1 ? "نهار" : "أيام"}',
        type: urgent ? NotificationType.urgentNews : NotificationType.deadline,
        createdAt: n.publishedAt ?? now,
        read: read.contains(id),
        newsId: n.id,
      ));
    }

    final tip = content.getWeeklyTip();
    final tipId = 'tip-${tip.weekStart.toIso8601String().substring(0, 10)}';
    out.add(AppNotification(
      id: tipId,
      title: 'نصيحة الأسبوع ✨',
      message: tip.article.title,
      type: NotificationType.tip,
      createdAt: tip.weekStart,
      read: read.contains(tipId),
      articleId: tip.article.id,
    ));
    return out;
  }

  Future<bool> hasUnread(Student student) async =>
      (await getNotifications(student)).any((n) => !n.read);

  Future<void> markAllRead(Student student) async {
    final ids = (await getNotifications(student)).map((n) => n.id).toSet()
      ..addAll(await db.readNotificationIds(student.id));
    await db.saveReadNotificationIds(student.id, ids);
  }
}
