import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/services/chat_service.dart';

void main() {
  test('un message de la table chat_messages est bien lu', () {
    final m = ChatMessage.fromRow({
      'role': 'bot',
      'text': 'Pièces à préparer :',
      'links': [
        {'title': 'Ministère de l\'Intérieur', 'url': 'https://www.interieur.gov.tn'},
      ],
      'chips': ['Papiers bourse', 'Sites officiels'],
    });
    expect(m.fromUser, isFalse);
    expect(m.links.single.url, 'https://www.interieur.gov.tn');
    expect(m.chips, hasLength(2));
  });

  test('un message de l\'étudiant sans liens', () {
    final m = ChatMessage.fromRow({'role': 'user', 'text': 'papiers bourse', 'links': null, 'chips': null});
    expect(m.fromUser, isTrue);
    expect(m.links, isEmpty);
    expect(m.chips, isEmpty);
  });
}
