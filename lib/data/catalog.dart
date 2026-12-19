import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../l10n/l10n_text.dart';
import '../models/content.dart';
import '../models/documents.dart';
import '../models/enums.dart';
import '../models/orientation.dart';
import '../models/profile.dart';
import '../models/reference.dart';
import '../models/specialty.dart';

/// Données de référence (contenu, orientation, documents).
///
/// En ligne, elles viennent de la base Supabase (voir remote_catalog.dart et
/// supabase/content.sql) et peuvent changer sans nouvelle APK. Les fichiers
/// assets/data/ ne sont qu'une copie de secours (mode local, tests, premier
/// lancement sans Internet).
class Catalog {
  Catalog({
    required this.subjectLabels,
    required this.sections,
    required this.regions,
    required this.domains,
    required this.tests,
    required this.mbtiQuestions,
    required this.mbtiTypes,
    required this.specialties,
    required this.news,
    required this.articleCategories,
    required this.articles,
    required this.documents,
    required this.help,
  });

  final Map<String, L10nText> subjectLabels;
  final List<BacSectionInfo> sections;
  final List<Region> regions;
  final List<Domain> domains;
  final List<OrientationTest> tests;
  final List<Question> mbtiQuestions;
  final List<MbtiType> mbtiTypes;
  final List<Specialty> specialties;
  final List<NewsItem> news;
  final List<ArticleCategory> articleCategories;
  final List<Article> articles;
  final List<DocumentCategory> documents;
  final List<HelpEntry> help;

  BacSectionInfo section(BacSection s) => sections.firstWhere((x) => x.section == s);

  Region? region(String id) {
    for (final r in regions) {
      if (r.id == id) return r;
    }
    return null;
  }

  Domain? domain(StudyStatus target, String code) {
    for (final d in domains) {
      if (d.target == target && d.code == code) return d;
    }
    return null;
  }

  OrientationTest? testFor(StudyStatus status) {
    for (final t in tests) {
      if (t.targetStatus == status) return t;
    }
    return null;
  }

  L10nText subjectLabel(String code) => subjectLabels[code] ?? L10nText({'ar': code});

  static Future<Catalog> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<dynamic> j(String name) async => jsonDecode(await b.loadString('assets/data/$name'));

    final sections = await j('bac_sections.json') as Map<String, dynamic>;
    final mbti = await j('mbti.json') as Map<String, dynamic>;
    final specs = await j('specialties.json') as Map<String, dynamic>;
    final art = await j('articles.json') as Map<String, dynamic>;
    return fromJson(
      sections: sections,
      regions: await j('regions.json') as List,
      domains: await j('domains.json') as List,
      tests: await j('orientation_tests.json') as List,
      mbti: mbti,
      specialties: specs,
      news: await j('news.json') as List,
      articles: art,
      documents: await j('documents.json') as List,
      help: await j('help.json') as List,
    );
  }

  /// Construit le catalogue à partir du contenu téléchargé ([RemoteCatalog]).
  /// Le test de personnalité reste celui de [bundled] (remplacé en tâche 3).
  static Catalog fromContent(Map<String, dynamic> c, {required Catalog bundled}) {
    final built = fromJson(
      sections: Map<String, dynamic>.from(c['sections'] as Map),
      regions: c['regions'] as List,
      domains: c['domains'] as List,
      tests: c['tests'] as List,
      mbti: const {'questions': [], 'types': []},
      specialties: Map<String, dynamic>.from(c['specialties'] as Map),
      news: c['news'] as List,
      articles: Map<String, dynamic>.from(c['articles'] as Map),
      documents: c['documents'] as List,
      help: c['help'] as List,
    );
    return Catalog(
      subjectLabels: built.subjectLabels,
      sections: built.sections,
      regions: built.regions,
      domains: built.domains,
      tests: built.tests,
      mbtiQuestions: bundled.mbtiQuestions,
      mbtiTypes: bundled.mbtiTypes,
      specialties: built.specialties,
      news: built.news,
      articleCategories: built.articleCategories,
      articles: built.articles,
      documents: built.documents,
      help: built.help,
    );
  }

  /// Construit le catalogue à partir des JSON déjà décodés (utile pour les tests).
  static Catalog fromJson({
    required Map<String, dynamic> sections,
    required List regions,
    required List domains,
    required List tests,
    required Map<String, dynamic> mbti,
    required Map<String, dynamic> specialties,
    required List news,
    required Map<String, dynamic> articles,
    required List documents,
    required List help,
  }) {
    Map<String, dynamic> m(dynamic x) => Map<String, dynamic>.from(x as Map);

    final cats = (articles['categories'] as List).map((c) => ArticleCategory.fromJson(m(c))).toList();
    final catById = {for (final c in cats) c.id: c};

    return Catalog(
      subjectLabels: (sections['subjects'] as Map).map((k, v) => MapEntry(k as String, L10nText.from(v))),
      sections: (sections['sections'] as List).map((s) => BacSectionInfo.fromJson(m(s))).toList(),
      regions: regions.map((r) => Region.fromJson(m(r))).toList(),
      domains: domains.map((d) => Domain.fromJson(m(d))).toList(),
      tests: tests.map((t) => OrientationTest.fromJson(m(t))).toList(),
      mbtiQuestions: (mbti['questions'] as List).map((q) => Question.fromJson(m(q))).toList(),
      mbtiTypes: (mbti['types'] as List).map((t) => MbtiType.fromJson(m(t))).toList(),
      specialties: [
        ...(specialties['bac'] as List).map((s) => Specialty.fromJson(m(s), StudyStatus.bac)),
        ...(specialties['prepa'] as List).map((s) => Specialty.fromJson(m(s), StudyStatus.prepa)),
      ],
      news: news.map((n) => NewsItem.fromJson(m(n))).toList(),
      articleCategories: cats,
      articles: (articles['articles'] as List).map((a) => Article.fromJson(m(a), catById)).toList(),
      documents: documents.map((d) => DocumentCategory.fromJson(m(d))).toList(),
      help: help.map((h) => HelpEntry.fromJson(m(h))).toList(),
    );
  }
}
