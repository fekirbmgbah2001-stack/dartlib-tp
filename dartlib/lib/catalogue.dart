import 'modeles/document.dart';

/// Classe générique limitée aux documents.
class Catalogue<T extends Document> {
  final List<T> _elements = [];

  void ajouter(T e) => _elements.add(e);

  List<T> filtrer(bool Function(T) critere) =>
      _elements.where(critere).toList();

  T? premier() => _elements.isEmpty ? null : _elements.first;
}

/// Document le plus récent d'une liste non vide.
T plusRecent<T extends Document>(List<T> docs) =>
    docs.reduce((a, b) => b.annee > a.annee ? b : a);
