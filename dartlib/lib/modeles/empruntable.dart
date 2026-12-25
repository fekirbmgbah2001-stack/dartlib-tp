/// Contrat des documents que l'on peut emprunter.
abstract interface class Empruntable {
  void emprunter();
  void rendre();
  bool get estDisponible;
}
