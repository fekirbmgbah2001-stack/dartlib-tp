import 'dart:io';

import 'package:biblio_utils/biblio_utils.dart' as biblio;
import 'package:dartlib/config.dart';
import 'package:dartlib/demos.dart';
import 'package:dartlib/exceptions.dart';
import 'package:dartlib/modeles/adherent.dart';
import 'package:dartlib/modeles/bibliotheque.dart';
import 'package:dartlib/modeles/document.dart';
import 'package:dartlib/modeles/dvd.dart';
import 'package:dartlib/modeles/empruntable.dart';
import 'package:dartlib/modeles/genre.dart';
import 'package:dartlib/modeles/livre.dart';
import 'package:dartlib/modeles/magazine.dart';
import 'package:dartlib/outils.dart';
import 'package:dartlib/persistance.dart';
import 'package:dartlib/resultat.dart';
import 'package:intl/intl.dart';

final DateFormat formatDate = DateFormat('dd/MM/yyyy');

Future<void> main(List<String> args) async {
  print('=-- Bienvenue dans DartLib =--');
  print('$nomMediatheque, démarrage le ${formatDate.format(dateDemarrage)}');

  final bibliotheque = Bibliotheque()
    ..ajouterAdherent(Adherent('A001', 'Jean Exemple'))
    ..ajouterAdherent(Adherent('A002', 'Adhérent A002'));
  await chargerCatalogue(bibliotheque);

  // Démonstrations des parties 2 à 9 : dart run dartlib --demo
  if (args.contains('--demo')) {
    // Partie 2 : variables, types et opérateurs.
    print('\n--- Partie 2 : variables et opérateurs ---');
    int quantite = 5;
    double prix = 1500.5;
    String libelle = 'Carte de membre';
    bool actif = true;
    var ville = 'Ville Exemple';
    dynamic divers = 42;
    print('$libelle : $quantite x $prix = ${quantite * prix} GNF');
    print('Actif : $actif, ville : $ville, divers : $divers');
    divers = 'maintenant un texte';
    print('divers : $divers');

    const joursEmprunt = 17;
    final joursRetard = joursEmprunt - dureeMaxEmprunt;
    print('Jours de retard : $joursRetard');
    print('Pénalité : ${joursRetard * penaliteParJour} GNF');
    print('Semaines complètes : ${joursRetard ~/ 7}');
    print('Jours restants : ${joursRetard % 7}');

    for (final (nb, impayee) in [(0, false), (2, true), (3, false)]) {
      final peut = nb < maxEmprunts && !impayee;
      print('$nb emprunt(s), impayé : $impayee -> peut emprunter : $peut');
    }

    demoControles();
    demoFonctions();

    // Partie 4 : fonction anonyme et lambda.
    // ignore: prefer_function_declarations_over_variables
    var appliquerRemise =(double montant, double taux) {
      return montant * (1 - taux);
    };
    print('Après remise : ${appliquerRemise(10000, 0.2)}');
    appliquerATous([1000, 2500], (m) => m * 1.10);

    demoCollections();
    demoTypes(bibliotheque);
    await demoAsynchrone();
  }

  await lancerMenu(bibliotheque);
}

/// Lit une ligne ; renvoie une chaîne vide si l'entrée est fermée.
String lire(String invite) {
  stdout.write(invite);
  return stdin.readLineSync()?.trim() ?? '';
}

/// Redemande la saisie tant qu'elle n'est pas un nombre.
int lireEntier(String invite) {
  while (true) {
    stdout.write(invite);
    final ligne = stdin.readLineSync();
    if (ligne == null) throw const FormatException('Saisie interrompue');
    final valeur = int.tryParse(ligne.trim());
    if (valeur != null) return valeur;
    print('Veuillez saisir un nombre.');
  }
}

Future<void> lancerMenu(Bibliotheque bibliotheque) async {
  int? choix;
  do {
    print('''

===== DartLib =====
1. Lister les documents
2. Ajouter un document
3. Emprunter un document
4. Rendre un document
5. Statistiques
6. Exporter en JSON
0. Quitter''');
    stdout.write('Votre choix : ');
    final saisie = stdin.readLineSync();
    // Entrée fermée (Ctrl+D) : on quitte au lieu de boucler sans fin.
    choix = saisie == null ? 0 : int.tryParse(saisie.trim());

    switch (choix) {
      case 1:
        lister(bibliotheque);
      case 2:
        ajouterDocument(bibliotheque);
      case 3:
        emprunter(bibliotheque);
      case 4:
        rendre(bibliotheque);
      case 5:
        statistiques(bibliotheque);
      case 6:
        try {
          await exporterCatalogue(bibliotheque);
          print('Catalogue exporté dans $cheminCatalogue');
        } on FileSystemException catch (e) {
          print('Export impossible : ${e.message}');
        }
      case 0:
        print('Au revoir !');
      default:
        print('Choix invalide');
    }
  } while (choix != 0);
}

/// Liste triée par genre, puis année, puis titre (bonus).
void lister(Bibliotheque bibliotheque) {
  if (bibliotheque.documents.isEmpty) {
    print('Le catalogue est vide.');
    return;
  }
  int rang(Document d) => d is Livre ? d.genre.index : Genre.values.length;
  final tries = bibliotheque.documents.toList()
    ..sort((a, b) {
      var r = rang(a).compareTo(rang(b));
      if (r == 0) r = a.annee.compareTo(b.annee);
      if (r == 0) r = a.titre.compareTo(b.titre);
      return r;
    });
  for (final d in tries) {
    final Object objet = d;
    final etat = objet is Empruntable
        ? (objet.estDisponible ? 'disponible' : 'emprunté')
        : 'consultation sur place';
    print('${d.description()} - $etat');
  }
}

