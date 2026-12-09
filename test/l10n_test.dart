import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/l10n/l10n_text.dart';
import 'package:khotwa_tn/l10n/locale_controller.dart';
import 'package:khotwa_tn/l10n/strings.dart';
import 'package:khotwa_tn/data/key_value_store.dart';

import 'helpers.dart';

void main() {
  group('Textes de l\'interface', () {
    test('chaque clé existe dans les 3 langues', () {
      final keys = {for (final m in kStrings.values) ...m.keys};
      for (final lang in ['ar', 'fr', 'en']) {
        final missing = keys.difference(kStrings[lang]!.keys.toSet());
        expect(missing, isEmpty, reason: 'clés manquantes en $lang');
      }
    });

    test('mêmes paramètres {x} dans les 3 langues', () {
      final ph = RegExp(r'\{(\w+)\}');
      Set<String> params(String t) => ph.allMatches(t).map((m) => m.group(1)!).toSet();
      for (final key in kStrings['fr']!.keys) {
        final fr = params(kStrings['fr']![key]!);
        expect(params(kStrings['ar']![key]!), fr, reason: key);
        expect(params(kStrings['en']![key]!), fr, reason: key);
      }
    });

    test('paramètres remplacés', () {
      expect(translate('fr', 'days.left', {'n': 3}), 'Encore 3 jours');
      expect(translate('en', 'days.left', {'n': 3}), '3 days left');
    });

    test('clé inconnue : affichée telle quelle', () {
      expect(translate('en', 'cle.inconnue'), 'cle.inconnue');
    });
  });

  group('Contenu multilingue (L10nText)', () {
    test('une simple chaîne = arabe, repli sur l\'arabe', () {
      final t = L10nText.from('مرحبا');
      expect(t.of('fr'), 'مرحبا');
      expect(t.has('fr'), isFalse);
    });

    test('objet {ar, fr, en}', () {
      final t = L10nText.from({'ar': 'تونس', 'fr': 'Tunis', 'en': 'Tunis'});
      expect(t.of('fr'), 'Tunis');
      expect(t.of('ar'), 'تونس');
    });

    test('les libellés courts des données sont traduits', () {
      final c = loadCatalog();
      for (final s in c.sections) {
        expect(s.name.has('fr') && s.name.has('en'), isTrue, reason: s.name.of('ar'));
      }
      for (final r in c.regions) {
        expect(r.name.has('fr'), isTrue, reason: r.id);
      }
      for (final d in c.documents) {
        expect(d.name.has('en'), isTrue, reason: d.name.of('ar'));
      }
      for (final h in c.help) {
        expect(h.question.has('fr') && h.answer.has('en'), isTrue);
      }
    });
  });

  group('Choix de la langue', () {
    test('aucune langue au premier lancement, puis enregistrée', () async {
      final store = MemoryStore();
      final ctrl = await LocaleController.load(store);
      expect(ctrl.hasChosen, isFalse);
      expect(ctrl.effective, AppLanguage.ar);
      await ctrl.choose(AppLanguage.fr);
      final again = await LocaleController.load(store);
      expect(again.language, AppLanguage.fr);
      expect(again.effective.isRtl, isFalse);
    });
  });
}
