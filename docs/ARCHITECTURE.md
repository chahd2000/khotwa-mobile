# Architecture de Khotwa mobile

## Couches

```
Écrans (lib/features/*)  ──lisent──▶  AppState (Provider)  ◀──  LocaleController (langue)
                                           │
              ┌────────────────────────────┼─────────────────────────────┐
              ▼                            ▼                             ▼
   AuthBackend                      Services (Dart pur)           Services « en ligne »
   Supabase | Local                 règles métier, testés         RiasecService, ChatService,
   (comptes, code e-mail)           (FG, chances, coffre…)        ResourceService
              │                            │                             │
              ▼                            ▼                             ▼
   Supabase Auth               Catalog (contenu)              Edge Functions (notre code)
   + tables profiles/user_kv   ← RemoteCatalog (base)         riasec-score · khotwa-chat
                               ← copie locale / assets/data
```

- **Services** : du Dart pur, testable sans téléphone. Toutes les règles métier sont là.
- **Catalog** : le contenu (actualités, articles, spécialités, scores, documents). Il est lu en direct dans les tables Supabase par `RemoteCatalog`, gardé en copie sur le téléphone, et `assets/data` sert de secours sans Internet.
- **LocalDatabase** : données de l'étudiant (lectures, cases cochées, vœux, favoris, récompenses). En ligne, elles sont enregistrées dans la table `user_kv` (une ligne par clé, visible seulement par l'étudiant).
- **Fonctions serveur** (`supabase/functions/`) : le calcul du test RIASEC et le chatbot. C'est le back-end codé par l'équipe.
- **AppConfig** : tous les seuils et délais au même endroit (code e-mail, probabilités, bonus de 7 %, points).

## Correspondance avec le diagramme de classes

| Paquet UML | Classe UML | Fichier |
|---|---|---|
| Authentification | Student, PendingRegistration, VerificationCode, Session | `lib/models/auth_models.dart` |
| | CodePurpose, StudyStatus | `lib/models/enums.dart` |
| | AuthService | `lib/services/auth_service.dart` |
| | VerificationService | `lib/services/verification_service.dart` |
| | EmailService, SmtpEmailService (+ DevInboxEmailService pour le mode simulé) | `lib/services/email_service.dart` |
| | Back-end réel : Supabase Auth (comptes, code e-mail), tables `profiles` et `user_kv` | `lib/services/supabase_backend.dart`, `supabase/migrations/20261209000000_profils_etudiants.sql` |
| Profil académique | AcademicProfile, BacProfile, PrepaProfile, LicenceProfile, SubjectGrade | `lib/models/academic_profile.dart` |
| | BacSection, PrepaTrack | `lib/models/enums.dart` |
| | FGCalculator | `lib/services/fg_calculator.dart` |
| Test | OrientationTest, Question, AnswerOption, OptionWeight, TestAttempt, Answer, DomainResult | `lib/models/orientation.dart` |
| | Domain | `lib/models/reference.dart` |
| | OrientationService | `lib/services/orientation_service.dart` |
| Spécialités | Specialty, Institution, AdmissionCriterion, BacCriterion, PrepaCriterion, SpecialtyFilter, SpecialtyMatch | `lib/models/specialty.dart` |
| | AdmissionChance | `lib/models/enums.dart` |
| | AdmissionEstimator, BacAdmissionEstimator, PrepaAdmissionEstimator | `lib/services/admission_estimator.dart` |
| | SpecialtySearchService | `lib/services/specialty_search_service.dart` |
| Contenu | NewsItem, Article, ArticleCategory, ArticleSection, WeeklyTip, Notification (→ `AppNotification`) | `lib/models/content.dart` |
| | ArticleRead | `LocalDatabase.articleReads` (article → date de lecture) |
| | ContentService, NotificationService | `lib/services/content_service.dart`, `notification_service.dart` |
| Documents | DocumentCategory, RequiredPaper, AdminInfo, VaultProgress | `lib/models/documents.dart` |
| | ChecklistProgress | `LocalDatabase.checkedPapers` (pièce → date où elle a été cochée) |
| | DocumentVaultService | `lib/services/document_vault_service.dart` |
| Profil | UserSettings, HelpEntry, ProfileSummary | `lib/models/profile.dart` |
| | ProfileService | `lib/services/profile_service.dart` |

