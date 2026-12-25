import 'document.dart';
import 'empruntable.dart';
import 'genre.dart';

class Livre extends Document implements Empruntable {
  final String auteur;
  final int nbPages;
  final Genre genre;
  bool _disponible = true;

  Livre(
    String code,
    String titre,
    int annee,
    this.auteur,
    this.nbPages, {
    this.genre = Genre.roman,
  }) : super(code, titre, annee);

  /// Livre de poche : 150 pages, année en cours.
  Livre.poche(String code, String titre, this.auteur)
      : nbPages = 150,
        genre = Genre.roman,
        super(code, titre, DateTime.now().year);

  /// Reconstruction depuis une Map (lecture du JSON).
  Livre.fromMap(Map<String, dynamic> m)
      : auteur = m['auteur'] as String,
        nbPages = m['nbPages'] as int,
        genre = Genre.values.byName(m['genre'] as String),
        super(m['code'] as String, m['titre'] as String, m['annee'] as int);

  @override
  bool get estDisponible => _disponible;

  @override
  void emprunter() => _disponible = false;

  @override
  void rendre() => _disponible = true;

  @override
  String description() => 'Livre [$code] « $titre » de $auteur, $annee, '
      '$nbPages pages, ${libelleGenre(genre)}';

  @override
  Map<String, dynamic> toMap() => {
        'type': 'livre',
        ...super.toMap(),
        'auteur': auteur,
        'nbPages': nbPages,
        'genre': genre.name,
      };
}