void ajouterDocument(Bibliotheque bibliotheque) {
  try {
    final type = lireEntier('Type (1 = livre, 2 = magazine, 3 = DVD) : ');
    if (type < 1 || type > 3) {
      afficherResultat(Echec('type inconnu'));
      return;
    }
    final titre = lire('Titre : ').capitaliser();
    final annee = lireEntier('Année : ');
    if (titre.isEmpty || !Document.anneeValide(annee)) {
      afficherResultat(Echec('titre vide ou année hors limites'));
      return;
    }
    var code = genererCodeDocument();
    while (bibliotheque.contient(code)) {
      code = genererCodeDocument();
    }

    final Document document;
    if (type == 1) {
      final auteur = lire('Auteur : ');
      final pages = lireEntier('Nombre de pages : ');
      for (final g in Genre.values) {
        print('${g.index + 1}. ${libelleGenre(g)}');
      }
      final numero = lireEntier('Genre : ');
      if (pages <= 0 || numero < 1 || numero > Genre.values.length) {
        afficherResultat(Echec('pages ou genre invalide'));
        return;
      }
      document = Livre(code, titre, annee, auteur, pages,
          genre: Genre.values[numero - 1]);
    } else if (type == 2) {
      document = Magazine(code, titre, annee, lireEntier('Numéro : '));
    } else {
      document = Dvd(code, titre, annee, lireEntier('Durée (min) : '));
    }
    bibliotheque.ajouter(document);
    afficherResultat(Succes('document ajouté avec le code $code'));
  } on FormatException catch (e) {
    afficherResultat(Echec(e.message));
  }
}

void emprunter(Bibliotheque bibliotheque) {
  try {
    final id = lire('Identifiant adhérent (ex. A001) : ');
    final code = lire('Code du document : ');
    final emprunt = bibliotheque.emprunter(id, code);
    bibliotheque.trouverAdherent(id).notifier(
          'emprunt le ${formatDate.format(emprunt.date)}, retour prévu le '
          '${formatDate.format(emprunt.retourPrevu)}',
        );
  } on DocumentIntrouvableException catch (e) {
    print('Aucun document avec le code « ${e.code} ».');
  } on AdherentInconnuException catch (e) {
    print('Adhérent « ${e.id} » inconnu.');
  } on LimiteEmpruntsException catch (e) {
    print('${e.idAdherent} a déjà $maxEmprunts emprunts en cours.');
  } on EmpruntException catch (e) {
    print('Emprunt impossible : ${e.message}.');
  } catch (e) {
    print('Erreur inattendue : $e');
  } finally {
    print('--- opération terminée ---');
  }
}

void rendre(Bibliotheque bibliotheque) {
  try {
    final id = lire('Identifiant adhérent : ');
    final code = lire('Code du document : ');
    final emprunt = bibliotheque.rendre(id, code);
    final jours = DateTime.now().difference(emprunt.date).inDays;
    print('Document rendu après $jours jour(s).');
    if (estEnRetard(jours)) {
      final penalite = biblio.calculerPenalite(
        jours - dureeMaxEmprunt,
        tarif: penaliteParJour,
      );
      print('Pénalité : $penalite GNF');
    }
  } on DocumentIntrouvableException catch (e) {
    print('Aucun document avec le code « ${e.code} ».');
  } on AdherentInconnuException catch (e) {
    print('Adhérent « ${e.id} » inconnu.');
  } on EmpruntException catch (e) {
    print('Retour impossible : ${e.message}.');
  } catch (e) {
    print('Erreur inattendue : $e');
  } finally {
    print('--- opération terminée ---');
  }
}

void statistiques(Bibliotheque bibliotheque) {
  final documents = bibliotheque.documents;
  final livres = documents.whereType<Livre>().toList();
  print('Livres : ${livres.length}');
  print('Magazines : ${documents.whereType<Magazine>().length}');
  print('DVD : ${documents.whereType<Dvd>().length}');

  final empruntables = documents.whereType<Empruntable>().toList();
  if (empruntables.isNotEmpty) {
    final pris = empruntables.where((e) => !e.estDisponible).length;
    final taux = 100 * pris / empruntables.length;
    print('Taux d\'emprunt : ${taux.toStringAsFixed(1)} %');
  }

  print('Livres par genre :');
  for (final g in Genre.values) {
    print('  ${libelleGenre(g)} : ${livres.where((l) => l.genre == g).length}');
  }

  final parAuteur = <String, int>{};
  for (final l in livres) {
    parAuteur[l.auteur] = (parAuteur[l.auteur] ?? 0) + 1;
  }
  final classement = parAuteur.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  print('Top 3 des auteurs :');
  for (final e in classement.take(3)) {
    print('  ${e.key} : ${e.value}');
  }

  if (livres.isNotEmpty) {
    final pages = livres.map((l) => l.nbPages).toList();
    print('Total des pages : ${totalPages(pages)}');
    print('Écart-type des pages : ${ecartType(pages).toStringAsFixed(1)}');
    print('Plus grand nombre de pages : ${plusGrande(pages)}');
  }

  for (final a in bibliotheque.adherents) {
    print('${a.id} : ${a.nbEmprunts} emprunt(s) en cours, '
        '${niveauLecteur(a.nbEmprunts)}');
  }
}
