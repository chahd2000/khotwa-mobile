# Écarts entre le site web, l'UML et l'app mobile

Règle suivie : le site web fait foi pour ce qui est implémenté, l'UML est la cible. Chaque écart est tranché ci-dessous. **Toute décision marquée « à valider » peut être changée sur demande de l'équipe.**

| # | Sujet | Site web | UML / brief | Choix dans l'app mobile | Statut |
|---|---|---|---|---|---|
| 1 | Technologie | HTML/CSS/JS + json-server | Flutter + Firebase (rapport, manuel S1) | **Flutter**. Firebase en étape 2, derrière les mêmes interfaces | Suivi des documents |
| 2 | Inscription | pseudo, nom, prénom, âge, mot de passe en clair | nom, e-mail, mot de passe, code | **UML** : nom complet, e-mail, mot de passe haché, PendingRegistration, code | UML |
| 3 | Connexion | pseudo + mot de passe | + nouveau code à chaque connexion | **UML** | UML |
| 4 | Envoi de l'e-mail | — | SmtpEmailService | **Mode simulé** (code affiché à l'écran) ; `SmtpEmailService` prêt, transport à brancher | À valider |
| 5 | Top du test | top 3 partout | top 5 Bac, top 3 Prépa | **UML** | UML |
| 6 | Calcul du test | codes de domaines comptés | OptionWeight | Codes convertis en OptionWeight de poids 1, **mêmes résultats** que le site | UML |
| 7 | Filtres spécialités | aucun | région, ville, probabilité | **UML**. La « ville » est le gouvernorat de l'établissement (Bac) ou la ville indiquée (Prépa), faute de mieux dans les données | À valider |
| 8 | Seuils de probabilité | écrits en dur | configurables | Mêmes valeurs, regroupées dans `AppConfig` | UML |
| 9 | Couleur « صعيب » | rouge | une couleur = un sens | **Gris**, pour que le rouge ne signifie que « urgent » ou « destructif » | Changement de design, à valider |
| 10 | Actualité urgente | calculée (date limite dans 7 jours ou moins) | champ `urgent` | Champ `urgent` dans les données (faux par défaut) **et** règle des 7 jours | À valider |
| 11 | Notifications | tirées des dates limites | entité Notification | `AppNotification` générée (actualité urgente, date limite, conseil de la semaine), état lu enregistré | UML |
| 12 | Documents | 6 dossiers | 4 (CIN, Passeport, CTI, Bourse) | **6** gardés (OOUS et Carnet blanc en plus) | À valider |
| 13 | Paramètres et aide | absents | UserSettings, HelpEntry | **Ajoutés**. Aide : 6 questions sur l'utilisation de l'app (aucune donnée officielle) | UML |
| 14 | Points | — | Student.points | +10 points par article lu la première fois | UML |
| 15 | MBTI, رغباتي, favoris, suppression du compte | présents | absents | **Gardés** (hors UML) | À valider |
| 16 | Mode invité | pages visibles sans compte | connexion obligatoire | **Retiré** | UML |
| 17 | Spécialité Prépa | plusieurs domaines | un Domain | Liste `domainCodes` (une ENIT peut couvrir plusieurs domaines) | Écart assumé |
| 18 | Calendrier mensuel des dates limites | présent | absent | Remplacé par la liste « الآجال المحفوظة » | À valider |
| 19 | Données | README : 108 formations | — | `db.json` n'en contient que **26** : ce sont celles-là qui sont reprises | Données à compléter |
| 20 | Choix du niveau sur l'accueil | prototype : cartes Bac/Prépa/Licence | ne se refait plus | **Retiré** de l'accueil, le statut vient de l'inscription | UML |
