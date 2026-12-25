import 'package:biblio_utils/biblio_utils.dart' as biblio;

import 'catalogue.dart';
import 'config.dart';
import 'exceptions.dart';
import 'modeles/bibliotheque.dart';
import 'modeles/dvd.dart';
import 'modeles/genre.dart';
import 'modeles/livre.dart';
import 'outils.dart';
import 'resultat.dart';
import 'services.dart';

/// Partie 3 : boucles for et while.
void demoControles() {
  print('\n--- Partie 3 : contrôles de flux ---');
  print(niveauLecteur(0));
  print(niveauLecteur(12));

  for (var jour = 1; jour <= 20; jour++) {
    if (jour > dureeMaxEmprunt) break;
    if (jour % 7 == 0) continue; // dimanche
    print('Jour $jour');
  }

  var reste = 8500;
  while (reste > 0) {
    final versement = reste < 2000 ? reste : 2000;
    reste -= versement;
    print('Versement de $versement GNF, reste dû : $reste GNF');
  }
}

/// Partie 4 : appels des fonctions.
void demoFonctions() {
  print('\n--- Partie 4 : fonctions ---');
  print('Pénalité : ${calculerPenalite(3, penaliteParJour)} GNF');
  print(formaterTitre());
  print(formaterTitre(titre: 'dartlib', majuscules: true));
  afficherFiche(code: 'DOC-0001', titre: 'Titre exemple');
  afficherFiche(code: 'DOC-0002', titre: 'Autre titre', annee: 2020);
  print('Total pages : ${totalPages([120, 350, 89])}');
  print('En retard après 17 jours ? ${estEnRetard(17)}');
}

/// Partie 5 : List, Set, Map et itérations.
void demoCollections() {
  print('\n--- Partie 5 : collections ---');
  final List<String> titres = [
    'Le Fleuve',
    'Algorithmique',
    'Contes du soir',
    'Histoire inventée',
    'Dart pas à pas',
    'Zénith',
  ];
  titres.add('Bases de données');
  titres.addAll(['Réseaux', 'Énigmes']);
  titres.remove('Zénith');
  titres.removeAt(0);
  titres.sort();
  print(titres);
  titres.sort((a, b) => b.length.compareTo(a.length));
  print(titres);

  const genres = ['roman', 'histoire', 'jeunesse'];
  // genres.add('poésie'); // Erreur à l'exécution : UnsupportedError,
  // car une liste const ne peut pas être modifiée.
  print(genres);

  final noms = ['Auteur A', 'Auteur B', 'Auteur A', 'Auteur C', 'Auteur B'];
  final Set<String> auteurs = noms.toSet();
  print('Avant : ${noms.length}, après : ${auteurs.length}');
  print('Ajout de « Auteur A » : ${auteurs.add('Auteur A')}'); // false

  final Map<String, int> stock = {'DOC-0001': 3, 'DOC-0002': 1};
  stock['DOC-0003'] = 5;
  stock['DOC-0001'] = 2;
  stock.remove('DOC-0002');
  print('Clés : ${stock.keys}');
  print('Valeurs : ${stock.values}');
  stock.forEach((cle, valeur) {
    print('$cle -> $valeur');
  });

  final List<int> pages = [120, 350, 89, 410, 230, 75];
  for (var i = 0; i < pages.length; i++) {
    print('pages[$i] = ${pages[i]}');
  }
  for (final p in pages) {
    print(p);
  }
  pages.forEach(print);
  print('Plus de 200 pages : ${pages.where((p) => p > 200).toList()}');
  print('Minutes de lecture : ${pages.map((p) => p * 2).toList()}');
  print('Total : ${pages.reduce((a, b) => a + b)}');
}

/// Parties 6 et 8 : polymorphisme, unions et génériques.
void demoTypes(Bibliotheque bibliotheque) {
  print('\n--- Parties 6 et 8 : objets, unions, génériques ---');
  for (final d in bibliotheque.documents) {
    print('${d.description()} (âge : ${d.age} ans)');
  }

  print(bibliotheque.rechercher(2020));
  print(bibliotheque.rechercher('dart'));
  print(bibliotheque.rechercher(Genre.histoire));
  print(bibliotheque.rechercher(3.5));

  print('Frais si perdu : ${EtatDocument.perdu.fraisRemplacement} GNF');

  final livres = Catalogue<Livre>();
  livres.ajouter(Livre.poche('DOC-0100', 'Poche exemple', 'Auteur D'));
  final dvds = Catalogue<Dvd>();
  dvds.ajouter(Dvd('DOC-0200', 'Film exemple', 2015, 95));
  // livres.ajouter(Dvd('DOC-0300', 'Autre film', 2016, 80));
  // Refusé à la compilation : un Dvd n'est pas un Livre.
  print(livres.premier()?.description());
  print(livres.filtrer((l) => l.nbPages < 200).length);
  print(dvds.premier()?.description());
  if (bibliotheque.documents.isNotEmpty) {
    print('Plus récent : ${plusRecent(bibliotheque.documents).titre}');
  }

  afficherResultat(Succes('Démonstration réussie'));
  afficherResultat(Echec('Exemple d\'échec'));

  print('ISBN valide ? ${biblio.isbnValide('9780306406157')}');
  print('Code du package : ${biblio.genererCode('DOC')}');
}

/// Partie 9 : programmation asynchrone.
Future<void> demoAsynchrone() async {
  print('\n--- Partie 9 : asynchrone ---');
  print('Chargement...');
  final livres = await chargerCatalogueDistant();
  for (final l in livres) {
    print(l.description());
  }

  print('\nAppel sans await :');
  final futur = chargerCatalogueDistant()
      .then((liste) => print('${liste.length} livres reçus.'));
  print('Programme continue.');
  await futur;

  try {
    final adherent = await verifierAdherent('A999');
    print(adherent.nom);
  } on AdherentInconnuException catch (e) {
    print('Erreur asynchrone gérée : $e');
  }

  final chrono = Stopwatch()..start();
  final resultats = await Future.wait([
    compterExemplaires('Site A', 1),
    compterExemplaires('Site B', 2),
    compterExemplaires('Site C', 3),
  ]);
  print('Total : ${totalPages(resultats)} exemplaires');
  print('En parallèle : ${chrono.elapsedMilliseconds} ms');

  chrono.reset();
  await compterExemplaires('Site A', 1);
  await compterExemplaires('Site B', 2);
  await compterExemplaires('Site C', 3);
  print('En séquentiel : ${chrono.elapsedMilliseconds} ms');

  await for (final message in toutesNotifications()) {
    print(message);
  }

  print('\nRetards de plus de 7 jours :');
  final graves = notificationsRetard()
      .where((m) => joursDeRetard(m) > 7)
      .map((m) => 'URGENT : $m');
  await for (final message in graves) {
    print(message);
  }
}
