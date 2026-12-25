import 'dart:math';

import 'config.dart';

/// Paramètres positionnels : pénalité due pour un retard.
double calculerPenalite(int joursRetard, double tarifJour) =>
    joursRetard > 0 ? joursRetard * tarifJour : 0;

/// Paramètres nommés avec valeurs par défaut.
String formaterTitre({String titre = 'Sans titre', bool majuscules = false}) =>
    majuscules ? titre.toUpperCase() : titre;

/// Paramètres nommés obligatoires, et un paramètre optionnel nullable.
void afficherFiche({required String code, required String titre, int? annee}) {
  print('[$code] $titre (${annee ?? 'année inconnue'})');
}

/// Total des pages d'une liste de livres.
int totalPages(List<int> pagesParLivre) =>
    pagesParLivre.fold<int>(0, (total, pages) => total + pages);

/// Fonction fléchée : l'emprunt dépasse-t-il la durée maximale ?
bool estEnRetard(int joursEmprunt) => joursEmprunt > dureeMaxEmprunt;

/// Fonction d'ordre supérieur : applique [operation] à chaque montant.
void appliquerATous(
  List<double> montants,
  double Function(double) operation,
) {
  for (final montant in montants) {
    print('$montant -> ${operation(montant).toStringAsFixed(2)}');
  }
}

/// Niveau d'un lecteur selon son nombre d'emprunts.
String niveauLecteur(int nbEmprunts) {
  if (nbEmprunts == 0) {
    return 'Nouveau lecteur';
  } else if (nbEmprunts <= 10) {
    return 'Lecteur occasionnel';
  } else if (nbEmprunts <= 50) {
    return 'Lecteur régulier';
  } else {
    return 'Grand lecteur';
  }
}

/// Code aléatoire de la forme DOC-XXXX.
String genererCodeDocument() =>
    'DOC-${Random().nextInt(10000).toString().padLeft(4, '0')}';

/// Écart-type d'une liste de nombres de pages.
double ecartType(List<int> valeurs) {
  if (valeurs.isEmpty) return 0;
  final moyenne = totalPages(valeurs) / valeurs.length;
  var somme = 0.0;
  for (final v in valeurs) {
    somme += pow(v - moyenne, 2);
  }
  return sqrt(somme / valeurs.length);
}

/// Plus grande valeur d'une liste non vide.
int plusGrande(List<int> valeurs) => valeurs.reduce((a, b) => max(a, b));

/// Extension (bonus) : met la première lettre en majuscule.
extension Capitalisation on String {
  String capitaliser() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
