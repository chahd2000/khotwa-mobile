import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/key_value_store.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../services/admission_estimator.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../services/document_vault_service.dart';
import '../services/email_service.dart';
import '../services/fg_calculator.dart';
import '../services/notification_service.dart';
import '../services/orientation_service.dart';
import '../services/profile_service.dart';
import '../services/specialty_search_service.dart';
import '../services/verification_service.dart';

/// État global : services, session et étudiant connecté.
///
/// Les écrans lisent cet objet avec Provider et appellent [refresh] après
/// une modification pour que tout se redessine.
class AppState extends ChangeNotifier {
  AppState._({
    required this.catalog,
    required this.db,
    required this.emailService,
    required this.auth,
    required this.content,
    required this.notifications,
    required this.vault,
    required this.profiles,
    required this.search,
  });

  final Catalog catalog;
  final LocalDatabase db;
  final EmailService emailService;
  final AuthService auth;
  final ContentService content;
  final NotificationService notifications;
  final DocumentVaultService vault;
  final ProfileService profiles;
  final SpecialtySearchService search;
  final FGCalculator fg = const FGCalculator();
  final OrientationService orientation = const OrientationService();

  Session? session;
  Student? student;

  /// Incrémenté à chaque changement : les FutureBuilder s'en servent
  /// comme clé pour recharger leurs données.
  int version = 0;

  bool get isLoggedIn => session != null && student != null;

  /// Le mode simulé expose la boîte de réception de démonstration.
  DevInboxEmailService? get devInbox =>
      emailService is DevInboxEmailService ? emailService as DevInboxEmailService : null;

  static Future<AppState> create({
    required Catalog catalog,
    required KeyValueStore store,
    EmailService? emailService,
  }) async {
    final db = LocalDatabase(store);
    final mail = emailService ?? DevInboxEmailService();
    final verification = VerificationService(db: db, email: mail);
    final content = ContentService(db: db, news: catalog.news, articles: catalog.articles);
    final vault = DocumentVaultService(db: db, categories: catalog.documents);
    final state = AppState._(
      catalog: catalog,
      db: db,
      emailService: mail,
      auth: AuthService(db: db, verification: verification),
      content: content,
      notifications: NotificationService(db: db, content: content),
      vault: vault,
      profiles: ProfileService(db: db, content: content, vault: vault, help: catalog.help),
      search: SpecialtySearchService(
        specialties: catalog.specialties,
        bacEstimator: BacAdmissionEstimator(sections: catalog.sections, regions: catalog.regions),
        prepaEstimator: PrepaAdmissionEstimator(),
      ),
    );
    await state._restore();
    return state;
  }

  Future<void> _restore() async {
    final s = await auth.restoreSession();
    if (s == null) return;
    final st = await db.studentById(s.studentId);
    if (st == null) {
      await db.setCurrentSessionToken(null);
      return;
    }
    session = s;
    student = st;
  }

  /// Appelé après la validation du code.
  Future<void> signIn(Session s) async {
    session = s;
    student = await db.studentById(s.studentId);
    refresh();
  }

  Future<void> logout() async {
    final s = session;
    if (s != null) await auth.logout(s);
    session = null;
    student = null;
    refresh();
  }

  Future<void> deleteAccount() async {
    final s = session;
    if (s != null) await auth.deleteAccount(s);
    session = null;
    student = null;
    refresh();
  }

  void refresh() {
    version++;
    notifyListeners();
  }
}
