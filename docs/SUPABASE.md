# Brancher le vrai back-end (Supabase)

Sans configuration, Khotwa démarre en **mode local** : comptes et données restent sur le téléphone, et le code s'affiche dans un encadré jaune. Ce guide le transforme en **vraie application en ligne** :

- les comptes sont gérés par **Supabase Auth** (mot de passe haché bcrypt côté serveur) ;
- le code à 6 chiffres arrive **dans la vraie boîte e-mail** de l'étudiant ;
- les données (profil, lectures, cases cochées, vœux…) sont dans une **base PostgreSQL**, protégée par **RLS** : chaque étudiant ne voit que ses lignes ;
- on retrouve son compte sur n'importe quel téléphone.

Durée : environ 30 minutes. Tout est gratuit, sans carte bancaire.

---

## 1. Créer le projet Supabase

1. Va sur **supabase.com** → *Start your project* → connecte-toi avec GitHub.
2. **New project** : nom `khotwa`, mot de passe de base de données (garde-le), région **Europe (Frankfurt ou Paris)**.
3. Attends 2 minutes que le projet soit prêt.

## 2. Créer les tables

1. Menu de gauche → **SQL Editor** → **New query**.
2. Colle tout le contenu de [`supabase/schema.sql`](../supabase/schema.sql), puis **Run**.
3. Vérifie dans **Table Editor** : les tables `profiles` et `user_kv` existent, avec le cadenas **RLS enabled**.

## 3. Envoyer de vrais e-mails (obligatoire)

Sans serveur d'envoi à vous, Supabase **n'envoie les e-mails qu'aux membres de l'équipe du projet**, et refuse les autres adresses (« Email address not authorized »). Il faut donc brancher un serveur SMTP. Le plus simple pour un projet étudiant est **un compte Gmail d'équipe** :

1. Crée un Gmail pour l'équipe, par exemple `khotwa.app@gmail.com`.
2. Active la **validation en deux étapes** sur ce compte (Compte Google → Sécurité).
3. Toujours dans Sécurité → **Mots de passe des applications** → crée-en un nommé « Supabase ». Copie les 16 caractères.
4. Dans Supabase : **Authentication → Emails → SMTP Settings** → *Enable custom SMTP* :

| Champ | Valeur |
|---|---|
| Sender email | `khotwa.app@gmail.com` |
| Sender name | `Khotwa` |
| Host | `smtp.gmail.com` |
| Port | `587` |
| Username | `khotwa.app@gmail.com` |
| Password | le mot de passe d'application (16 caractères) |

5. **Save**. Supabase teste la connexion tout de suite.

Gmail permet environ 500 e-mails par jour, largement assez. Autre possibilité : **Brevo** (300 e-mails/jour gratuits, guide sur developers.brevo.com « Supabase SMTP »).

## 4. Mettre le code à 6 chiffres dans les e-mails

Par défaut, Supabase envoie un **lien**. Khotwa attend un **code**. Dans **Authentication → Emails → Templates** :

**Confirm signup** (inscription) — sujet : `Khotwa · Ton code de confirmation`

```html
<h2>Bienvenue sur Khotwa · مرحبا بيك في خطوة</h2>
<p>Ton code de confirmation / الكود متاعك / Your code:</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
<p>Valable 5 minutes. Si tu n'as rien demandé, ignore cet e-mail.</p>
```

**Magic Link** (connexion) — sujet : `Khotwa · Ton code de connexion`

```html
<h2>Khotwa · كود الدخول</h2>
<p>Ton code de connexion / الكود متاعك / Your login code:</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
<p>Valable 5 minutes. Si ce n'est pas toi, change ton mot de passe.</p>
```

## 5. Régler les règles du code

**Authentication → Sign In / Providers → Email** :

| Réglage | Valeur | Pourquoi |
|---|---|---|
| Enable Email provider | activé | |
| Confirm email | **activé** | le compte n'existe qu'après le code |
| Email OTP Expiration | **300** secondes | 5 minutes |
| Email OTP Length | **6** | 6 chiffres |
| Minimum password length | 8 | même règle que l'app |

Les autres règles sont déjà dans l'app ou chez Supabase : **3 essais** (compteur dans l'app, puis nouveau code obligatoire), **60 s** entre deux envois (Supabase refuse un renvoi plus rapide), **usage unique** (un code validé ne marche plus).

## 6. Donner les clés à l'application

Dans **Project Settings → API**, copie :
- **Project URL** (ex. `https://abcd1234.supabase.co`)
- **anon public key** (longue chaîne qui commence par `eyJ…`)

La clé *anon* est faite pour être dans une app : la sécurité vient des règles RLS. **Ne mets jamais la clé `service_role` dans l'app.**

### Sur ton PC (VS Code)

1. À la racine du projet, copie `env.example.json` en **`env.json`** et remplace les deux valeurs.
2. `env.json` n'est **jamais envoyé sur GitHub** (il est dans `.gitignore`).
3. Lance : `flutter run -d edge --dart-define-from-file=env.json`
   ou, dans VS Code, menu **Run and Debug** → **Khotwa (Supabase)**.

### Pour l'APK fabriqué par GitHub

Dépôt GitHub → **Settings → Secrets and variables → Actions → New repository secret** :
- `SUPABASE_URL` = l'URL du projet
- `SUPABASE_ANON_KEY` = la clé anon

Au prochain envoi sur `main` (ou **Actions → Flutter CI → Run workflow**), l'APK téléchargé dans *Artifacts* est branché sur Supabase.

## 7. Vérifier que tout marche

1. Lance l'app, crée un compte avec **ta vraie adresse e-mail**.
2. Tu reçois l'e-mail avec le code (regarde aussi dans les spams la première fois).
3. Dans Supabase → **Authentication → Users** : ton compte apparaît, confirmé.
4. **Table Editor → profiles** : ton profil est là. Lis un conseil dans l'app : une ligne apparaît dans `user_kv`.
5. Déconnecte-toi puis reconnecte-toi : un **nouveau code** arrive.
6. En bas de l'écran Profil, l'app affiche « données sauvegardées dans le cloud (Supabase) ».

## Problèmes fréquents

| Message | Cause | Solution |
|---|---|---|
| « Email address not authorized » (dans Supabase → Logs) | SMTP personnalisé pas activé | Étape 3 |
| L'e-mail contient un lien et pas de code | modèles d'e-mail pas modifiés | Étape 4 |
| « Attends 60 secondes… » | renvoi trop rapide | attendre |
| Rien n'arrive | mauvais mot de passe d'application Gmail | refaire l'étape 3, regarder **Logs → Auth** |
| L'app affiche toujours l'encadré jaune | clés non passées à l'app | étape 6 (`env.json` ou secrets GitHub) |
