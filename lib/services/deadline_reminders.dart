import '../l10n/strings.dart';
import '../models/content.dart';

/// Ce qui affiche vraiment une notification sur le téléphone
/// (voir PhoneNotifications) ; remplaçable par un faux dans les tests.
abstract class NotificationScheduler {
  /// Programme une notification dans la barre du téléphone à l'heure [when].
  Future<void> schedule({required int id, required String title, required String body, required DateTime when});

  /// Annule toutes les notifications programmées par Khotwa.
  Future<void> cancelAll();

  /// Android 13+ : demande l'autorisation d'afficher des notifications.
  Future<void> requestPermission();
}

/// Rappels des dates limites des actualités sauvegardées.
///
/// Pour chaque actualité sauvegardée dont la date limite n'est pas passée :
///   • la veille à 9 h : « Demain : dernier délai »,
///   • le jour même à 9 h : « Aujourd'hui : dernier délai ».
/// Les notifications arrivent dans la barre du téléphone, même app fermée.
class DeadlineReminders {
  DeadlineReminders(this.scheduler, {DateTime Function()? clock}) : clock = clock ?? DateTime.now;

  final NotificationScheduler scheduler;
  final DateTime Function() clock;

  /// Heure des rappels.
  static const hour = 9;

  /// Reprogramme tous les rappels d'après la liste des actualités sauvegardées.
  /// Renvoie le nombre de rappels programmés.
  Future<int> sync(Iterable<NewsItem> saved, String lang) async {
    await scheduler.cancelAll();
    final now = clock();
    var count = 0;
    for (final n in saved) {
      final d = n.deadline;
      if (d == null) continue;
      final title = n.title.of(lang);
      final reminders = [
        // id : 10 × id de l'actualité + 1 (veille) ou + 2 (jour J)
        (n.id * 10 + 1, DateTime(d.year, d.month, d.day - 1, hour), 'reminder.tomorrow'),
        (n.id * 10 + 2, DateTime(d.year, d.month, d.day, hour), 'reminder.today'),
      ];
      for (final (id, when, key) in reminders) {
        if (!when.isAfter(now)) continue;
        await scheduler.schedule(id: id, title: translate(lang, key), body: title, when: when);
        count++;
      }
    }
    return count;
  }

  /// Déconnexion : plus aucun rappel.
  Future<void> clear() => scheduler.cancelAll();
}
