import 'package:supabase_flutter/supabase_flutter.dart';

/// Lit tout le contenu de Khotwa dans la base Supabase (tables publiques
/// décrites dans supabase/migrations/20261219161022_contenu.sql).
///
/// Le résultat garde la même forme que les anciens fichiers JSON, pour que
/// [Catalog.fromJson] et tous les écrans restent inchangés.
class RemoteCatalog {
  RemoteCatalog(this.client);

  final SupabaseClient client;

  /// Les lignes d'une table, triées.
  Future<List<Map<String, dynamic>>> _rows(String table, {String order = 'id'}) async {
    final data = await client.from(table).select().order(order);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Télécharge le contenu. Lance une exception si la base ne répond pas.
  Future<Map<String, dynamic>> fetch() async {
    // Toutes les tables en parallèle : une seule attente.
    final r = await Future.wait([
      _rows('subjects', order: 'code'), // 0
      _rows('bac_sections', order: 'sort'), // 1
      _rows('regions'), // 2
      _rows('domains'), // 3
      _rows('orientation_tests'), // 4
      _rows('test_questions', order: 'number'), // 5
      _rows('institutions'), // 6
      _rows('specialties', order: 'sort'), // 7
      _rows('admission_criteria'), // 8
      _rows('news'), // 9
      _rows('article_categories'), // 10
      _rows('articles'), // 11
      _rows('document_categories', order: 'sort'), // 12
      _rows('required_papers', order: 'sort'), // 13
      _rows('help_entries'), // 14
    ]);

    return {
      'sections': {
        'subjects': {for (final s in r[0]) s['code']: s['label']},
        'sections': [
          for (final s in r[1])
            {
              'id': s['id'],
              'enum': s['enum_code'],
              'name': s['name'],
              'coefficients': s['coefficients'],
              'subjects': s['subjects'],
            }
        ],
      },
      'regions': [
        for (final x in r[2]) {'id': x['id'], 'name': x['name'], 'group': x['group_code']}
      ],
      'domains': [
        for (final d in r[3])
          {
            'id': d['id'],
            'code': d['code'],
            'target': d['target'],
            'name': d['name'],
            'description': d['description'],
            'careers': d['careers'],
          }
      ],
      'tests': [
        for (final t in r[4])
          {
            'id': t['id'],
            'targetStatus': t['target_status'],
            'topN': t['top_n'],
            'title': t['title'],
            'questions': [
              for (final q in r[5].where((q) => q['test_id'] == t['id']))
                {'id': q['number'], 'order': q['number'], 'text': q['text'], 'options': q['options']}
            ],
          }
      ],
      'specialties': _specialties(institutions: r[6], specialties: r[7], criteria: r[8]),
      'news': [for (final n in r[9]) _news(n)],
      'articles': {
        'categories': [for (final c in r[10]) {'id': c['id'], 'name': c['name']}],
        'articles': [
          for (final a in r[11])
            {
              'id': a['id'],
              'categoryId': a['category_id'],
              'emoji': a['emoji'],
              'readingMinutes': a['reading_minutes'],
              'title': a['title'],
              'intro': a['intro'],
              'sections': a['sections'],
              'sources': a['sources'],
              'levels': a['levels'],
              'blocks': a['blocks'],
            }
        ],
      },
      'documents': [
        for (final d in r[12])
          {
            'id': d['id'],
            'icon': d['icon'],
            'name': d['name'],
            'description': d['description'],
            'intro': d['intro'],
            'adminInfo': d['admin_info'],
            'isExample': d['is_example'],
            'papers': [
              for (final p in r[13].where((p) => p['category_id'] == d['id']))
                {'id': p['id'], 'label': p['label'], 'order': p['sort']}
            ],
          }
      ],
      'help': [
        for (final h in r[14])
          {'id': h['id'], 'category': h['category'], 'question': h['question'], 'answer': h['answer']}
      ],
    };
  }

  static Map<String, dynamic> _news(Map<String, dynamic> n) => {
        'id': n['id'],
        'title': n['title'],
        'summary': n['summary'],
        'requiredDocs': n['required_docs'],
        'source': n['source'],
        'sourceUrl': n['source_url'],
        'publishedAt': n['published_at'],
        'deadline': n['deadline'],
        'category': n['category'],
        'categoryName': n['category_name'],
        'levels': n['levels'],
        'urgent': n['urgent'],
        'isExample': n['is_example'],
      };

  /// Spécialités avec leur établissement et leurs scores.
  /// Pour chaque section (Bac) ou filière (Prépa), on garde l'ANNÉE la plus
  /// récente : ajouter les scores 2026 suffit pour que l'app les utilise.
  static Map<String, dynamic> _specialties({
    required List<Map<String, dynamic>> institutions,
    required List<Map<String, dynamic>> specialties,
    required List<Map<String, dynamic>> criteria,
  }) {
    final instById = {for (final i in institutions) i['id']: i};
    final bac = <Map<String, dynamic>>[];
    final prepa = <Map<String, dynamic>>[];

    for (final s in specialties) {
      final mine = criteria.where((c) => c['specialty_id'] == s['id']).toList();

      // Année la plus récente pour chaque section / filière.
      final latest = <String, int>{};
      for (final c in mine) {
        final key = '${c['section'] ?? c['track']}';
        final year = c['year'] as int;
        if (year > (latest[key] ?? 0)) latest[key] = year;
      }

      final inst = instById[s['institution_id']] ?? const {};
      final json = {
        'id': s['id'],
        'name': s['name'],
        'domainCodes': s['domain_codes'],
        'geoBonus': s['geo_bonus'],
        'institution': {
          'name': inst['name'],
          'city': inst['city'],
          'region': inst['region_id'],
          'regionGroup': inst['region_group'],
          'type': inst['type'],
        },
        'criteria': [
          for (final c in mine)
            if (c['year'] == latest['${c['section'] ?? c['track']}'])
              {
                'type': c['type'],
                'year': c['year'],
                'section': c['section'],
                'minScore': c['min_score'],
                'formula': c['formula'],
                'extraCoefficients': c['extra_coefficients'],
                'track': c['track'],
                'firstRank': c['first_rank'],
                'maxRank': c['max_rank'],
                'seats': c['seats'],
                'estimated': c['estimated'],
              }
        ],
      };
      (s['target'] == 'PREPA' ? prepa : bac).add(json);
    }
    return {'bac': bac, 'prepa': prepa};
  }
}
