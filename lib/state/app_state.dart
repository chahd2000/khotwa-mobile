import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/config/backend_config.dart';
import '../data/catalog.dart';
import '../data/key_value_store.dart';
import '../data/local_database.dart';
import '../models/auth_models.dart';
import '../services/admission_estimator.dart';
import '../services/auth_backend.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../services/document_vault_service.dart';
import '../services/email_service.dart';
import '../services/fg_calculator.dart';
import '../services/notification_service.dart';
import '../services/orientation_service.dart';
import '../services/profile_service.dart';
import '../services/specialty_search_service.dart';
import '../services/supabase_backend.dart';
import '../services/verification_service.dart';

/// État global : back-end, services et étudiant connecté.
///
/// Les écrans lisent cet objet avec Provider et appellent [refresh] après
/// une modification pour que tout se redessine.
class AppState extends ChangeNotifier {
  AppState._({
    required this.catalog,
    required this.db,
    required this.backend,
    required this.content,
    required this.notifications,
    required this.vault,
    required this.profiles,
    required this.search,
    this.devInbox,
    this.cloudStore,
  });

  final Catalog catalog;
  final LocalDatabase db;

  /// Supabase (en ligne) ou local (tests, démo hors connexion).
  final AuthBackend backend;
  final ContentService content;
  final NotificationService notifications;
  final DocumentVaultService vault;
  final ProfileService profiles;
  final SpecialtySearchService search;
  final FGCalculator fg = const FGCalculator();
  final OrientationService orientation = const OrientationService();

  /// Boîte de réception de démonstration (mode local seulement).
  final DevInboxEmailService? devInbox;

  /// Données de l'étudiant dans Supabase (mode en ligne seulement).
  final SupabaseKvStore? cloudStore;

  Student? student;

  /// Incrémenté à chaque changement : les FutureBuilder s'en servent
  /// comme clé pour recharger leurs données.
  int version = 0;

  bool get isLoggedIn => student != null;

  bool get isCloud => backend.isCloud;

  static Future<AppState> create({required Catalog catalog, required KeyValueStore store}) async {
    if (BackendConfig.isCloud) {
      await sb.Supabase.initialize(url: BackendConfig.supabaseUrl, anonKey: BackendConfig.supabaseAnonKey);
      final client = sb.Supabase.instance.client;
      final cloud = SupabaseAuthBackend(client);
      final kv = SupabaseKvStore(client);
      final db = LocalDatabase(store, userStore: kv, onSaveStudent: cloud.saveProfile);
      return _build(catalog: catalog, db: db, backend: cloud, cloudStore: kv);
    }
    return local(catalog: catalog, store: store);
  }

  /// Back-end local : tout reste sur le téléphone, le code s'affiche à l'écran.
  static Future<AppState> local({required Catalog catalog, required KeyValueStore store, EmailService? email}) {
    final db = LocalDatabase(store);
    final mail = email ?? DevInboxEmailService();
    final auth = AuthService(db: db, verification: VerificationService(db: db, email: mail));
    return _build(
      catalog: catalog,
      db: db,
      backend: LocalAuthBackend(auth: auth, db: db),
      devInbox: mail is DevInboxEmailService ? mail : null,
    );
  }

  static Future<AppState> _build({
    required Catalog catalog,
    required LocalDatabase db,
    required AuthBackend backend,
    DevInboxEmailService? devInbox,
    SupabaseKvStore? cloudStore,
  }) async {
    final content = ContentService(db: db, news: catalog.news, articles: catalog.articles);
    final vault = DocumentVaultService(db: db, categories: catalog.documents);
    final state = AppState._(
      catalog: catalog,
      db: db,
      backend: backend,
      content: content,
      notifications: NotificationService(db: db, content: content),
      vault: vault,
      profiles: ProfileService(db: db, content: content, vault: vault, help: catalog.help),
      search: SpecialtySearchService(
        specialties: catalog.specialties,
        bacEstimator: BacAdmissionEstimator(sections: catalog.sections, regions: catalog.regions),
        prepaEstimator: PrepaAdmissionEstimator(),
      ),
      devInbox: devInbox,
      cloudStore: cloudStore,
    );
    state.student = await backend.restore();
    return state;
  }

  /// Appelé après la validation du code.
  void signIn(Student s) {
    student = s;
    refresh();
  }

  Future<void> logout() async {
    await backend.logout();
    cloudStore?.clearCache();
    student = null;
    refresh();
  }

  Future<void> deleteAccount() async {
    await backend.deleteAccount();
    cloudStore?.clearCache();
    student = null;
    refresh();
  }

  void refresh() {
    version++;
    notifyListeners();
  }
}
