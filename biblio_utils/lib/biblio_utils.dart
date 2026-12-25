/// Utilitaires pour une médiathèque.
library;

import 'dart:math';

/// Pénalité de retard. Lève [ArgumentError] si [joursRetard] est négatif.
double calculerPenalite(int joursRetard, {double tarif = 500}) {
  if (joursRetard < 0) {
    throw ArgumentError.value(joursRetard, 'joursRetard', 'Négatif');
  }
  return joursRetard * tarif;
}

/// Vérifie un ISBN-13 : 13 chiffres, somme pondérée 1-3 multiple de 10.
/// Les tirets et les espaces sont ignorés.
bool isbnValide(String isbn) {
  final chiffres = isbn.replaceAll(RegExp(r'[-\s]'), '');
  if (!RegExp(r'^\d{13}$').hasMatch(chiffres)) return false;
  var somme = 0;
  for (var i = 0; i < 13; i++) {
    somme += int.parse(chiffres[i]) * (i.isEven ? 1 : 3);
  }
  return somme % 10 == 0;
}

/// Génère un code de la forme PREFIXE-XXXX.
String genererCode(String prefixe) {
  if (prefixe.isEmpty) {
    throw ArgumentError.value(prefixe, 'prefixe', 'Vide');
  }
  final nombre = Random().nextInt(10000).toString().padLeft(4, '0');
  return '$prefixe-$nombre';
}
