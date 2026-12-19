import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/l10n_text.dart';

/// Un site officiel ou un guide PDF (table resources de Supabase).
class Resource {
  const Resource({required this.kind, required this.title, this.description, required this.url});

  /// 'portal' (site officiel) ou 'pdf' (guide à télécharger).
  final String kind;
  final L10nText title;
  final L10nText? description;
  final String url;

  bool get isPdf => kind == 'pdf';

  factory Resource.fromRow(Map<String, dynamic> r) => Resource(
        kind: r['kind'] as String? ?? 'portal',
        title: L10nText.from(r['title']),
        description: L10nText.maybe(r['description']),
        url: r['url'] as String,
      );
}

/// Lit les sites officiels et guides PDF en direct depuis la base :
/// l'équipe les modifie dans Supabase (Table Editor → resources).
class ResourceService {
  ResourceService(this.client);

  final SupabaseClient client;

  Future<List<Resource>> all() async {
    final rows = await client.from('resources').select().order('sort');
    return [for (final r in rows) Resource.fromRow(r)];
  }
}
