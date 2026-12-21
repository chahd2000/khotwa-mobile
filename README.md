<p align="center"><img src="assets/images/logo_full.png" height="140" alt="Khotwa"></p>

<h1 align="center">Khotwa · خطوة</h1>

<p align="center">
  <b>L'application qui accompagne les bacheliers et les élèves de prépa tunisiens :<br>
  orientation, papiers administratifs, actualités et conseils, au même endroit.</b>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.38%2B-02569B?logo=flutter">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.10%2B-0175C2?logo=dart">
  <img alt="Android" src="https://img.shields.io/badge/plateforme-Android-3DDC84?logo=android">
  <img alt="Langues" src="https://img.shields.io/badge/langues-FR%20·%20arabe%20tunisien-1D3557">
  <img alt="Supabase" src="https://img.shields.io/badge/back--end-Supabase-3ECF8E?logo=supabase">
</p>

> Projet du module **Développement Mobile** · SUP'COM · encadré par **Dr. Maroua Nouioua** · année 2026/2027

---

## Sommaire

- [Le projet](#le-projet)
- [Fonctionnalités](#fonctionnalités)
- [Architecture](#architecture)
- [Structure du dépôt](#structure-du-dépôt)
- [Essayer l'application (APK)](#essayer-lapplication-apk)
- [Installer et exécuter le frontend](#installer-et-exécuter-le-frontend)
- [Installer et exécuter le backend](#installer-et-exécuter-le-backend)
- [Tests et qualité](#tests-et-qualité)
- [Sécurité](#sécurité)
- [Documentation](#documentation)
- [Équipe](#équipe)

---

## Le projet

Après le Bac ou la prépa, un étudiant tunisien doit prendre des décisions importantes avec des informations éparpillées : quelles spécialités sont accessibles avec son score, quels papiers préparer pour la bourse ou le foyer, quelles dates limites ne pas rater.

**Khotwa** (« un pas » en arabe) rassemble tout cela dans une seule application :

- elle **estime les chances d'admission** de l'étudiant pour chaque spécialité, à partir de ses notes ou de son rang et des scores officiels des derniers admis ;
- elle l'aide à **se connaître** avec le test d'orientation RIASEC ;
- elle **liste les papiers** de chaque démarche et suit leur préparation ;
- elle **rappelle les dates limites** par des notifications sur le téléphone ;
- elle répond à ses questions avec un **assistant** (chatbot).

Le contenu (actualités, scores, démarches, conseils) vit dans une **base de données en ligne** : l'équipe le met à jour sans republier l'application. Toutes les informations viennent de sources officielles, listées dans [docs/SOURCES.md](docs/SOURCES.md).

L'interface est en **français** et en **arabe tunisien** (de droite à gauche).

## Fonctionnalités

| Module | Ce que fait l'application |
|---|---|
| **Compte** | Inscription avec un **code à 6 chiffres envoyé par e-mail** (une seule fois). Connexion par e-mail et mot de passe. Mot de passe oublié. Suppression du compte. |
| **Profil scolaire** | Bachelier : section et notes, **FG calculé automatiquement**, région. Prépa : filière (MP, PC, PT…) et rang. |
| **Accueil** | Carte du test RIASEC, raccourcis (Spécialités, Ressources, Documents avec progression), dernière actualité, conseil de la semaine, notifications. |
| **Test RIASEC** | 18 affirmations, une version Bac et une version prépa. Résultat : code à 3 lettres expliqué, points forts, domaines conseillés avec « pourquoi », spécialités en Tunisie. Calcul fait par le serveur. |
| **Spécialités** | Toutes les spécialités du niveau de l'étudiant, avec recherche, filtres (domaine, région, ville, chance) et estimation **Sûr · Probable · Incertain · Peu probable**. Liste ordonnée de vœux. |
| **Actualités** | Concours et dates limites, urgentes d'abord, filtres (le filtre « Mon niveau » ne propose que les catégories qui ont des actualités pour ton niveau), source officielle. Une actualité sauvegardée déclenche un **rappel la veille et le jour même**, dans la barre de notifications du téléphone. |
| **Conseils** | Des conseils **propres à chaque niveau** (Bac, prépa, licence) : vraies vidéos YouTube, témoignages réels avec leur source, petits tests d'auto-évaluation, outils interactifs (minuteur Pomodoro, respiration guidée, calculateur de budget), numéros d'aide officiels, liens officiels. Statut lu ou non lu. |
| **Documents** | CIN, passeport, CTI, bourse, foyer, carnet blanc : pièces à cocher, progression, où aller, coût, lien officiel. |
| **Ressources** | Sites officiels et guides PDF (orientation, concours d'ingénieurs). |
| **Assistant** | Chatbot en français et en tunisien : papiers, dernier score ou rang d'une école, chances de l'étudiant, liste des spécialités d'une école, actualités, sites, résultat RIASEC, et conseils de vie étudiante (réviser, stress, sommeil, budget, CV…) tirés des conseils du niveau de l'étudiant, avec leurs vidéos. Il répond aussi à « salut », « merci » et « tu fais quoi ? ». Il tolère les fautes de frappe et se souvient de la question précédente. Il explique aussi les domaines d'études (description, métiers, spécialités) et les matières et coefficients de chaque section du Bac. Il a aussi sa propre base de connaissances (plus de 60 questions-réponses en français et en tunisien : diplômes, Bac, orientation, prépa et concours, licence, matières, métiers, choisir sa voie) et, quand rien ne correspond exactement, il propose les questions les plus proches en boutons. Tout vient des données de Khotwa : aucune IA ni service extérieur. |
| **Points et badges** | Points pour les actions utiles (lire un conseil, faire le test, compléter un dossier…), 5 badges de Débutant à Champion Khotwa. |
| **Hors connexion** | Le contenu est gardé sur le téléphone ; les rappels marchent sans Internet. |

## Architecture

```mermaid
flowchart LR
  subgraph Téléphone
    APP["Application Flutter<br/>(écrans, logique métier,<br/>rappels locaux)"]
  end
  subgraph Supabase["Supabase (Francfort)"]
    AUTH["Auth<br/>comptes, codes e-mail"]
    DB[("PostgreSQL<br/>23 tables + RLS")]
    ST["Storage<br/>guides PDF"]
    FN["Edge Functions (notre code)<br/>riasec-score · khotwa-chat"]
  end
  GMAIL["Gmail de l'équipe<br/>(SMTP)"]
  APP -- "inscription, connexion" --> AUTH
  AUTH -- "envoie le code" --> GMAIL
  APP -- "lit le contenu,<br/>enregistre ses données" --> DB
  APP -- "test, chat" --> FN
  FN --> DB
  APP -- "ouvre les PDF" --> ST
```

| Couche | Technologie | Rôle |
|---|---|---|
| **Frontend** | Flutter 3 / Dart, Provider, Material 3 | Écrans, calculs (FG, chances), recherche, coffre de documents, rappels locaux (`flutter_local_notifications`) |
| **Backend : services** | Supabase Auth, API REST automatique, Storage | Comptes et e-mails, lecture et écriture des tables, fichiers PDF |
| **Backend : notre code** | SQL (schéma, règles RLS), TypeScript (Deno) | 23 tables sécurisées ; fonction `riasec-score` (calcul du test) ; fonction `khotwa-chat` (chatbot) |
| **CI/CD** | GitHub Actions | À chaque envoi sur `main` : analyse, tests, puis fabrication et publication de l'APK |

Plus de détails : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) (couches, correspondance avec le diagramme UML, séquences).

## Structure du dépôt

```
khotwa-mobile/
├── lib/                          # Application Flutter (frontend)
│   ├── main.dart                 #   point d'entrée
│   ├── core/                     #   configuration, thème, widgets communs, liens
│   ├── data/                     #   accès aux données : catalogue, base locale, lecture Supabase
│   ├── features/                 #   écrans, un dossier par module
│   │   ├── auth/                 #     inscription, code, connexion, mot de passe oublié
│   │   ├── home/  news/  tips/   #     accueil, actualités, conseils
│   │   ├── orientation/          #     test RIASEC, spécialités, vœux
│   │   ├── documents/            #     coffre de documents
│   │   ├── resources/            #     sites et guides officiels
│   │   ├── chat/                 #     assistant
│   │   ├── profile/              #     profil, points et badges, aide
│   │   └── shell/                #     barre d'onglets, en-tête, notifications
│   ├── l10n/                     #   textes en français et en arabe tunisien
│   ├── models/                   #   classes métier (suivent le diagramme UML)
│   ├── services/                 #   logique métier en Dart pur (testée)
│   └── state/                    #   état de l'application (Provider)
├── assets/                       # Logo, polices (Tajawal), contenu de secours (data/*.json)
├── supabase/                     # Backend
│   ├── migrations/               #   schéma SQL et règles de sécurité, dans l'ordre d'installation
│   ├── seed.sql                  #   contenu initial des tables
│   ├── functions/
│   │   ├── riasec-score/         #   fonction serveur : calcul du test RIASEC
│   │   └── khotwa-chat/          #   fonction serveur : chatbot (nlp, orientation, texts, index)
│   └── config.toml               #   configuration de la CLI Supabase
├── test/                         # Tests automatiques (flutter test)
├── tool/                         # Scripts : préparation Android, génération du contenu
├── docs/                         # Documentation : backend, architecture, sources, diagrammes UML
├── .github/workflows/flutter.yml # CI : analyse, tests, APK
├── env.example.json              # Modèle du fichier des clés (env.json, jamais sur GitHub)
├── flutter_launcher_icons.yaml   # Icône de l'application
└── pubspec.yaml                  # Dépendances Flutter
```

## Essayer l'application (APK)

Pas besoin de rien installer : depuis un téléphone Android, connecté au compte GitHub qui a accès au dépôt, télécharger

**https://github.com/chahd2000/khotwa-mobile/releases/latest/download/Khotwa.apk**

puis l'ouvrir. La première fois, Android demande d'autoriser l'installation depuis cette source. Cet APK est reconstruit automatiquement à chaque envoi sur `main`, et il est déjà branché sur notre backend.

## Installer et exécuter le frontend

### Prérequis

| Outil | Version | Vérifier avec |
|---|---|---|
| [Flutter](https://docs.flutter.dev/get-started/install) | 3.38 ou plus (Dart 3.10+) | `flutter --version` |
| Android Studio (SDK Android) et un émulateur, ou un téléphone Android en mode débogage USB | Android 7.0 ou plus | `flutter doctor` |
| Python | 3.8 ou plus | `python3 --version` (Windows : `python --version`) |
| Git | récent | `git --version` |

`flutter doctor` doit afficher une coche verte pour *Flutter* et *Android toolchain*.

### 1. Récupérer le code

```bash
git clone https://github.com/chahd2000/khotwa-mobile.git
cd khotwa-mobile
```

### 2. Préparer Android (une seule fois)

Le dossier `android/` n'est pas dans le dépôt : Flutter le génère. Un script fait tout en une commande (création du dossier, paquets, logo comme icône, autorisations Internet et notifications, réglages Gradle) :

```bash
python3 tool/setup_android.py      # Windows : python tool\setup_android.py
```

### 3. Donner les clés du backend

Copier `env.example.json` en **`env.json`** et y mettre l'adresse et la clé publique du projet Supabase (voir [Installer et exécuter le backend](#installer-et-exécuter-le-backend), étape 6). Les membres de l'équipe peuvent demander ces deux valeurs à la coordinatrice.

```json
{
  "SUPABASE_URL": "https://<reference>.supabase.co",
  "SUPABASE_ANON_KEY": "sb_publishable_…"
}
```

`env.json` est ignoré par Git : il ne part jamais sur GitHub.

### 4. Lancer l'application

Démarrer un émulateur (Android Studio → Device Manager) ou brancher un téléphone, puis :

```bash
flutter devices                               # l'appareil doit apparaître
flutter run --dart-define-from-file=env.json
```

Dans **VS Code**, le menu *Run and Debug* propose directement **« Khotwa (Supabase) »**.

**Mode local (sans backend).** Lancée sans clés (`flutter run`, ou « Khotwa (mode local, sans Internet) » dans VS Code), l'application fonctionne entièrement sur le téléphone : comptes locaux, code affiché dans un encadré jaune, contenu de secours de `assets/data/`. Ce mode sert aux tests et aux démonstrations sans Internet. Le test RIASEC, l'assistant et la page Ressources demandent le backend.

### 5. Fabriquer un APK

```bash
flutter build apk --release --dart-define-from-file=env.json
# résultat : build/app/outputs/flutter-apk/app-release.apk
```

## Installer et exécuter le backend

Le backend est hébergé sur **Supabase** (gratuit). Tout ce qu'il faut est dans [`supabase/`](supabase). Le guide complet, avec tous les réglages, les contrôles et les problèmes fréquents, est dans **[docs/BACKEND.md](docs/BACKEND.md)**. En résumé :

**Prérequis :** un compte Supabase (connexion avec GitHub), un Gmail d'équipe pour envoyer les e-mails, et Node.js 18+ pour déployer les fonctions.

1. **Créer le projet** sur [supabase.com](https://supabase.com) : *New project*, région Europe (Frankfurt). Noter la référence du projet (`https://<reference>.supabase.co`).
2. **Créer la base.** Dans *SQL Editor*, exécuter dans l'ordre les fichiers de [`supabase/migrations/`](supabase/migrations) (5 fichiers, par ordre de nom), puis [`supabase/seed.sql`](supabase/seed.sql). Ou, en ligne de commande :
   ```bash
   npx supabase login
   npx supabase link --project-ref <reference>
   npx supabase db push          # les 5 migrations
   ```
   puis exécuter `supabase/seed.sql` dans *SQL Editor*. Résultat : 23 tables, toutes protégées par RLS.
3. **Ajouter les guides PDF** dans *Storage → guides* (le dossier est créé par les migrations).
4. **Configurer les comptes** (*Authentication*) :
   - brancher le Gmail de l'équipe en SMTP (`smtp.gmail.com`, port 587, mot de passe d'application) ;
   - mettre `{{ .Token }}` dans les modèles d'e-mail *Confirm signup* et *Reset Password* ;
   - activer *Confirm email*, code de 6 chiffres valable 300 s.
5. **Déployer les deux fonctions serveur** (aucun secret à configurer) :
   ```bash
   npx supabase functions deploy riasec-score
   npx supabase functions deploy khotwa-chat
   ```
6. **Brancher l'application** : copier *Project URL* et la clé publique (*Project Settings → API Keys*) dans `env.json` pour un PC, et dans les secrets GitHub `SUPABASE_URL` et `SUPABASE_ANON_KEY` pour l'APK de la CI.

**Exécution :** une fois installé, le backend tourne en continu chez Supabase ; il n'y a pas de serveur à démarrer. Pour développer sur son PC sans toucher au projet en ligne (Docker nécessaire) : `npx supabase start`, puis `npx supabase db reset` (migrations + contenu) et `npx supabase functions serve` (voir [docs/BACKEND.md](docs/BACKEND.md#11-développer-en-local-optionnel)).

**Mettre à jour le contenu :** directement dans *Table Editor*. L'application affiche les changements après un « tirer vers le bas », sans nouvelle APK.

## Tests et qualité

```bash
flutter analyze     # analyse statique du code
flutter test        # tests automatiques
```

Les tests couvrent notamment :

- le calcul du **FG** et des **chances d'admission** (bonus régional de 7 %, seuils), vérifiés contre les résultats du site web du projet ;
- le cycle du **code e-mail** (expiration, essais, renvoi, usage unique) et le mot de passe oublié ;
- la **recherche de spécialités** (texte sans accents, filtres) ;
- les **rappels de dates limites** (veille et jour J, dates passées, annulation) ;
- les **points et badges** (une seule fois par action) ;
- l'ouverture des liens, les traductions, le chatbot (côté app).

Le backend a été testé en l'installant sur une base vide : les migrations et le contenu s'appliquent sans erreur et peuvent être relancés, et les règles RLS empêchent un visiteur de modifier le contenu et un étudiant de lire les données d'un autre. La compréhension du chatbot se teste sans serveur avec [`tool/chat_nlp_check.mts`](tool/chat_nlp_check.mts).

**Intégration continue** ([`.github/workflows/flutter.yml`](.github/workflows/flutter.yml)) : à chaque envoi, GitHub lance l'analyse et les tests ; sur `main`, il prépare Android avec le même script que sur un PC, fabrique l'APK et le publie dans la release `apk-latest`.

## Sécurité

- L'application ne contient que la **clé publique** Supabase. La clé secrète (`service_role`) n'est jamais dans l'app ni sur GitHub.
- Les clés sont dans `env.json` (ignoré par Git) et dans les **secrets GitHub** pour la CI.
- **RLS** sur toutes les tables : contenu en lecture seule ; chaque étudiant ne lit et n'écrit que ses propres données.
- Les fonctions serveur refusent les appels sans connexion (`verify_jwt`) et s'exécutent avec les droits de l'étudiant.
- Les mots de passe sont gérés par Supabase Auth (hachés côté serveur). Le mot de passe d'application Gmail ne se partage jamais par message.

## Documentation

| Document | Contenu |
|---|---|
| [docs/BACKEND.md](docs/BACKEND.md) | Installation complète du backend, tables, fonctions, mise à jour du contenu, problèmes fréquents |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Couches de l'application, correspondance avec le diagramme UML, séquences, règles |
| [docs/SOURCES.md](docs/SOURCES.md) | Source officielle de chaque donnée |
| [docs/ECARTS.md](docs/ECARTS.md) | Choix faits entre le site web, l'UML et l'application |
| [docs/uml/](docs/uml) | Diagrammes de classes |

## Équipe

| Rôle | Membre |
|---|---|
| Coordinatrice | Takwa Essalem Selmi |
| Membres | Sarah Rabaoui · Rayhana Ahmadi · Chahd Berrached · Yassine Hajji |

Projet académique réalisé à **SUP'COM** (École Supérieure des Communications de Tunis), 2026/2027.
