# Étape 2 : brancher Firebase

L'app fonctionne aujourd'hui en local (SharedPreferences) avec un envoi de code simulé. Le passage à Firebase se fait **sans toucher aux écrans ni à la logique métier**, en remplaçant deux pièces :

| Pièce actuelle | Remplacement Firebase |
|---|---|
| `LocalDatabase` (SharedPreferences) | Même classe, version Cloud Firestore (mêmes méthodes) |
| `DevInboxEmailService` | `SmtpEmailService` avec un transport qui écrit dans la collection `mail` (extension « Trigger Email from Firestore ») |

## 1. Créer le projet

1. Allez sur console.firebase.google.com → **Ajouter un projet** → `khotwa-tn`.
2. Activez **Cloud Firestore** (région `europe-west`, mode production).
3. Installez les outils :
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=khotwa-tn
   flutter pub add firebase_core cloud_firestore
   ```

## 2. Envoi réel des e-mails

1. Dans la console : **Extensions** → « Trigger Email from Firestore ».
2. Donnez un serveur SMTP. Une adresse d'équipe avec mot de passe d'application suffit pour le projet. **Les identifiants restent dans l'extension, jamais dans l'app.**
3. Dans `AppState.create`, passez :
   ```dart
   emailService: SmtpEmailService(({required to, required subject, required text}) =>
       FirebaseFirestore.instance.collection('mail').add({
         'to': to,
         'message': {'subject': subject, 'text': text},
       })),
   ```

## 3. Sécurité : point important

Dans une vraie app, **le code ne doit pas être généré ni vérifié sur le téléphone** : quelqu'un pourrait lire la base locale. La version finale doit déplacer `VerificationService` dans une **Cloud Function** (`sendCode`, `verifyCode`), qui renvoie un jeton de session. Ensuite, Firebase Authentication remplace le hachage local des mots de passe. Le mode local actuel suffit pour la démonstration du prototype et pour les tests.

## 4. Règles Firestore minimales

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /content/{doc=**} { allow read: if true; allow write: if false; }
    match /students/{uid}/{doc=**} { allow read, write: if request.auth != null && request.auth.uid == uid; }
    // Prototype : l'app écrit le message. Version finale (point 3) : passer à `if false`,
    // seules les Cloud Functions écrivent alors dans cette collection.
    match /mail/{id} { allow create: if true; allow read, update, delete: if false; }
  }
}
```
