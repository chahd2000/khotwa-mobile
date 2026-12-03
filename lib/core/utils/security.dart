import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hachage SHA-256 d'un texte, résultat en hexadécimal.
String sha256Hex(String input) => sha256.convert(utf8.encode(input)).toString();

/// Hachage d'un mot de passe avec un sel propre à l'utilisateur.
///
/// Suffisant pour le mode local du prototype. Avec Firebase, c'est
/// Firebase Authentication qui gère les mots de passe.
String hashPassword(String password, String salt) {
  var h = '$salt:$password';
  for (var i = 0; i < 10000; i++) {
    h = sha256Hex(h);
  }
  return h;
}

/// Comparaison en temps constant (évite de révéler où les chaînes diffèrent).
bool constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

/// Jeton aléatoire en hexadécimal (sel, jeton de session).
String randomToken(Random random, [int bytes = 16]) {
  final b = StringBuffer();
  for (var i = 0; i < bytes; i++) {
    b.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return b.toString();
}

/// Code numérique à [length] chiffres (peut commencer par 0).
String randomDigits(Random random, int length) {
  final b = StringBuffer();
  for (var i = 0; i < length; i++) {
    b.write(random.nextInt(10));
  }
  return b.toString();
}
