// Valeur attendue calculée avec le code du site web (frontend/js/orient.js)
// sur les mêmes données : l'app mobile doit donner exactement le même FG.
import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/services/fg_calculator.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalog();
  const fg = FGCalculator();
  const grades = {
    'MG': 14.5, 'M': 15.0, 'SP': 13.0, 'SVT': 12.0, 'F': 11.0, 'Ang': 16.0, 'AR': 12.0, 'PH': 10.0,
  };
  final maths = catalog.section(BacSection.maths);

  test('FG section maths = 140.5 (comme le site)', () {
    expect(fg.calculate(maths, grades), 140.5);
  });

  test('note manquante ou hors 0–20 détectée', () {
    expect(fg.firstInvalid(maths, {...grades, 'M': 21.0}), 'M');
    expect(fg.firstInvalid(maths, {...grades}..remove('PH')), 'PH');
    expect(fg.firstInvalid(maths, grades), isNull);
  });

  test('les 7 sections du Bac sont chargées', () {
    expect(catalog.sections.map((s) => s.section).toSet(), BacSection.values.toSet());
  });

  test('SubjectGrade garde le coefficient FG', () {
    final g = fg.toSubjectGrades(maths, grades);
    expect(g.firstWhere((x) => x.subject == 'MG').coefficient, 4);
    expect(g.firstWhere((x) => x.subject == 'AR').coefficient, 0, reason: 'AR ne compte pas dans le FG maths');
  });
}
