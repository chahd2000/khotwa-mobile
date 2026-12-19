import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/config/backend_config.dart';
import '../data/catalog.dart';
import '../data/key_value_store.dart';
import '../data/local_database.dart';
import '../data/remote_catalog.dart';
import '../models/auth_models.dart';
import '../services/admission_estimator.dart';
import '../services/auth_backend.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../services/deadline_reminders.dart';
import '../services/phone_notifications.dart';
import '../services/resource_service.dart';
import '../services/reward_service.dart';
import '../services/content_service.dart';
import '../services/document_vault_service.dart';
import '../services/email_service.dart';
import '../services/fg_calculator.dart';
import '../services/notification_service.dart';
import '../services/orientation_service.dart';
import '../services/profile_service.dart';
import '../services/riasec_service.dart';
import '../services/specialty_search_service.dart';
import '../services/supabase_backend.dart';
import '../services/verification_service.dart';

/// D'où vient le contenu affiché (actualités, scores, documents…).
enum ContentSource {
  /// Lu à l'instant dans la base Supabase.
  live,

  /// Dernière copie téléchargée, gardée sur le téléphone (pas d'Internet).
  cache,

  /// Copie de secours livrée avec l'app (mode local, ou jamais connecté).
  bundled,
}

/// État global : back-end, contenu, services et étudiant connecté.
///
/// Les écrans lisent cet objet avec Provider et appellent [refresh] après
/// une modification pour que tout se redessine.
class AppState extends ChangeNotifier {
  AppState._({
    required this.db,
    required this.backend,
    required this.bundled,
    this.remote,
    this.riasec,
    this.chat,
    this.resources,
    this.devInbox,
    this.cloudStore,
  });

  final LocalDatabase db;

  /// Supabase (en ligne) ou local (tests, démo hors connexion).
  final AuthBackend backend;

  /// Copie de secours du contenu, livrée dans l'APK.
  final Catalog bundled;

  /// Lecture du contenu dans Supabase (null en mode local).
  final RemoteCatalog? remote;

  /// Test RIASEC, calculé par la fonction serveur (null en mode local).
  final RiasecService? riasec;

  /// Chatbot, servi par la fonction serveur khotwa-chat (null en mode local).
  final ChatService? chat;

  /// Sites officiels et guides PDF, lus en direct (null en mode local).
  final ResourceService? resources;

  // Le contenu et les services qui en dépendent : remplacés à chaque
  // rechargement depuis la base (voir [reloadContent]).
  late Catalog catalog;
  late ContentService content;
  late NotificationService notifications;
  late DocumentVaultService vault;
  late ProfileService profiles;
  late SpecialtySearchService search;
  ContentSource contentSource = ContentSource.bundled;
  final FGCalculator fg = const FGCalculator();
  final OrientationService orientation = const OrientationService();

  /// Boîte de réception de démonstration (mode local seulement).
  final DevInboxEmailService? devInbox;

  /// Données de l'étudiant dans Supabase (mode en ligne seulement).
  final SupabaseKvStore? cloudStore;

  Student? student;