`Notification` est renommée `AppNotification`, parce que Flutter a déjà une classe `Notification`.

Les diagrammes de classes d'origine sont dans [docs/uml/](uml/).

## Séquences

| Séquence UML | Où elle est codée |
|---|---|
| Inscription avec code (1/3 → 3/3) | `SignUpScreen` → `AuthService.requestSignUp` → `VerifyCodeScreen` → `AuthService.verifyCode` |
| Connexion | `LoginScreen` → `signIn` (e-mail + mot de passe, sans code) |
| Mot de passe oublié | `ForgotPasswordScreen` → `requestPasswordReset` → `resetPassword(code, nouveau mot de passe)` |
| Contenu en direct | `AppState.reloadContent` → `RemoteCatalog.fetch` (tables de `supabase/migrations/20261219161022_contenu.sql`) |
| Accueil et notifications | `HomeScreen`, `PageHeader` (pastille), `showNotificationsSheet` (tout marquer lu) |
| Actualités | `NewsScreen` (`getNews` : urgentes d'abord) → `NewsDetailScreen` (source) |
| Conseils, marquer comme lu | `TipsScreen` → `ArticleScreen` → `ContentService.markAsRead` (une seule fois, + points) |
| Test et spécialités | `openOrientation` → `TestScreen` → `ResultsScreen` → `SpecialtiesScreen` |
| Coffre de documents | `VaultScreen` → `ChecklistScreen` → `DocumentVaultService.toggleItem` |
| Test RIASEC | `RiasecCard` → `RiasecScreen` → `RiasecService.submit` → fonction serveur `riasec-score` → table `riasec_attempts` |
| Chatbot | `ChatScreen` → `ChatService.send` → fonction serveur `khotwa-chat` (nlp.ts → orientation.ts → texts.ts) → table `chat_messages` |
| Spécialités et ressources | Accueil → `SpecialtiesScreen` (recherche, filtres) · `ResourcesScreen` (table `resources`) |
| Rappels des dates limites | `NewsDetailScreen` (sauvegarde) → `AppState.syncReminders` → `DeadlineReminders` → `PhoneNotifications` |
| Points et badges | `AppState.checkRewards` → `RewardService.award` (une fois par action) → `PointsScreen` |
| Profil et déconnexion | `ProfileScreen` → `showConfirmSheet` → `AuthService.logout` (session invalidée, rappels effacés) |

## Règles du code e-mail

| Règle | Valeur | Où |
|---|---|---|
| Longueur | 6 chiffres | `AppConfig.codeLength` |
| Validité | 5 min | `AppConfig.codeValidity` |
| Essais | 3 | `AppConfig.codeMaxAttempts` |
| Renvoi | après 60 s | `AppConfig.resendDelay` |
| Stockage | SHA-256 (e-mail + usage + code), jamais en clair | `VerificationService.hashCode6` |
| Usage unique | code marqué `consumed` | `VerificationService.verify` |
| Inscription en attente | 30 min | `AppConfig.pendingValidity` |

## Ergonomie

| Critère de Bastien et Scapin | Dans l'app |
|---|---|
| Guidage | Onglet actif mis en évidence, titre et sous-titre sur chaque écran, indicateur « الخطوة 1 من 3 » à l'inscription, « سؤال 3 من 20 » dans le test |
| Charge de travail | 5 onglets, tout contenu à 2 touches au plus, FG calculé en direct, code validé dès le 6e chiffre |
| Contrôle explicite | « Marquer comme lu » manuel, cases cochées une par une, feuille de confirmation pour la déconnexion et la suppression |
| Adaptabilité | Accueil, test et spécialités selon le statut ; nom et e-mail venant du compte |
| Gestion des erreurs | Message sous chaque champ, champ en rouge, afficher / masquer le mot de passe, essais restants, compte à rebours du renvoi |
| Homogénéité | Mêmes cartes, pastilles, en-têtes et bouton retour partout |
| Signifiance des codes | Rouge = urgent ou destructif, vert = fait, pastille seulement s'il y a du non lu |
| Compatibilité | Arabe tunisien en RTL, termes administratifs français (CIN, OOUS, Bourse) |
