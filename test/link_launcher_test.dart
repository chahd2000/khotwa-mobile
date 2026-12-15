import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/core/utils/link_launcher.dart';

void main() {
  test('les liens officiels sont nettoyés avant ouverture', () {
    expect(normalizeLink(' https://www.mes.tn ').toString(), 'https://www.mes.tn');
    expect(normalizeLink('www.defense.tn').toString(), 'https://www.defense.tn');
    expect(normalizeLink('oous.rnu.tn').toString(), 'https://oous.rnu.tn');
    expect(normalizeLink('http://example.tn/page').toString(), 'http://example.tn/page');
  });

  test('un lien vide ou mal écrit est refusé', () {
    expect(normalizeLink(null), isNull);
    expect(normalizeLink('   '), isNull);
    expect(normalizeLink('pas un lien'), isNull);
  });
}
