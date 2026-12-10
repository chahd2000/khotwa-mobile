import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/core/config/app_config.dart';
import 'package:khotwa_tn/data/key_value_store.dart';
import 'package:khotwa_tn/data/local_database.dart';
import 'package:khotwa_tn/models/academic_profile.dart';
import 'package:khotwa_tn/models/auth_models.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/services/content_service.dart';
import 'package:khotwa_tn/services/document_vault_service.dart';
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
      id: '1',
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
      final n = catalog.news.firstWhere((x) => x.deadline != null);
      final deadline = n.deadline!;
      clock.now = deadline.subtract(const Duration(days: 7));
      expect(content.isUrgent(n), isTrue);
      clock.now = deadline.subtract(const Duration(days: 8));
      expect(content.isUrgent(n), n.urgentFlag);
      clock.now = deadline.add(const Duration(days: 1));
      expect(content.isUrgent(n), isFalse, reason: 'une actualité fermée n’est plus urgente');
    });

    test('sans date unique : toujours ouverte, jamais urgente', () {
      final n = catalog.news.firstWhere((x) => x.deadline == null);
      expect(n.isOpen(clock()), isTrue);
      expect(n.daysLeft(clock()), isNull);
      expect(content.isUrgent(n), isFalse);
    });

    test('toutes les actualités ont une source officielle', () {
      for (final n in catalog.news) {
        expect(n.isExample, isFalse, reason: n.title.of('fr'));
        expect(n.sourceUrl, startsWith('https://'), reason: n.title.of('fr'));
        expect(n.title.has('fr'), isTrue);
      }
    });

    test('favoris : ajout puis retrait', () async {
      expect(await content.toggleFavorite(student, 3), isTrue);
      expect(await content.favorites(student), {3});
      expect(await content.toggleFavorite(student, 3), isFalse);
      expect(await content.favorites(student), isEmpty);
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

  group('DocumentVaultService', () {
    test('cocher, décocher, progression et catégorie prête', () async {
      final vault = DocumentVaultService(db: db, categories: catalog.documents, clock: clock.call);
      final cin = vault.getCategories().first;
      for (final p in cin.papers) {
        await vault.toggleItem(student, p, true);
      }
      var progress = await vault.getCategoryProgress(student, cin);
      expect(progress.complete, isTrue);
      expect(progress.percent(), 1.0);

      await vault.toggleItem(student, cin.papers.first, false);
      progress = await vault.getCategoryProgress(student, cin);
      expect(progress.done, cin.papers.length - 1);
      expect(progress.complete, isFalse);

      final overall = await vault.getOverallProgress(student);
      expect(overall.total, catalog.documents.fold<int>(0, (n, c) => n + c.papers.length));
      expect(overall.done, cin.papers.length - 1);
    });
  });

  test('statut Licence sans test', () {
    expect(student.status, StudyStatus.licence);
  });
}
