import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/l10n/l10n_text.dart';
import 'package:khotwa_tn/models/content.dart';
import 'package:khotwa_tn/services/deadline_reminders.dart';

/// Faux téléphone : garde en mémoire les notifications programmées.
class _FakePhone implements NotificationScheduler {
  final scheduled = <int, (String, String, DateTime)>{};

  @override
  Future<void> schedule({required int id, required String title, required String body, required DateTime when}) async =>
      scheduled[id] = (title, body, when);

  @override
  Future<void> cancelAll() async => scheduled.clear();

  @override
  Future<void> requestPermission() async {}
}

NewsItem _news(int id, DateTime? deadline) => NewsItem(
      id: id,
      title: L10nText({'fr': 'Concours $id', 'ar': 'مناظرة $id'}),
      summary: const L10nText({'fr': ''}),
      requiredDocs: const [],
      source: const L10nText({'fr': 'Source'}),
      sourceUrl: null,
      publishedAt: null,
      deadline: deadline,
      category: 'concours',
      categoryName: const L10nText({'fr': 'Concours'}),
      levels: const [],
      urgentFlag: false,
      isExample: false,
    );

void main() {
  final now = DateTime(2026, 12, 19, 15, 0);

  test('veille et jour J à 9 h pour une date limite à venir', () async {
    final phone = _FakePhone();
    final n = await DeadlineReminders(phone, clock: () => now).sync([_news(4, DateTime(2026, 12, 25))], 'fr');
    expect(n, 2);
    expect(phone.scheduled[41]!.$3, DateTime(2026, 12, 24, 9));
    expect(phone.scheduled[42]!.$3, DateTime(2026, 12, 25, 9));
    expect(phone.scheduled[42]!.$1, contains("Aujourd'hui"));
    expect(phone.scheduled[42]!.$2, 'Concours 4');
  });

  test('rien pour une date passée ou sans date ; seulement le jour J si la veille est passée', () async {
    final phone = _FakePhone();
    final n = await DeadlineReminders(phone, clock: () => now).sync([
      _news(1, DateTime(2026, 12, 10)), // passée
      _news(2, null), // pas de date limite
      _news(3, DateTime(2026, 12, 20)), // veille = aujourd'hui 9 h, déjà passée
    ], 'ar');
    expect(n, 1);
    expect(phone.scheduled.keys, [32]);
    expect(phone.scheduled[32]!.$2, 'مناظرة 3');
  });

  test('désauvegarder : les anciens rappels sont annulés', () async {
    final phone = _FakePhone();
    final r = DeadlineReminders(phone, clock: () => now);
    await r.sync([_news(4, DateTime(2026, 12, 25))], 'fr');
    await r.sync(const [], 'fr');
    expect(phone.scheduled, isEmpty);
  });
}