  /// Rappels des dates limites dans la barre du téléphone (null dans les tests).
  DeadlineReminders? reminders;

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
      final state = await _build(
        bundled: catalog,
        db: db,
        backend: cloud,
        cloudStore: kv,
        remote: RemoteCatalog(client),
        riasec: RiasecService(client),
        chat: ChatService(client),
        resources: ResourceService(client),
        store: store,
      );
      state.reminders = DeadlineReminders(PhoneNotifications());
      await state.reloadContent(notify: false);
      return state;
    }
    final state = await local(catalog: catalog, store: store);
    state.reminders = DeadlineReminders(PhoneNotifications());
    return state;
  }

  /// Reprogramme les rappels des actualités sauvegardées (dates limites à venir).
  Future<void> syncReminders(String lang) async {
    final r = reminders;
    final s = student;
    if (r == null || s == null) return;
    try {
      final ids = await content.favorites(s);
      await r.sync(content.news.where((n) => ids.contains(n.id)), lang);
    } catch (e) {
      debugPrint('Rappels non programmés : $e');
    }
  }

  /// Back-end local : tout reste sur le téléphone, le code s'affiche à l'écran.
  static Future<AppState> local({required Catalog catalog, required KeyValueStore store, EmailService? email}) {
    final db = LocalDatabase(store);
    final mail = email ?? DevInboxEmailService();
    final auth = AuthService(db: db, verification: VerificationService(db: db, email: mail));
    return _build(
      bundled: catalog,
      db: db,
      backend: LocalAuthBackend(auth: auth, db: db),
      devInbox: mail is DevInboxEmailService ? mail : null,
      store: store,
    );
  }

  static Future<AppState> _build({
    required Catalog bundled,
    required LocalDatabase db,
    required AuthBackend backend,
    required KeyValueStore store,
    RemoteCatalog? remote,
    RiasecService? riasec,
    ChatService? chat,
    ResourceService? resources,
    DevInboxEmailService? devInbox,
    SupabaseKvStore? cloudStore,
  }) async {
    final state = AppState._(
      db: db,
      backend: backend,
      bundled: bundled,
      remote: remote,
      riasec: riasec,
      chat: chat,
      resources: resources,
      devInbox: devInbox,
      cloudStore: cloudStore,
    );
    state._store = store;
    state._use(bundled);
    state.student = await backend.restore();
    return state;
  }

  late KeyValueStore _store;

  /// Points et badges.
  late RewardService rewards;

  /// Donne les points des actions déjà faites (une seule fois chacune) :
  /// test RIASEC, dossiers de papiers complets, actualité sauvegardée,
  /// question à l'assistant. Renvoie les récompenses nouvellement gagnées.
  Future<List<String>> checkRewards() async {
    final s = student;
    if (s == null) return const [];
    final got = <String>[];
    Future<void> give(String key, int points, bool done) async {
      if (done && await rewards.award(s, key, points)) got.add(key);
    }

    try {
      final checked = await vault.checkedPapers(s);
      for (final c in vault.getCategories()) {
        await give('dossier_${c.id}', RewardService.dossierPoints, vault.categoryProgress(c, checked).complete);
      }
      await give('news_saved', RewardService.newsSavedPoints, (await content.favorites(s)).isNotEmpty);
      final r = riasec;
      if (r != null) await give('riasec', RewardService.riasecPoints, await r.latest() != null);
      final c = chat;
      if (c != null) await give('chat', RewardService.chatPoints, (await c.history()).any((m) => m.fromUser));
    } catch (e) {
      debugPrint('Récompenses non vérifiées : $e');
    }
    if (got.isNotEmpty) refresh();
    return got;
  }
  static const _cacheKey = 'kh_content_cache';

  /// Branche un nouveau contenu : les services sont recréés avec lui.
  void _use(Catalog c) {
    catalog = c;
    content = ContentService(db: db, news: c.news, articles: c.articles);
    vault = DocumentVaultService(db: db, categories: c.documents);
    notifications = NotificationService(db: db, content: content);
    rewards = RewardService(db: db);
    profiles = ProfileService(db: db, content: content, vault: vault, help: c.help);
    search = SpecialtySearchService(
      specialties: c.specialties,
      bacEstimator: BacAdmissionEstimator(sections: c.sections, regions: c.regions),
      prepaEstimator: PrepaAdmissionEstimator(),
    );
  }

  /// Relit le contenu dans la base Supabase.
  ///
  /// 1. Base joignable : on l'affiche et on en garde une copie sur le téléphone.
  /// 2. Pas d'Internet : on reprend la dernière copie.
  /// 3. Jamais connecté : on garde la copie livrée avec l'app.
  /// Renvoie vrai si le contenu vient bien d'être lu en direct.
  Future<bool> reloadContent({bool notify = true}) async {
    final remote = this.remote;
    if (remote == null) return false;
    try {
      final fresh = await remote.fetch().timeout(const Duration(seconds: 12));
      // Base pas encore remplie (seed.sql pas lancé) : on garde l'ancien contenu.
      final specs = fresh['specialties'] as Map;
      if ((specs['bac'] as List).isEmpty && (fresh['news'] as List).isEmpty) {
        throw StateError('base de contenu vide');
      }
      _use(Catalog.fromContent(fresh));
      contentSource = ContentSource.live;
      await _store.writeJson(_cacheKey, fresh);
      return true;
    } catch (e) {
      debugPrint('Contenu Supabase indisponible : $e');
      if (contentSource != ContentSource.live) {
        try {
          final cached = await _store.readJson(_cacheKey);
          if (cached is Map) {
            _use(Catalog.fromContent(Map<String, dynamic>.from(cached)));
            contentSource = ContentSource.cache;
          }
        } catch (_) {
          // Copie abîmée : on garde le contenu actuel.
        }
      }
      return false;
    } finally {
      if (notify) refresh();
    }
  }

  /// Appelé après la validation du code.
  void signIn(Student s) {
    student = s;
    refresh();
  }

  Future<void> logout() async {
    await reminders?.clear().catchError((_) {});
    await backend.logout();
    cloudStore?.clearCache();
    student = null;
    refresh();
  }

  Future<void> deleteAccount() async {
    await reminders?.clear().catchError((_) {});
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
