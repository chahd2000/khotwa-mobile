# Installer et exécuter le back-end de Khotwa

Le back-end de Khotwa tourne sur **[Supabase](https://supabase.com)**, un service gratuit qui fournit une base PostgreSQL, les comptes utilisateurs, le stockage de fichiers et l'exécution de code serveur. Tout ce dont il a besoin est dans le dossier [`supabase/`](../supabase) du dépôt.

Durée : environ 45 minutes la première fois. Tout est gratuit, sans carte bancaire.

## Sommaire

1. [Ce qui compose le back-end](#1-ce-qui-compose-le-back-end)
2. [Prérequis](#2-prérequis)
3. [Créer le projet Supabase](#3-créer-le-projet-supabase)
4. [Créer la base de données](#4-créer-la-base-de-données)
5. [Ajouter les guides PDF](#5-ajouter-les-guides-pdf)
6. [Configurer les comptes et les e-mails](#6-configurer-les-comptes-et-les-e-mails)
7. [Déployer les fonctions serveur](#7-déployer-les-fonctions-serveur)
8. [Brancher l'application](#8-brancher-lapplication)
9. [Vérifier que tout marche](#9-vérifier-que-tout-marche)
10. [Mettre à jour le contenu](#10-mettre-à-jour-le-contenu)
11. [Développer en local (optionnel)](#11-développer-en-local-optionnel)
12. [Problèmes fréquents](#12-problèmes-fréquents)

---

## 1. Ce qui compose le back-end

On utilise les services prêts à l'emploi de Supabase pour ce qui est standard, et on a **codé nous-mêmes** ce qui est propre à Khotwa.

| Partie | Rôle | Fourni par | Fichiers |
|---|---|---|---|
| Base PostgreSQL : 23 tables | Contenu (actualités, spécialités, scores, papiers, conseils…) et données de chaque étudiant | Schéma **codé par l'équipe** | [`supabase/migrations/`](../supabase/migrations) |
| Règles de sécurité (RLS) | Contenu en lecture seule ; chaque étudiant ne voit que ses propres lignes | **Codé par l'équipe** | dans les migrations |
| Fonction `riasec-score` | Calcule le test RIASEC, recommande domaines et spécialités, enregistre le résultat | **Codé par l'équipe** (TypeScript) | [`supabase/functions/riasec-score/`](../supabase/functions/riasec-score) |
| Fonction `khotwa-chat` | Le chatbot : comprend la question, répond avec la base et le profil | **Codé par l'équipe** (TypeScript) | [`supabase/functions/khotwa-chat/`](../supabase/functions/khotwa-chat) |
| Contenu initial | Remplit les tables de contenu | Généré par [`tool/build_seed.py`](../tool/build_seed.py) | [`supabase/seed.sql`](../supabase/seed.sql) |
| Comptes, mots de passe, codes e-mail | Inscription avec code, connexion, mot de passe oublié | Service Supabase Auth | réglages du tableau de bord (étape 6) |
| API REST | L'app lit et écrit les tables, filtrées par les règles RLS | Service Supabase (automatique) | — |
| Stockage | Les guides PDF officiels | Service Supabase Storage | dossier `guides` (étape 5) |

### Les tables

| Groupe | Tables | Qui peut écrire |
|---|---|---|
| Contenu | `regions`, `subjects`, `bac_sections`, `domains`, `institutions`, `specialties`, `admission_criteria`, `orientation_tests`, `test_questions`, `news`, `article_categories`, `articles`, `document_categories`, `required_papers`, `resources`, `help_entries` | L'équipe seulement (tableau de bord) |
| Test RIASEC | `riasec_dimensions`, `riasec_questions` (contenu) · `riasec_attempts` (résultats) | Contenu : l'équipe · résultats : la fonction, pour l'étudiant connecté |
| Chatbot | `chat_aliases` (surnoms des écoles) · `chat_messages` (historique) | Surnoms : l'équipe · historique : l'étudiant (le sien) |
| Étudiant | `profiles` (profil scolaire, points) · `user_kv` (lectures, cases cochées, vœux, favoris, récompenses) | L'étudiant (le sien) |

### L'ordre des fichiers SQL

Les fichiers de [`supabase/migrations/`](../supabase/migrations) s'exécutent **dans l'ordre de leur nom** :

| # | Fichier | Contenu |
|---|---|---|
| 1 | `20261209000000_profils_etudiants.sql` | `profiles`, `user_kv`, suppression de compte |
| 2 | `20261219161022_contenu.sql` | Les 16 tables de contenu |
| 3 | `20261219170945_test_riasec.sql` | Test RIASEC : profils, 60 questions (18 actives par version), résultats |
| 4 | `20261219183544_chatbot.sql` | Historique du chat, surnoms des écoles |
| 5 | `20261219200000_stockage_guides.sql` | Dossier de stockage `guides` |
| 6 | `20261221120000_conseils_riches.sql` | Conseils par niveau (`levels`) et contenu riche (`blocks` : vidéos, témoignages, tests, outils, numéros d'aide) |
| 7 | `seed.sql` (dans `supabase/`) | Le contenu : actualités, spécialités, scores, papiers, conseils… |

Tous les fichiers peuvent être relancés sans erreur. `seed.sql` **remplace** le contenu des tables de contenu : relancé après des modifications faites dans le tableau de bord, il les efface.

## 2. Prérequis

- Un compte **GitHub** (pour se connecter à Supabase).
- Un compte **Gmail d'équipe**, par exemple `khotwa.app@gmail.com`, pour envoyer les e-mails (étape 6).
- Pour déployer les fonctions serveur : **Node.js 18 ou plus** ([nodejs.org](https://nodejs.org)). On utilise la CLI Supabase avec `npx`, sans rien installer d'autre. Vérifier avec `node --version`.

## 3. Créer le projet Supabase

1. Aller sur **[supabase.com](https://supabase.com)** → *Start your project* → se connecter avec GitHub.
2. **New project** :
   - nom : `khotwa` ;
   - mot de passe de la base : en choisir un et **le garder** ;
   - région : **Europe (Frankfurt)**, la plus proche de la Tunisie.
3. Attendre environ 2 minutes que le projet soit prêt.
4. Noter la **référence du projet** : c'est la partie `xxxx` de l'adresse `https://xxxx.supabase.co` (Project Settings → General → Reference ID).

## 4. Créer la base de données

Deux méthodes, au choix. Le résultat est le même.

### Méthode A : dans le navigateur (la plus simple)

Pour **chaque fichier du tableau de la partie 1, dans l'ordre** :

1. Supabase → menu de gauche → **SQL Editor** → **New query**.
2. Ouvrir le fichier sur GitHub, tout copier, coller dans l'éditeur.
3. **Run**. Le message « Success. No rows returned » s'affiche.

`seed.sql` fait environ 400 lignes : c'est normal.

### Méthode B : en ligne de commande

À la racine du projet :

```bash
npx supabase login                          # ouvre le navigateur pour se connecter
npx supabase link --project-ref <reference> # demande le mot de passe de la base
npx supabase db push                        # applique les 5 migrations
```

Puis remplir le contenu : ouvrir `supabase/seed.sql` dans **SQL Editor** et **Run** (méthode A), ou, avec `psql` installé :

```bash
psql "<chaîne de connexion>" -f supabase/seed.sql
```

La chaîne de connexion est dans Supabase → **Connect** → *Connection string* (URI).

### Contrôle

Dans **Table Editor**, on doit voir 23 tables, toutes avec le cadenas **RLS enabled**. Dans **SQL Editor**, cette requête donne les nombres attendus :

```sql
select (select count(*) from news) as actualites,          -- 9
       (select count(*) from specialties) as specialites,  -- 38
       (select count(*) from admission_criteria) as scores,-- 143
       (select count(*) from required_papers) as papiers,  -- 29
       (select count(*) from riasec_questions where active) as questions_riasec; -- 36 (18 Bac + 18 prépa)
```

## 5. Ajouter les guides PDF

La migration 5 crée le dossier public `guides`. Il reste à y mettre les deux guides officiels utilisés par la page Ressources :

1. Supabase → **Storage** → `guides` → **Upload file**.
2. Envoyer, avec exactement ces noms :
   - `Guide_Orientations_Bac_2026.pdf` (guide des formules et scores d'orientation, publié sur [orientation.tn](https://www.orientation.tn)) ;
   - `Guide_Orientation_Concours_Ingenieurs_MP_PC_PT.pdf` (guide du concours national d'entrée aux écoles d'ingénieurs).
3. Dans la table `resources`, les deux lignes « pdf » pointent vers `https://<reference>.supabase.co/storage/v1/object/public/guides/<nom du fichier>`. Remplacer `<reference>` par celle de votre projet si elle est différente de `ixseswxwjxejpmwwtnnc`.

## 6. Configurer les comptes et les e-mails

### 6.1 Envoyer de vrais e-mails (obligatoire)

Sans serveur d'envoi, Supabase n'envoie les e-mails qu'aux membres de l'équipe du projet. On branche donc le **Gmail de l'équipe** :

1. Sur le compte Gmail : activer la **validation en deux étapes** (Compte Google → Sécurité).
2. Toujours dans Sécurité → **Mots de passe des applications** → en créer un nommé « Supabase ». Copier les 16 caractères. **Ne jamais l'envoyer dans un message ni le mettre sur GitHub.**
3. Supabase → **Authentication → Emails → SMTP Settings** → *Enable custom SMTP* :

| Champ | Valeur |
|---|---|
| Sender email | `khotwa.app@gmail.com` |
| Sender name | `Khotwa` |
| Host | `smtp.gmail.com` |
| Port | `587` |
| Username | `khotwa.app@gmail.com` |
| Password | le mot de passe d'application (16 caractères) |

4. **Save**.

### 6.2 Mettre un code à 6 chiffres dans les e-mails

Par défaut, Supabase envoie un lien. Khotwa attend un **code**. Dans **Authentication → Emails → Templates** :

**Confirm signup** (inscription), sujet `Khotwa · Ton code de confirmation` :

```html
<h2>Bienvenue sur Khotwa · مرحبا بيك في خطوة</h2>
<p>Ton code de confirmation / الكود متاعك :</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
<p>Valable 5 minutes. Si tu n'as rien demandé, ignore cet e-mail.</p>
```

**Reset Password** (mot de passe oublié), sujet `Khotwa · Changer ton mot de passe` :

```html
<h2>Khotwa · بدّل كلمة السر</h2>
<p>Ton code pour choisir un nouveau mot de passe / الكود متاعك :</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
<p>Valable 5 minutes. Si ce n'est pas toi, ignore cet e-mail.</p>
```

La connexion, elle, ne demande **pas** de code : e-mail et mot de passe suffisent.

### 6.3 Régler les règles du code

**Authentication → Sign In / Providers → Email** :

| Réglage | Valeur | Pourquoi |
|---|---|---|
| Enable Email provider | activé | |
| Confirm email | **activé** | le compte n'est actif qu'après le code |
| Email OTP Expiration | **300** secondes | code valable 5 minutes |
| Email OTP Length | **6** | 6 chiffres |
| Minimum password length | **8** | même règle que l'app |

## 7. Déployer les fonctions serveur

Les deux fonctions sont dans [`supabase/functions/`](../supabase/functions). Supabase leur donne automatiquement l'adresse du projet et la clé publique : il n'y a **aucun secret obligatoire** (un seul secret facultatif, pour l'IA du chatbot : voir plus bas). Elles s'exécutent avec le jeton de l'étudiant connecté, donc les règles RLS s'appliquent aussi à elles.

```bash
npx supabase login                           # si ce n'est pas déjà fait
npx supabase link --project-ref <reference>  # si ce n'est pas déjà fait
npx supabase functions deploy riasec-score
npx supabase functions deploy khotwa-chat
```

Le fichier [`supabase/config.toml`](../supabase/config.toml) impose `verify_jwt = true` : une fonction refuse toute personne non connectée.

Contrôle : Supabase → **Edge Functions** affiche `riasec-score` et `khotwa-chat`, état *Active*. Les erreurs éventuelles sont dans chaque fonction → **Logs**.

| Fonction | Reçoit | Renvoie |
|---|---|---|
| `riasec-score` | `{ "answers": [ { "question_id": 1, "score": 4 }, … ] } (score de 1 à 5)` | `{ code, scores, recommended_domains, recommended_specialties }` |
| `khotwa-chat` | `{ "message": "dernier rang EPT", "lang": "fr" }` | `{ reply_text, links, suggested_chips }` |

### Option : brancher l'IA du chatbot (gratuit)

Sans rien faire, le chatbot répond avec nos données : chiffres d'orientation, papiers, actualités, conseils, domaines d'études (description, métiers, spécialités), matières et coefficients des sections du Bac, questions fréquentes.

Pour qu'il réponde aussi à **toutes les autres questions d'études** (une matière, « différence entre MP et PC », « que faire après une licence de maths ? »…), on peut brancher Google Gemini (offre gratuite) :

1. Sur **aistudio.google.com**, se connecter avec le Gmail d'équipe → **Get API key** → **Create API key**. Copier la clé.
2. Supabase → projet → **Edge Functions → Secrets** (ou *Project Settings → Edge Functions*) → **Add new secret** :
   nom `GEMINI_API_KEY`, valeur = la clé. Enregistrer. *(Ne jamais mettre cette clé dans l'app, sur GitHub ou dans un message.)*
3. C'est tout : la fonction `khotwa-chat` la lit au prochain message. Facultatif : un secret `GEMINI_MODEL` pour changer de modèle (par défaut `gemini-2.5-flash`, puis `gemini-2.5-flash-lite` si le quota gratuit est atteint).

Comment ça marche ([`knowledge.ts`](../supabase/functions/khotwa-chat/knowledge.ts)) :
- les questions chiffrées (rang, score, chances, places, papiers, actualités) restent **toujours** calculées avec nos tables, jamais par l'IA ;
- l'IA reçoit la question, le niveau de l'étudiant (Bac, prépa ou licence), les derniers messages et nos données utiles ; elle a pour consigne de ne jamais inventer de chiffre et de renvoyer vers les sites officiels ;
- ses réponses portent la mention « 🤖 Réponse de l'assistant IA » ; si Google ne répond pas, le chatbot donne sa réponse habituelle.

Vie privée : aucune donnée personnelle (nom, e-mail, notes) n'est envoyée, seulement le texte des questions. Avec l'offre gratuite, Google peut utiliser ces textes pour améliorer ses produits : le dire aux utilisateurs, ou passer à l'offre payante pour l'éviter.

## 8. Brancher l'application

Dans Supabase → **Project Settings → API Keys**, copier :

- **Project URL** : `https://<reference>.supabase.co` ;
- la **clé publique** : *publishable key* (`sb_publishable_…`) ou, sur les anciens projets, *anon key* (`eyJ…`).

La clé publique est faite pour être dans une application : la sécurité vient des règles RLS. **Ne jamais mettre la clé secrète (`service_role` / `sb_secret_…`) dans l'app ni sur GitHub.**

**Sur un PC.** À la racine du projet, copier `env.example.json` en `env.json` et y mettre les deux valeurs. `env.json` est dans `.gitignore` : il ne part jamais sur GitHub.

```json
{
  "SUPABASE_URL": "https://<reference>.supabase.co",
  "SUPABASE_ANON_KEY": "sb_publishable_…"
}
```

**Pour l'APK fabriqué par GitHub.** Dépôt → **Settings → Secrets and variables → Actions → New repository secret** :

- `SUPABASE_URL` = l'URL du projet ;
- `SUPABASE_ANON_KEY` = la clé publique.

Sans ces valeurs, l'app démarre en **mode local** (voir le README).

## 9. Vérifier que tout marche

1. Lancer l'app, **créer un compte** avec une vraie adresse (Gmail de préférence, voir partie 12).
2. L'e-mail avec le code arrive (regarder les spams la première fois). Taper le code.
3. Supabase → **Authentication → Users** : le compte apparaît, confirmé. **Table Editor → profiles** : le profil est là.
4. Dans l'app : tirer l'écran Actualités vers le bas. En bas du Profil : « contenu en direct ».
5. Faire le **test RIASEC** : une ligne apparaît dans `riasec_attempts`.
6. Ouvrir l'**assistant** et écrire « dernier rang EPT » : la réponse arrive, et deux lignes apparaissent dans `chat_messages`.
7. Se déconnecter, puis se reconnecter **sans code**. Essayer « Mot de passe oublié ».

## 10. Mettre à jour le contenu

**Au quotidien**, sans coder : Supabase → **Table Editor**. Les modifications apparaissent dans l'app après un « tirer vers le bas », sans nouvelle APK.

| Je veux… | Table | Comment |
|---|---|---|
| Ajouter une actualité, changer une date limite | `news` | Textes en `{"fr": "…", "ar": "…"}`, `deadline` au format `2027-01-15` |
| Mettre à jour un score ou un rang | `admission_criteria` | `min_score` (Bac) ou `max_rank` (prépa), pour l'année voulue |
| Ajouter un site ou un guide | `resources` | `kind` = `portal` ou `pdf` |
| Ajouter un papier à une démarche | `required_papers` | `category_id` : 1 CIN, 2 passeport, 3 CTI, 4 bourse, 5 foyer, 6 carnet blanc |
| Apprendre un surnom au chatbot | `chat_aliases` | `kind` = `institution` ou `specialty`, `ref` = l'id de l'école ou de la spécialité |
| Changer une question RIASEC | `riasec_questions` | Mettre `active` à `false` sur une question et à `true` sur une autre **du même profil** (garder 3 par profil) |

**Pour une grosse mise à jour** (nouvelle année), modifier les fichiers sources puis régénérer :

```bash
python3 tool/build_content.py   # tool/content_sources.py → assets/data/*.json (contenu de secours de l'app)
python3 tool/build_seed.py      # assets/data/*.json → supabase/seed.sql
```

Puis relancer `seed.sql` dans SQL Editor. Les sources de chaque donnée sont listées dans [SOURCES.md](SOURCES.md).

## 11. Développer en local (optionnel)

Pour tester des changements sans toucher au projet en ligne. Il faut **Docker Desktop**.

```bash
npx supabase start                # base, Auth, Storage et API sur le PC
npx supabase db reset             # applique les migrations puis seed.sql
npx supabase functions serve      # exécute les deux fonctions en local
npx supabase stop
```

`supabase start` affiche une URL locale et une clé : les mettre dans un `env.json` séparé. Pour tester la compréhension du chatbot sans serveur, voir [`tool/chat_nlp_check.mts`](../tool/chat_nlp_check.mts).

## 12. Problèmes fréquents

| Ce qu'on voit | Cause | Solution |
|---|---|---|
| « Email address not authorized » (Logs → Auth) | SMTP pas activé | Étape 6.1 |
| L'e-mail contient un lien au lieu d'un code | Modèles non modifiés | Étape 6.2 |
| Le code n'arrive pas sur une adresse universitaire | Filtrage de la messagerie de l'université | Regarder les spams ; utiliser une adresse Gmail pour les démonstrations |
| « Attends 60 secondes… » | Renvoi de code trop rapide | Attendre |
| L'app affiche l'encadré jaune du mode local | Clés absentes | Étape 8 (`env.json` ou secrets GitHub) |
| Contenu vide dans l'app | `seed.sql` pas lancé | Étape 4 |
| « Serveur injoignable » pour le test ou le chat | Fonction pas déployée, ou erreur | Étape 7 ; regarder Edge Functions → Logs |
| Le PDF d'un guide ne s'ouvre pas | Fichier absent ou mal nommé | Étape 5 |
