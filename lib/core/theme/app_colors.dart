import 'package:flutter/material.dart';

import '../../models/enums.dart';

/// Palette de Khotwa. Chaque couleur garde un seul sens dans toute l'app.
class AppColors {
  AppColors._();

  /// Textes et titres.
  static const navy = Color(0xFF1D3557);

  /// Actions principales.
  static const blue = Color(0xFF457B9D);

  /// Fond de l'application.
  static const mint = Color(0xFFEAF3EF);

  /// Fait, progression.
  static const green = Color(0xFF10B981);

  /// Urgent, déconnexion, suppression.
  static const red = Color(0xFFE63946);

  /// Accents (conseil de la semaine, points).
  static const amber = Color(0xFFF59E0B);

  // Neutres
  static const surface = Color(0xFFF8FBF9);
  static const line = Color(0xFFE3ECE7);
  static const muted = Color(0xFF6B7F8C);
  static const faint = Color(0xFF8A9AA6);
  static const greenSoft = Color(0xFFD9F7E9);
  static const greenText = Color(0xFF047857);
  static const amberSoft = Color(0xFFFFF3D9);
  static const amberText = Color(0xFFA16207);
  static const blueSoft = Color(0xFFE4EFF5);
  static const redSoft = Color(0xFFFCE8E9);
  static const greySoft = Color(0xFFEEF1F3);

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
}
