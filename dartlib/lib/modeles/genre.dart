/// Genre d'un livre.
enum Genre { roman, scienceFiction, histoire, informatique, jeunesse }

/// Libellé d'un genre (switch exhaustif, sans default).
String libelleGenre(Genre g) => switch (g) {
      Genre.roman => 'Roman',
      Genre.scienceFiction => 'Science-fiction',
      Genre.histoire => 'Histoire',
      Genre.informatique => 'Informatique',
      Genre.jeunesse => 'Jeunesse',
    };

/// Enum amélioré (bonus) : état d'un document.
enum EtatDocument {
  neuf(0),
  bon(0),
  abime(2000),
  perdu(25000);

  const EtatDocument(this.fraisRemplacement);

  final int fraisRemplacement;
}
