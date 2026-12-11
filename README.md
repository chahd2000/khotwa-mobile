<p align="center"><img src="assets/images/logo_full.png" height="140" alt="Khotwa"></p>

# Khotwa · خطوة — application mobile

> Application compagnon des étudiants tunisiens : conseils de vie universitaire, actualités, test d'orientation avec estimation des chances, coffre de documents administratifs.
> **Mobile Dev Project · SUP'COM · Dr. Maroua Nouioua · 2026/2027**

![Flutter](https://img.shields.io/badge/Flutter-3.24%2B-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.5%2B-0175C2?logo=dart)
![Plateformes](https://img.shields.io/badge/plateformes-Android%20%7C%20iOS-10B981)
![Langues](https://img.shields.io/badge/langues-AR--TN%20·%20FR%20·%20EN-1D3557)
![Back-end](https://img.shields.io/badge/back--end-Supabase-3ECF8E?logo=supabase)

Version mobile du site [khotwa-web1](https://github.com/takwaessalemselmi-glitch/khotwa-web1). Elle reprend son design, ses écrans et sa logique. Les classes suivent le diagramme UML du projet.

## Équipe

| Rôle | Membre |
|---|---|
| Coordinatrice | Takwa Essalem Selmi |
| Membres | Sarah Rabaoui · Rayhana Ahmadi · Chahd Berrached · Yassine Hajji |

## Fonctionnalités

| Module | Ce que fait l'app |
|---|---|
| **Langues** | Arabe tunisien (de droite à gauche) et français. Choix au premier lancement, puis bouton 🌐 en haut de chaque écran. |
| **Inscription** | Nom, e-mail, mot de passe → statut (BAC / PREPA / LICENCE) → profil académique → **code à 6 chiffres par e-mail**. Le compte n'est créé qu'après validation du code. |
| **Connexion** | E-mail + mot de passe, puis **nouveau code à chaque connexion**. Message d'erreur générique. |
| **Accueil** | Bouton du test d'orientation, dernière actualité, conseil de la semaine, pastille rouge seulement s'il y a du non lu. |
| **Actualités** | Urgentes d'abord, filtres (catégorie, niveau, ouvertes), détail avec source officielle, sauvegarde des dates limites. |
| **Conseils** | Articles avec catégorie, durée de lecture, statut lu / non lu, points gagnés à la lecture. |
| **Orientation** | Test Bac (top 5 domaines) ou Prépa (top 3), spécialités filtrées par région / ville / probabilité, estimation **sûr · probable · incertain · peu probable**, choix ordonnés (« mes vœux »). |
| **Documents** | CIN, Passeport, CTI, Bourse, OOUS, Carnet blanc : pièces à cocher, progression par dossier et globale, infos administratives. |
| **Profil** | Résumé, données académiques modifiables, test MBTI, paramètres, aide, déconnexion avec feuille de confirmation, suppression du compte. |

## Installer l'application sur Android

Téléchargez la dernière version directement depuis le téléphone (en étant connecté à GitHub) :

**https://github.com/chahd2000/khotwa-mobile/releases/latest/download/Khotwa.apk**

Chaque modification envoyée sur `main` met ce fichier à jour automatiquement. La première fois, Android demande d'autoriser l'installation depuis cette source.

## Démarrer

Prérequis : Flutter **3.24 ou plus**, Android Studio avec un émulateur, ou un téléphone en débogage USB (voir le manuel d'installation de la semaine 1).

```bash
git clone https://github.com/<votre-compte>/khotwa-mobile.git
cd khotwa-mobile

# Une seule fois : génère les dossiers android/ et ios/ sans toucher à lib/
flutter create . --project-name khotwa_tn --org tn.supcom.khotwa --platforms android,ios

flutter pub get
flutter run
```

### Back-end : Supabase (réel) ou local (démo)

- **Avec Supabase** (vrais comptes, vrais e-mails, base en ligne) : suivre [docs/SUPABASE.md](docs/SUPABASE.md), puis
  `flutter run --dart-define-from-file=env.json` (ou « Khotwa (Supabase) » dans VS Code).
- **Sans clés** : l'app démarre en **mode local**. Rien ne quitte le téléphone et le code s'affiche dans un encadré jaune. Ce mode sert aux tests et à une démo sans Internet.

Mot de passe : 8 caractères au moins, avec des lettres et des chiffres.

## Qualité

```bash
flutter analyze      # analyse statique
flutter test         # tests unitaires
```

Les tests vérifient notamment que le FG, le score T avec bonus de 7 % et les probabilités donnent **exactement les mêmes résultats que le site web**. Les valeurs attendues ont été calculées avec `frontend/js/orient.js`. Les tests couvrent aussi le cycle complet du code e-mail : expiration à 5 min, 3 essais, renvoi après 60 s, code haché, usage unique.

La CI GitHub (`.github/workflows/flutter.yml`) lance l'analyse et les tests à chaque push.

## Architecture

```
lib/
├── main.dart, app.dart          # démarrage, thème, RTL, choix connexion / onglets
├── core/                        # config métier, thème, widgets communs, sécurité
├── models/                      # classes de l'UML (Student, BacProfile, Specialty…)
├── data/                        # catalogue (assets/data) + base de données
├── l10n/                        # 2 langues : textes, choix de langue, contenu multilingue
├── services/                    # AuthService, VerificationService, FGCalculator,
│                                # estimateurs, OrientationService, ContentService…
│                                # SupabaseAuthBackend (vrai back-end)
├── state/app_state.dart         # état global (Provider)
└── features/                    # écrans par module
    ├── auth/  home/  news/  tips/  orientation/  documents/  profile/  shell/
assets/data/                     # données converties depuis le site web
supabase/schema.sql              # tables, sécurité RLS, suppression de compte
tool/convert_web_data.py         # conversion db.json → assets/data
test/                            # tests unitaires
docs/                            # architecture, écarts, Supabase, guide GitHub
```

Détails et correspondance avec l'UML : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
Décisions prises quand le site et l'UML divergent : [docs/ECARTS.md](docs/ECARTS.md).

## Données

Toutes les données viennent de `backend/db.json` du site web. Elles sont converties par `tool/convert_web_data.py`. **Aucune donnée officielle n'est inventée.** Scores minimums, rangs, frais, délais et listes de pièces sont des **valeurs d'exemple**, signalées comme telles dans l'app. Il faut les vérifier dans les sources officielles avant toute utilisation réelle.

Pour mettre les données à jour après une modification du site :

```bash
python3 tool/convert_web_data.py ../khotwa-web1/backend/db.json
```

## Identité visuelle

Logo de l'équipe (`assets/images`), aussi utilisé comme icône de l'app. Police Tajawal (fournie dans `assets/fonts`, licence OFL). Couleurs : navy `#1D3557` (texte), bleu `#457B9D` (actions), menthe `#EAF3EF` (fond), vert `#10B981` (fait), rouge `#E63946` (urgent / déconnexion), ambre `#F59E0B` (accents). Chaque couleur garde un seul sens. Les critères de Bastien et Scapin appliqués sont listés dans [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#ergonomie).
