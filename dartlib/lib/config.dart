/// Nom de la médiathèque.
const String nomMediatheque = 'Médiathèque Centrale';

/// Durée maximale d'un emprunt, en jours.
const int dureeMaxEmprunt = 14;

/// Nombre maximal d'emprunts simultanés par adhérent.
const int maxEmprunts = 3;

/// Pénalité par jour de retard, en GNF.
const double penaliteParJour = 500.0;

/// Date et heure de démarrage du programme (connue seulement à l'exécution).
final DateTime dateDemarrage = DateTime.now();
