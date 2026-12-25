/// Type d'union : résultat d'une opération.
sealed class Resultat {}

class Succes extends Resultat {
  final String message;
  Succes(this.message);
}

class Echec extends Resultat {
  final String raison;
  Echec(this.raison);
}

/// Le switch est exhaustif : oublier un cas provoque une erreur de compilation.
void afficherResultat(Resultat r) {
  switch (r) {
    case Succes(:final message):
      print('Succès : $message');
    case Echec(:final raison):
      print('Échec : $raison');
  }
}
