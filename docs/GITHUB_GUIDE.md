# Mettre khotwa-mobile sur GitHub, pas à pas

Ce guide part de l'archive `khotwa-mobile.zip` et arrive à un dépôt propre, avec la CI, des branches protégées et un tableau de suivi. Commandes pour Windows (PowerShell ou Git Bash). Elles marchent aussi sur Mac et Linux.

## 1. Préparer le poste (une fois)

```bash
git --version          # sinon : https://git-scm.com/download/win
flutter --version      # 3.24 ou plus
git config --global user.name  "Takwa Selmi"
git config --global user.email "adresse-du-compte-github@exemple.com"
```

## 2. Créer le dépôt vide sur GitHub

1. github.com → **+** (en haut à droite) → **New repository**.
2. Owner : `takwaessalemselmi-glitch`. Nom : `khotwa-mobile`.
3. Description : `Khotwa (خطوة) — application mobile Flutter pour les étudiants tunisiens · SUP'COM 2026/2027`.
4. Public ou Private, selon ce que demande l'enseignante.
5. **Ne cochez rien** (pas de README, ni .gitignore, ni licence) : ils sont déjà dans l'archive.
6. **Create repository**. Gardez la page ouverte : elle affiche l'URL `https://github.com/takwaessalemselmi-glitch/khotwa-mobile.git`.

## 3. Décompresser et générer les dossiers Android / iOS

```bash
cd C:\src                      # un chemin sans espaces
# décompressez khotwa-mobile.zip ici, puis :
cd khotwa-mobile
flutter create . --project-name khotwa_tn --org tn.supcom.khotwa --platforms android,ios
flutter pub get
flutter analyze
flutter test
flutter run                    # émulateur ou téléphone branché
```

`flutter create .` ajoute `android/` et `ios/` sans toucher à `lib/`, `test/` ni `pubspec.yaml`. Si `flutter analyze` ou `flutter test` signale une erreur, corrigez-la avant le premier envoi (ou envoyez-moi le message).

Nom affiché sous l'icône : dans `android/app/src/main/AndroidManifest.xml`, mettez `android:label="خطوة"`.

## 4. Premier envoi

```bash
git init -b main
git add .
git commit -m "feat: première version mobile de Khotwa (Flutter)"
git remote add origin https://github.com/takwaessalemselmi-glitch/khotwa-mobile.git
git push -u origin main
```

Au premier `push`, Git ouvre une fenêtre de connexion GitHub. Connectez-vous dans le navigateur.

## 5. Lier les deux dépôts

- Dans le README de **khotwa-web1**, ajoutez : `Version mobile : https://github.com/takwaessalemselmi-glitch/khotwa-mobile`.
- Sur la page de chaque dépôt, cliquez sur ⚙️ à côté de **About** et ajoutez les topics : `flutter`, `dart`, `tunisia`, `students`, `orientation`, `rtl`, `arabic`.

## 6. Inviter l'équipe

**Settings → Collaborators → Add people** : Sarah, Rayhana, Chahd, Yassine (et l'enseignante si elle le demande).

## 7. Protéger `main` (rendu plus pro)

**Settings → Branches → Add branch ruleset** (ou *Add rule*) sur `main` :
- *Require a pull request before merging*, avec 1 approbation ;
- *Require status checks to pass* → cochez **analyze-and-test** (il apparaît après le premier passage de la CI) ;
- *Block force pushes*.

## 8. Travailler à cinq sans conflits

```bash
git checkout -b feat/firebase-auth     # une branche par tâche
# ... modifications ...
git add .
git commit -m "feat(auth): envoi réel du code par Firebase"
git push -u origin feat/firebase-auth
```

Ensuite, ouvrez une **Pull Request** sur GitHub. Le modèle se remplit tout seul. La CI vérifie le code, un coéquipier relit, puis on fusionne.

Préfixes de commit : `feat:` (fonction), `fix:` (correction), `docs:`, `test:`, `refactor:`, `chore:`.

## 9. Suivi du projet

- **Issues** : une issue par tâche (ex. « Brancher Firebase », « Vérifier les frais CIN avec la source officielle »).
- **Projects → New project → Board** : colonnes *À faire / En cours / En revue / Fait*.
- **Milestones** : une par semaine de rendu (S3, S4…).

## 10. Publier un APK de démonstration

```bash
flutter build apk --release
```

Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`. Sur GitHub : **Releases → Draft a new release** → tag `v1.0.0` → glissez l'APK → **Publish**. L'enseignante peut alors l'installer directement.
