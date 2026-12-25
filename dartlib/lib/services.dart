import 'exceptions.dart';
import 'modeles/adherent.dart';
import 'modeles/livre.dart';

/// Simule le chargement du catalogue depuis un serveur.
Future<List<Livre>> chargerCatalogueDistant() async {
  await Future<void>.delayed(const Duration(seconds: 2));
  return [
    Livre('DOC-9001', 'Le Fleuve Exemple', 2001, 'Auteur A', 220),
    Livre('DOC-9002', 'Algorithmes fictifs', 2018, 'Auteur B', 410),
    Livre('DOC-9003', 'Contes inventés', 1995, 'Auteur C', 96),
  ];
}

/// Vérifie qu'un adhérent existe sur le serveur.
Future<Adherent> verifierAdherent(String id) async {
  await Future<void>.delayed(const Duration(seconds: 1));
  const connus = {'A001': 'Jean Exemple', 'A002': 'Adhérent A002'};
  final nom = connus[id];
  if (nom == null) throw AdherentInconnuException(id);
  return Adherent(id, nom);
}

/// Simule le comptage des exemplaires d'un site.
Future<int> compterExemplaires(String site, int delai) async {
  await Future<void>.delayed(Duration(seconds: delai));
  final nombre = delai * 10;
  print('$site : $nombre exemplaires');
  return nombre;
}

/// Émet chaque seconde un message par emprunt en retard.
Stream<String> notificationsRetard() async* {
  const retards = {'DOC-9001': 3, 'DOC-9002': 10, 'DOC-9003': 9};
  for (final entree in retards.entries) {
    await Future<void>.delayed(const Duration(seconds: 1));
    yield '${entree.key} en retard de ${entree.value} jour(s)';
  }
}

/// Délègue au flux des retards avec yield*.
Stream<String> toutesNotifications() async* {
  yield 'Début';
  yield* notificationsRetard();
  yield 'Fin';
}

/// Extrait le nombre de jours d'une notification de retard.
int joursDeRetard(String message) {
  final trouve = RegExp(r'de (\d+) jour').firstMatch(message);
  return trouve == null ? 0 : int.parse(trouve.group(1)!);
}
