import '../exceptions.dart';
import 'adherent.dart';
import 'document.dart';
import 'empruntable.dart';
import 'genre.dart';
import 'livre.dart';

/// Gère les documents, les adhérents et les emprunts.
class Bibliotheque {
  final Map<String, Document> _documents = {};
  final Map<String, Adherent> _adherents = {};

  List<Document> get documents => List.unmodifiable(_documents.values);

  List<Adherent> get adherents => List.unmodifiable(_adherents.values);

  bool contient(String code) => _documents.containsKey(code);

  void ajouter(Document d) => _documents[d.code] = d;

  void ajouterAdherent(Adherent a) => _adherents[a.id] = a;

  Adherent trouverAdherent(String id) =>
      _adherents[id] ?? (throw AdherentInconnuException(id));

  Document trouverDocument(String code) =>
      _documents[code] ?? (throw DocumentIntrouvableException(code));

  List<Document> rechercherParTitre(String texte) => _documents.values
      .where((d) => d.titre.toLowerCase().contains(texte.toLowerCase()))
      .toList();

  Emprunt emprunter(String idAdherent, String codeDocument) {
    final adherent = trouverAdherent(idAdherent);
    final Object document = trouverDocument(codeDocument);
    if (document is! Empruntable) {
      throw EmpruntException('$codeDocument n\'est pas empruntable');
    }
    if (!document.estDisponible) {
      throw EmpruntException('$codeDocument est déjà emprunté');
    }
    if (!adherent.peutEmprunter()) {
      throw LimiteEmpruntsException(idAdherent);
    }
    document.emprunter();
    adherent.ajouterEmprunt(codeDocument);
    return adherent.chercherEmprunt(codeDocument)!;
  }

  /// Rend un document et renvoie l'emprunt clôturé.
  Emprunt rendre(String idAdherent, String codeDocument) {
    final adherent = trouverAdherent(idAdherent);
    final Object document = trouverDocument(codeDocument);
    final emprunt = adherent.chercherEmprunt(codeDocument);
    if (emprunt == null || document is! Empruntable) {
      throw EmpruntException('$idAdherent n\'a pas emprunté $codeDocument');
    }
    document.rendre();
    adherent.retirerEmprunt(codeDocument);
    return emprunt;
  }

  /// Type d'union avec dynamic / is.
  String rechercher(dynamic critere) {
    final Iterable<Document> resultats;
    if (critere is int) {
      resultats = _documents.values.where((d) => d.annee == critere);
    } else if (critere is String) {
      resultats = rechercherParTitre(critere);
    } else if (critere is Genre) {
      resultats = _documents.values
          .whereType<Livre>()
          .where((l) => l.genre == critere);
    } else {
      return 'Critère non supporté';
    }
    if (resultats.isEmpty) return 'Aucun résultat';
    return resultats.map((d) => d.description()).join('\n');
  }
}
