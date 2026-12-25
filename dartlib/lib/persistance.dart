import 'dart:convert';
import 'dart:io';

import 'modeles/bibliotheque.dart';
import 'modeles/document.dart';
import 'modeles/dvd.dart';
import 'modeles/livre.dart';
import 'modeles/magazine.dart';

const String cheminCatalogue = 'data/catalogue.json';

/// Vérifie la présence et le type d'un champ lu dans le JSON.
T _champ<T>(Map<String, dynamic> m, String cle) {
  final valeur = m[cle];
  if (valeur is T) return valeur;
  throw FormatException('Champ « $cle » absent ou invalide');
}

/// Reconstruit un document à partir d'une Map.
Document documentDepuisMap(Map<String, dynamic> m) {
  final code = _champ<String>(m, 'code');
  final titre = _champ<String>(m, 'titre');
  final annee = _champ<int>(m, 'annee');
  if (!Document.anneeValide(annee)) {
    throw FormatException('Année invalide pour $code');
  }
  switch (m['type']) {
    case 'livre':
      _champ<String>(m, 'auteur');
      _champ<int>(m, 'nbPages');
      final genre = _champ<String>(m, 'genre');
      if (!_genreConnu(genre)) {
        throw FormatException('Genre inconnu : $genre');
      }
      return Livre.fromMap(m);
    case 'magazine':
      return Magazine(code, titre, annee, _champ<int>(m, 'numero'));
    case 'dvd':
      return Dvd(code, titre, annee, _champ<int>(m, 'duree'));
    default:
      throw FormatException('Type de document inconnu pour $code');
  }
}

bool _genreConnu(String nom) =>
    const ['roman', 'scienceFiction', 'histoire', 'informatique', 'jeunesse']
        .contains(nom);

/// Écrit le catalogue en JSON.
Future<void> exporterCatalogue(Bibliotheque bibliotheque) async {
  final donnees = bibliotheque.documents.map((d) => d.toMap()).toList();
  final fichier = File(cheminCatalogue);
  await fichier.parent.create(recursive: true);
  await fichier.writeAsString(jsonEncode(donnees));
}

/// Recharge le catalogue s'il existe ; sinon la bibliothèque reste vide.
Future<void> chargerCatalogue(Bibliotheque bibliotheque) async {
  final fichier = File(cheminCatalogue);
  if (!await fichier.exists()) return;
  try {
    final donnees = jsonDecode(await fichier.readAsString());
    if (donnees is! List) {
      throw const FormatException('Une liste était attendue');
    }
    // Tout est converti avant l'ajout : pas de chargement partiel.
    final documents = <Document>[];
    for (final element in donnees) {
      if (element is! Map<String, dynamic>) {
        throw const FormatException('Un objet était attendu');
      }
      documents.add(documentDepuisMap(element));
    }
    documents.forEach(bibliotheque.ajouter);
  } on FormatException catch (e) {
    print('Fichier corrompu (${e.message}) : catalogue vide.');
  } on FileSystemException catch (e) {
    print('Lecture impossible (${e.message}) : catalogue vide.');
  }
}
