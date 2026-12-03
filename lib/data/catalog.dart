import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/content.dart';
import '../models/enums.dart';
import '../models/reference.dart';

/// Données de référence, lues une fois depuis assets/data/.
///
/// Elles viennent de backend/db.json du site web (voir
/// tool/convert_web_data.py) et restent des valeurs d'exemple.
///
/// Avancement : contenu (actualités, articles) et profil académique
/// (sections du Bac, gouvernorats). Les spécialités, tests et documents
/// arrivent dans la deuxième moitié du projet.
class Catalog {
  Catalog({
    required this.subjectLabels,
    required this.sections,
    required this.regions,
    required this.news,
    required this.articleCategories,
    required this.articles,
  });

  final Map<String, String> subjectLabels;
  final List<BacSectionInfo> sections;
  final List<Region> regions;
  final List<NewsItem> news;
  final List<ArticleCategory> articleCategories;
  final List<Article> articles;

  BacSectionInfo section(BacSection s) => sections.firstWhere((x) => x.section == s);

  Region? region(String id) {
    for (final r in regions) {
      if (r.id == id) return r;
    }
    return null;
  }

  String subjectLabel(String code) => subjectLabels[code] ?? code;

  static Future<Catalog> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<dynamic> j(String name) async => jsonDecode(await b.loadString('assets/data/$name'));

    return fromJson(
      sections: await j('bac_sections.json') as Map<String, dynamic>,
      regions: await j('regions.json') as List,
      news: await j('news.json') as List,
      articles: await j('articles.json') as Map<String, dynamic>,
    );
  }

  /// Construit le catalogue à partir des JSON déjà décodés (utile pour les tests).
  static Catalog fromJson({
    required Map<String, dynamic> sections,
    required List regions,
    required List news,
    required Map<String, dynamic> articles,
  }) {
    Map<String, dynamic> m(dynamic x) => Map<String, dynamic>.from(x as Map);

    final cats = (articles['categories'] as List).map((c) => ArticleCategory.fromJson(m(c))).toList();
    final catById = {for (final c in cats) c.id: c};

    return Catalog(
      subjectLabels: Map<String, String>.from(sections['subjects'] as Map),
      sections: (sections['sections'] as List).map((s) => BacSectionInfo.fromJson(m(s))).toList(),
      regions: regions.map((r) => Region.fromJson(m(r))).toList(),
      news: news.map((n) => NewsItem.fromJson(m(n))).toList(),
      articleCategories: cats,
      articles: (articles['articles'] as List).map((a) => Article.fromJson(m(a), catById)).toList(),
    );
  }
}
