// Valeurs attendues calculées avec le code du site web (frontend/js/orient.js)
// sur les mêmes données : l'app mobile doit donner exactement les mêmes résultats.
import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/models/academic_profile.dart';
import 'package:khotwa_tn/models/enums.dart';
import 'package:khotwa_tn/models/specialty.dart';
import 'package:khotwa_tn/services/admission_estimator.dart';
import 'package:khotwa_tn/services/fg_calculator.dart';
import 'package:khotwa_tn/services/specialty_search_service.dart';

import 'helpers.dart';

void main() {
  final catalog = loadCatalog();
  const fg = FGCalculator();
  const grades = {
    'MG': 14.5, 'M': 15.0, 'SP': 13.0, 'SVT': 12.0, 'F': 11.0, 'Ang': 16.0, 'AR': 12.0, 'PH': 10.0,
  };
  final maths = catalog.section(BacSection.maths);

  BacProfile bacProfile() => BacProfile(
        section: BacSection.maths,
        region: 'ariana',
        grades: fg.toSubjectGrades(maths, grades),
        fg: fg.calculate(maths, grades),
        updatedAt: DateTime(2026),
      );

  Specialty spec(String id) => catalog.specialties.firstWhere((s) => s.id == id);

  final bac = BacAdmissionEstimator(sections: catalog.sections, regions: catalog.regions);
  final prepa = PrepaAdmissionEstimator();

  group('FGCalculator', () {
    test('FG section maths = 140.5 (comme le site)', () {
      expect(fg.calculate(maths, grades), 140.5);
    });

    test('note manquante ou hors 0–20 détectée', () {
      expect(fg.firstInvalid(maths, {...grades, 'M': 21.0}), 'M');
      expect(fg.firstInvalid(maths, {...grades}..remove('PH')), 'PH');
      expect(fg.firstInvalid(maths, grades), isNull);
    });
  });

  group('BacAdmissionEstimator', () {
    test('10301 : bonus 7 %, T 150.34, écart -6.58 → صعيب', () {
      final m = bac.estimate(bacProfile(), spec('10301'));
      expect(m.studentScore, 150.34);
      expect(m.margin, -6.58);
      expect(m.bonusApplied, isTrue);
      expect(m.chance, AdmissionChance.unlikely);
    });

    test('10309 : écart +2.52 → ممكن برشا', () {
      final m = bac.estimate(bacProfile(), spec('10309'));
      expect(m.margin, 2.52);
      expect(m.chance, AdmissionChance.probable);
    });

    test('10306 : écart +18.75 → مضمون', () {
      expect(bac.estimate(bacProfile(), spec('10306')).chance, AdmissionChance.sure);
    });

    test('10601 : sans bonus, écart +0.7 → مش مضمون', () {
      final m = bac.estimate(bacProfile(), spec('10601'));
      expect(m.bonusApplied, isFalse);
      expect(m.studentScore, 168.5);
      expect(m.chance, AdmissionChance.uncertain);
    });

    test('section non acceptée → notEligible', () {
      final lettres = BacProfile(
        section: BacSection.lettres,
        region: 'tunis',
        grades: const [],
        fg: 0,
        updatedAt: DateTime(2026),
      );
      expect(bac.estimate(lettres, spec('40801')).issue, MatchIssue.notEligible);
    });
  });

  group('PrepaAdmissionEstimator', () {
    PrepaProfile p(int rank) =>
        PrepaProfile(track: PrepaTrack.mp, rank: rank, concoursYear: 2026, updatedAt: DateTime(2026));

    test('EPT (dernier admis MP #43) : seuils 80 / 100 / 115 %', () {
      expect(prepa.estimate(p(30), spec('ept')).chance, AdmissionChance.sure);
      expect(prepa.estimate(p(40), spec('ept')).chance, AdmissionChance.probable);
      expect(prepa.estimate(p(48), spec('ept')).chance, AdmissionChance.uncertain);
      expect(prepa.estimate(p(60), spec('ept')).chance, AdmissionChance.unlikely);
    });

    test('pas de places MP → notEligible', () {
      expect(prepa.estimate(p(30), spec('enit-techniques-avancees')).issue, MatchIssue.notEligible);
    });
  });

  group('SpecialtySearchService', () {
    final search = SpecialtySearchService(
      specialties: catalog.specialties,
      bacEstimator: bac,
      prepaEstimator: prepa,
    );

    test('tri par probabilité puis marge, filtre par probabilité', () {
      final all = search.search(const SpecialtyFilter(domainCode: 'ges'), bacProfile());
      final chances = all.where((m) => m.chance != null).map((m) => m.chance!.index).toList();
      expect(chances, [...chances]..sort());
      final sure = search.search(
          const SpecialtyFilter(domainCode: 'ges', chance: AdmissionChance.sure), bacProfile());
      expect(sure.every((m) => m.chance == AdmissionChance.sure), isTrue);
    });

    test('filtre région', () {
      final r = search.search(const SpecialtyFilter(domainCode: 'san', region: 'monastir'), bacProfile());
      expect(r.map((m) => m.specialty.id), ['40801']);
    });

    test('sans domaine : toutes les spécialités du statut', () {
      final all = search.search(const SpecialtyFilter(), bacProfile());
      final bacCount = catalog.specialties.where((s) => s.target == StudyStatus.bac).length;
      expect(all.length, bacCount);
    });

    test('recherche par texte, sans accents ni majuscules', () {
      final r = search.search(const SpecialtyFilter(query: 'medecine monastir'), bacProfile());
      expect(r.map((m) => m.specialty.id), ['40801']);
      expect(search.search(const SpecialtyFilter(query: 'xyz introuvable'), bacProfile()), isEmpty);
    });
  });
}
