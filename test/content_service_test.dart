import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/core/config/app_config.dart';
import 'package:khotwa_tn/data/key_value_store.dart';
import 'package:khotwa_tn/data/local_database.dart';
import 'package:khotwa_tn/models/academic_profile.dart';
import 'package:khotwa_tn/models/auth_models.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/services/content_service.dart';
import 'package:khotwa_tn/services/notification_service.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalog();
  late LocalDatabase db;
  late FakeClock clock;
  late ContentService content;
  late Student student;

  setUp(() async {
    db = LocalDatabase(MemoryStore());
    clock = FakeClock(DateTime(2026, 12, 3));
    content = ContentService(db: db, news: catalog.news, articles: catalog.articles, clock: clock.call);
    student = Student(
      id: 1,
      fullName: 'Youssef Ben Salah',
      email: 'youssef@example.tn',
      passwordHash: 'x',
      passwordSalt: 'y',
      profile: LicenceProfile(field: '', year: 3, updatedAt: DateTime(2026)),
      createdAt: DateTime(2026),
    );
    await db.saveStudent(student);
  });

  group('ContentService', () {
    test('marquer comme lu : une seule fois, points ajoutés une fois', () async {
      final a = catalog.articles.first;
      expect(await content.markAsRead(student, a), isTrue);
      expect(await content.markAsRead(student, a), isFalse);
      expect(student.points, AppConfig.pointsPerArticle);
      expect((await content.readArticles(student)).keys, [a.id]);
    });

    test('actualités : urgentes d’abord, puis ouvertes par date', () {
      final list = content.getNews();
      var seenNonUrgent = false;
      for (final n in list) {
        if (!content.isUrgent(n)) seenNonUrgent = true;
        if (seenNonUrgent) expect(content.isUrgent(n), isFalse);
      }
    });

    test('urgent = date limite dans 7 jours ou moins', () {
      final n = catalog.news.first;
      clock.now = n.deadline.subtract(const Duration(days: 7));
      expect(content.isUrgent(n), isTrue);
      clock.now = n.deadline.subtract(const Duration(days: 8));
      expect(content.isUrgent(n), n.urgentFlag);
      clock.now = n.deadline.add(const Duration(days: 1));
      expect(content.isUrgent(n), isFalse, reason: 'une actualité fermée n’est plus urgente');
    });
  });

  group('NotificationService', () {
    test('pastille seulement s’il y a du non lu', () async {
      final service = NotificationService(db: db, content: content, clock: clock.call);
      expect(await service.hasUnread(student), isTrue, reason: 'au moins le conseil de la semaine');
      await service.markAllRead(student);
      expect(await service.hasUnread(student), isFalse);
    });
  });

  test('statut Licence', () {
    expect(student.status, StudyStatus.licence);
  });
}
