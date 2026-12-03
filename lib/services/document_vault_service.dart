import '../core/config/app_config.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../models/documents.dart';

/// Coffre de documents (UML : DocumentVaultService).
class DocumentVaultService {
  DocumentVaultService({required this.db, required this.categories, Clock? clock})
      : clock = clock ?? systemClock;

  final LocalDatabase db;
  final List<DocumentCategory> categories;
  final Clock clock;

  List<DocumentCategory> getCategories() => categories;

  DocumentCategory getCategory(int id) => categories.firstWhere((c) => c.id == id);

  /// Identifiants des pièces cochées par l'étudiant.
  Future<Set<int>> checkedPapers(Student student) async =>
      (await db.checkedPapers(student.id)).keys.toSet();

  Future<void> toggleItem(Student student, RequiredPaper paper, bool checked) async {
    final map = await db.checkedPapers(student.id);
    if (checked) {
      map.putIfAbsent(paper.id, clock);
    } else {
      map.remove(paper.id);
    }
    await db.saveCheckedPapers(student.id, map);
  }

  VaultProgress categoryProgress(DocumentCategory c, Set<int> checked) => VaultProgress(
        done: c.papers.where((p) => checked.contains(p.id)).length,
        total: c.papers.length,
      );

  VaultProgress overallProgress(Set<int> checked) {
    var done = 0;
    var total = 0;
    for (final c in categories) {
      final p = categoryProgress(c, checked);
      done += p.done;
      total += p.total;
    }
    return VaultProgress(done: done, total: total);
  }

  Future<VaultProgress> getOverallProgress(Student student) async =>
      overallProgress(await checkedPapers(student));

  Future<VaultProgress> getCategoryProgress(Student student, DocumentCategory c) async =>
      categoryProgress(c, await checkedPapers(student));
}
