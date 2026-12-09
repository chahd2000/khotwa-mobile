import 'package:flutter/material.dart';

import '../../models/enums.dart';

/// Palette de Khotwa. Chaque couleur garde un seul sens dans toute l'app.
class AppColors {
  AppColors._();

  /// Textes et titres.
  static const navy = Color(0xFF1D3557);

  /// Actions principales.
  static const blue = Color(0xFF457B9D);

  /// Accent de marque (dégradé du logo), seulement dans les dégradés.
  static const cyan = Color(0xFF3BB4D0);

  /// Fond doux (menthe).
  static const mint = Color(0xFFEAF3EF);

  /// Fait, progression.
  static const green = Color(0xFF10B981);

  /// Urgent, déconnexion, suppression.
  static const red = Color(0xFFE63946);

  /// Accents (conseil de la semaine, points).
  static const amber = Color(0xFFF59E0B);

  // Neutres
  static const background = Color(0xFFF5F8F7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF1F6F4);
  static const line = Color(0xFFE5ECE9);
  static const muted = Color(0xFF5E7180);
  static const faint = Color(0xFF94A5B0);

  // Teintes douces (fonds de pastilles et d'icônes)
  static const greenSoft = Color(0xFFDDF7EC);
  static const greenText = Color(0xFF047857);
  static const amberSoft = Color(0xFFFFF4DB);
  static const amberText = Color(0xFF9A5B00);
  static const blueSoft = Color(0xFFE6F0F6);
  static const redSoft = Color(0xFFFDE9EA);
  static const greySoft = Color(0xFFEEF2F4);

  static const brandGradient = LinearGradient(
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
    colors: [navy, blue, cyan],
    stops: [0, 0.65, 1],
  );

  static const shadow = [
    BoxShadow(color: Color(0x0F1D3557), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Couleur d'une probabilité d'affectation.
  /// « صعيب » reste en gris pour que le rouge ne signifie que « urgent ».
  static Color chance(AdmissionChance c) => switch (c) {
        AdmissionChance.sure => green,
        AdmissionChance.probable => blue,
        AdmissionChance.uncertain => amber,
        AdmissionChance.unlikely => faint,
      };

  static Color chanceSoft(AdmissionChance c) => switch (c) {
        AdmissionChance.sure => greenSoft,
        AdmissionChance.probable => blueSoft,
        AdmissionChance.uncertain => amberSoft,
        AdmissionChance.unlikely => greySoft,
      };

  static Color chanceText(AdmissionChance c) => switch (c) {
        AdmissionChance.sure => greenText,
        AdmissionChance.probable => blue,
        AdmissionChance.uncertain => amberText,
        AdmissionChance.unlikely => muted,
      };
}
