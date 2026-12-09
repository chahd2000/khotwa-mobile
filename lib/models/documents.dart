import '../l10n/l10n_text.dart';

class RequiredPaper {
  const RequiredPaper({required this.id, required this.label, required this.order});

  final int id;
  final L10nText label;
  final int order;

  factory RequiredPaper.fromJson(Map<String, dynamic> j) => RequiredPaper(
        id: j['id'] as int,
        label: L10nText.from(j['label']),
        order: j['order'] as int,
      );
}

class AdminInfoItem {
  const AdminInfoItem({required this.label, required this.text});

  final L10nText label;
  final L10nText text;
}

/// Informations administratives : frais, lieu de dépôt, source officielle, date.
class AdminInfo {
  const AdminInfo({
    required this.items,
    required this.officialSourceUrl,
    required this.sourceLabel,
    required this.updatedAt,
  });

  /// Lignes libres (« وين تمشي؟ », « قداش تكلف؟ »…) reprises du site.
  final List<AdminInfoItem> items;
  final String? officialSourceUrl;
  final L10nText? sourceLabel;
  final DateTime? updatedAt;

  factory AdminInfo.fromJson(Map<String, dynamic> j) => AdminInfo(
        items: (j['items'] as List)
            .map((x) => AdminInfoItem(
                  label: L10nText.from((x as Map)['label']),
                  text: L10nText.from(x['text']),
                ))
            .toList(),
        officialSourceUrl: j['officialSourceUrl'] as String?,
        sourceLabel: L10nText.maybe(j['sourceLabel']),
        updatedAt: j['updatedAt'] == null ? null : DateTime.parse(j['updatedAt'] as String),
      );
}

class DocumentCategory {
  const DocumentCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.intro,
    required this.papers,
    required this.adminInfo,
  });

  final int id;
  final L10nText name;
  final String icon;
  final L10nText description;
  final L10nText intro;
  final List<RequiredPaper> papers;
  final AdminInfo adminInfo;

  factory DocumentCategory.fromJson(Map<String, dynamic> j) => DocumentCategory(
        id: j['id'] as int,
        name: L10nText.from(j['name']),
        icon: j['icon'] as String,
        description: L10nText.from(j['description']),
        intro: L10nText.from(j['intro']),
        papers: (j['papers'] as List)
            .map((p) => RequiredPaper.fromJson(Map<String, dynamic>.from(p as Map)))
            .toList(),
        adminInfo: AdminInfo.fromJson(Map<String, dynamic>.from(j['adminInfo'] as Map)),
      );
}

class VaultProgress {
  const VaultProgress({required this.done, required this.total});

  final int done;
  final int total;

  double percent() => total == 0 ? 0 : done / total;

  bool get complete => total > 0 && done >= total;
}
