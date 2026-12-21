# Écarts entre le site web, l'UML et l'app mobile

Règle suivie : le site web fait foi pour ce qui est implémenté, l'UML est la cible. Chaque écart est tranché ci-dessous. **Toute décision marquée « à valider » peut être changée sur demande de l'équipe.**

| # | Sujet | Site web | UML / brief | Choix dans l'app mobile | Statut |
|---|---|---|---|---|---|
| 1 | Technologie | HTML/CSS/JS + json-server | Flutter + Firebase (rapport, manuel S1) | **Flutter + Supabase**. Supabase remplace Firebase : gratuit sans carte bancaire, il envoie nativement un code à 6 chiffres par e-mail et fournit une base PostgreSQL avec sécurité par ligne (RLS). Avec Firebase, il fallait le plan payant Blaze et des Cloud Functions. Le mode local reste pour les tests. | Validé par l'équipe (09/12) |
| 2 | Inscription | pseudo, nom, prénom, âge, mot de passe en clair | nom, e-mail, mot de passe, code | **UML** : nom complet, e-mail, mot de passe haché, PendingRegistration, code | UML |
| 3 | Connexion | pseudo + mot de passe | + nouveau code à chaque connexion | Code **seulement à l'inscription** (décision de l'équipe, 19/12) ; connexion par e-mail + mot de passe, avec « mot de passe oublié » | Fait |
| 4 | Envoi de l'e-mail | — | SmtpEmailService | **Réel** avec Supabase Auth + SMTP de l'équipe (Gmail ou Brevo), voir docs/BACKEND.md. Mode simulé gardé hors connexion | Fait |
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
| 15 | MBTI, رغباتي, favoris, suppression du compte | présents | absents | MBTI **remplacé par le test RIASEC** (18 questions, calcul serveur) ; vœux, favoris et suppression gardés | Fait |
| 16 | Mode invité | pages visibles sans compte | connexion obligatoire | **Retiré** | UML |
| 17 | Spécialité Prépa | plusieurs domaines | un Domain | Liste `domainCodes` (une ENIT peut couvrir plusieurs domaines) | Écart assumé |
| 18 | Calendrier mensuel des dates limites | présent | absent | Remplacé par la liste « الآجال المحفوظة » | À valider |
| 19 | Données | README : 108 formations | — | `db.json` n'en contient que **26** : ce sont celles-là qui sont reprises | Données à compléter |
| 20 | Choix du niveau sur l'accueil | prototype : cartes Bac/Prépa/Licence | ne se refait plus | **Retiré** de l'accueil, le statut vient de l'inscription | UML |
| 21 | Langues | arabe tunisien seulement | arabe tunisien, RTL | **2 langues** : arabe tunisien (RTL) et français, pour l'interface et tout le contenu (l'anglais a été retiré) | Fait |
| 22 | Design | style 2010 (maquette) | charte (palette, Tajawal) | même palette et police, style modernisé : rayons plus grands, ombres douces, dégradé de marque du logo, barre d'onglets flottante | Fait |
