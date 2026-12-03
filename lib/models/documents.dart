class RequiredPaper {
  const RequiredPaper({required this.id, required this.label, required this.order});

  final int id;
  final String label;
  final int order;

  factory RequiredPaper.fromJson(Map<String, dynamic> j) => RequiredPaper(
        id: j['id'] as int,
        label: j['label'] as String,
        order: j['order'] as int,
      );
}

class AdminInfoItem {
  const AdminInfoItem({required this.label, required this.text});

  final String label;
  final String text;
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
  final String? sourceLabel;
  final DateTime? updatedAt;

  factory AdminInfo.fromJson(Map<String, dynamic> j) => AdminInfo(
        items: (j['items'] as List)
            .map((x) => AdminInfoItem(
                  label: (x as Map)['label'] as String,
                  text: x['text'] as String,
                ))
            .toList(),
        officialSourceUrl: j['officialSourceUrl'] as String?,
        sourceLabel: j['sourceLabel'] as String?,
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
  final String name;
  final String icon;
  final String description;
  final String intro;
  final List<RequiredPaper> papers;
  final AdminInfo adminInfo;

  factory DocumentCategory.fromJson(Map<String, dynamic> j) => DocumentCategory(
        id: j['id'] as int,
        name: j['name'] as String,
        icon: j['icon'] as String,
        description: j['description'] as String,
        intro: j['intro'] as String,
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
