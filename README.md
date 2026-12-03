# خطوة · Khotwa — application mobile

> Application compagnon des étudiants tunisiens : conseils de vie universitaire, actualités, test d'orientation avec estimation des chances, coffre de documents administratifs.
> **Mobile Dev Project · SUP'COM · Dr. Maroua Nouioua · 2026/2027**

![Flutter](https://img.shields.io/badge/Flutter-3.24%2B-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.5%2B-0175C2?logo=dart)
![Plateformes](https://img.shields.io/badge/plateformes-Android%20%7C%20iOS-10B981)
![Langue](https://img.shields.io/badge/UI-الدارجة%20التونسية%20·%20RTL-1D3557)

Version mobile du site [khotwa-web1](https://github.com/takwaessalemselmi-glitch/khotwa-web1). Elle reprend son design, ses écrans et sa logique. Les classes suivent le diagramme UML du projet.

## Équipe

| Rôle | Membre |
|---|---|
| Coordinatrice | Takwa Essalem Selmi |
| Membres | Sarah Rabaoui · Rayhana Ahmadi · Chahd Berrached · Yassine Hajji |

## Avancement (environ 50 %)

| Module | État | Ce que fait l'app |
|---|---|---|
| **Socle technique** | ✅ Fait | Thème, RTL, police Tajawal, widgets communs, navigation à 5 onglets, stockage local |
| **Inscription** | ✅ Fait | Nom, e-mail, mot de passe → statut (BAC / PREPA / LICENCE) → profil académique (FG calculé) → **code à 6 chiffres par e-mail**. Le compte n'est créé qu'après le code. |
| **Connexion / déconnexion** | ✅ Fait | E-mail + mot de passe, puis **nouveau code à chaque connexion**. Déconnexion avec feuille de confirmation. |
| **Accueil** | ✅ Fait | Dernière actualité, conseil de la semaine, pastille rouge seulement s'il y a du non lu. |
| **Actualités** | ✅ Fait | Urgentes d'abord, recherche, filtres, détail avec source officielle. |
| **Conseils** | ✅ Fait | Articles avec catégorie, durée de lecture, statut lu / non lu, points. |
| **Profil** | 🟡 Partiel | Résumé et modification des données. Restent : paramètres, aide, MBTI. |
| **Test d'orientation et spécialités** | 🔜 À venir | Top 5 (Bac) / top 3 (Prépa), estimation des chances, choix ordonnés. |
| **Coffre de documents** | 🔜 À venir | CIN, Passeport, CTI, Bourse : pièces à cocher et progression. |
| **Firebase** | 🔜 À venir | Envoi réel des e-mails, base en ligne. |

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

### Tester la connexion

L'app démarre en **mode simulé** : aucun e-mail n'est envoyé. Sur l'écran du code, un encadré jaune « وضع تجريبي » affiche le code qui aurait été reçu. Pour envoyer de vrais e-mails, voir [docs/FIREBASE.md](docs/FIREBASE.md).

Mot de passe : 8 caractères au moins, avec des lettres et des chiffres.

## Qualité

```bash
flutter analyze      # analyse statique
flutter test         # tests unitaires
```

Les tests vérifient que le FG donne **exactement le même résultat que le site web** (valeur calculée avec `frontend/js/orient.js`), le cycle complet du code e-mail (expiration à 5 min, 3 essais, renvoi après 60 s, code haché, usage unique), la lecture des conseils et les notifications.

La CI GitHub (`.github/workflows/flutter.yml`) lance l'analyse et les tests à chaque push.

## Architecture

```
lib/
├── main.dart, app.dart          # démarrage, thème, RTL, choix connexion / onglets
├── core/                        # config métier, thème, widgets communs, sécurité
├── models/                      # classes de l'UML (Student, BacProfile, NewsItem…)
├── data/                        # catalogue (assets/data) + base locale
├── services/                    # AuthService, VerificationService, FGCalculator,
│                                # ContentService, NotificationService, ProfileService
├── state/app_state.dart         # état global (Provider)
└── features/                    # écrans par module
    ├── auth/  home/  news/  tips/  profile/  shell/
assets/data/                     # données converties depuis le site web
tool/convert_web_data.py         # conversion db.json → assets/data
test/                            # tests unitaires
docs/                            # architecture, écarts, Firebase, guide GitHub
```

Détails et correspondance avec l'UML : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
Décisions prises quand le site et l'UML divergent : [docs/ECARTS.md](docs/ECARTS.md).

## Données

Toutes les données viennent de `backend/db.json` du site web. Elles sont converties par `tool/convert_web_data.py`, qui prépare aussi les fichiers de la deuxième moitié (spécialités, tests, documents). **Aucune donnée officielle n'est inventée.** Scores minimums, rangs, frais, délais et listes de pièces sont des **valeurs d'exemple**, signalées comme telles dans l'app. Il faut les vérifier dans les sources officielles avant toute utilisation réelle.

Pour mettre les données à jour après une modification du site :

```bash
python3 tool/convert_web_data.py ../khotwa-web1/backend/db.json
```

## Identité visuelle

Police Tajawal (fournie dans `assets/fonts`, licence OFL). Couleurs : navy `#1D3557` (texte), bleu `#457B9D` (actions), menthe `#EAF3EF` (fond), vert `#10B981` (fait), rouge `#E63946` (urgent / déconnexion), ambre `#F59E0B` (accents). Chaque couleur garde un seul sens. Les critères de Bastien et Scapin appliqués sont listés dans [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#ergonomie).
