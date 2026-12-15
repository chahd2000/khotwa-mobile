/// Paramètres métier configurables de Khotwa.
///
/// Tous les seuils et délais sont regroupés ici pour pouvoir les ajuster
/// sans toucher à la logique (cahier des charges : « seuils à définir,
/// configurables »). Les valeurs viennent du site web (frontend/js/orient.js)
/// et du flux validé (code e-mail).
class AppConfig {
  AppConfig._();

  // ---- Code de confirmation par e-mail (hypothèses à confirmer) ----
  static const int codeLength = 6;
  static const Duration codeValidity = Duration(minutes: 5);
  static const int codeMaxAttempts = 3;
  static const Duration resendDelay = Duration(seconds: 60);

  /// Durée pendant laquelle une inscription en attente reste valable.
  static const Duration pendingValidity = Duration(minutes: 30);

  /// Durée d'une session ouverte après validation du code.
  static const Duration sessionValidity = Duration(days: 30);

  // ---- Contenu ----
  /// Date à laquelle les sources officielles ont été vérifiées (docs/SOURCES.md).
  static final DateTime sourcesCheckedAt = DateTime(2026, 12, 10);

  /// Une actualité est « urgente » si sa date limite est dans N jours ou moins.
  static const int urgentWithinDays = 7;

  /// Une notification « date limite » est créée N jours avant.
  static const int deadlineNotifyWithinDays = 14;

  /// Points gagnés quand un article est lu pour la première fois.
  static const int pointsPerArticle = 10;

  // ---- Orientation ----
  static const int maxChoicesBac = 10;
  static const int maxChoicesPrepa = 5;

  /// Bonus géographique (التنفيل الجغرافي) appliqué au score T.
  static const double geoBonusRate = 0.07;

  /// Bac : écart (T - score du dernier orienté) minimum pour chaque niveau.
  static const BacThresholds bacThresholds =
      BacThresholds(sure: 8, probable: 2, uncertain: -4);

  /// Prépa : rapport (rang / rang du dernier admis) maximum pour chaque niveau.
  static const PrepaThresholds prepaThresholds =
      PrepaThresholds(sure: 0.80, probable: 1.00, uncertain: 1.15);
}

class BacThresholds {
  const BacThresholds({
    required this.sure,
    required this.probable,
    required this.uncertain,
  });

  final double sure;
  final double probable;
  final double uncertain;
}

class PrepaThresholds {
  const PrepaThresholds({
    required this.sure,
    required this.probable,
    required this.uncertain,
  });

  final double sure;
  final double probable;
  final double uncertain;
}

/// Horloge injectable : permet de tester les expirations sans attendre.
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now();
