import 'dart:convert';
import 'dart:io';

import 'package:khotwa_tn/data/catalog.dart';
import 'package:khotwa_tn/services/email_service.dart';

/// Charge le vrai catalogue depuis assets/data (les tests tournent à la racine du projet).
Catalog loadCatalog() {
  dynamic j(String name) => jsonDecode(File('assets/data/$name').readAsStringSync());
  return Catalog.fromJson(
    sections: j('bac_sections.json') as Map<String, dynamic>,
    regions: j('regions.json') as List,
    domains: j('domains.json') as List,
    tests: j('orientation_tests.json') as List,
    mbti: j('mbti.json') as Map<String, dynamic>,
    specialties: j('specialties.json') as Map<String, dynamic>,
    news: j('news.json') as List,
    articles: j('articles.json') as Map<String, dynamic>,
    documents: j('documents.json') as List,
    help: j('help.json') as List,
  );
}

/// Horloge contrôlée par le test.
class FakeClock {
  FakeClock(this.now);

  DateTime now;

  DateTime call() => now;

  void advance(Duration d) => now = now.add(d);
}

/// Boîte e-mail de test : garde le dernier code envoyé.
class CapturingEmailService implements EmailService {
  final List<String> codes = [];

  String get last => codes.last;

  @override
  Future<void> sendVerificationCode(String email, String code) async => codes.add(code);
}
