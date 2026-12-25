/// Document générique de la médiathèque.
abstract class Document {
  final String _code;
  String titre;
  int _annee;

  Document(String code, this.titre, int annee)
      : _code = code,
        _annee = _verifierAnnee(annee);

  /// Une année valide est comprise entre 1450 et l'année en cours.
  static bool anneeValide(int annee) =>
      annee >= 1450 && annee <= DateTime.now().year;

  static int _verifierAnnee(int annee) {
    if (!anneeValide(annee)) {
      throw ArgumentError.value(annee, 'annee', 'Année invalide');
    }
    return annee;
  }

  String get code => _code;

  int get annee => _annee;

  set annee(int valeur) => _annee = _verifierAnnee(valeur);

  /// Nombre d'années depuis la parution.
  int get age => DateTime.now().year - _annee;

  String description();

  /// Conversion pour l'export JSON.
  Map<String, dynamic> toMap() => {
        'code': code,
        'titre': titre,
        'annee': annee,
      };
}
