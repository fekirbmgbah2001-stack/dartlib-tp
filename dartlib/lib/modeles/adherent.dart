import '../config.dart';

/// Mixin (bonus) : ajoute la possibilité de recevoir des notifications.
mixin Notifiable {
  String get nom;

  void notifier(String message) => print('[Pour $nom] $message');
}

/// Un emprunt en cours.
class Emprunt {
  final String codeDocument;
  final DateTime date;

  Emprunt(this.codeDocument, this.date);

  DateTime get retourPrevu => date.add(const Duration(days: dureeMaxEmprunt));
}

class Adherent with Notifiable {
  final String id;

  @override
  final String nom;

  final List<Emprunt> _emprunts = [];

  Adherent(this.id, this.nom);

  int get nbEmprunts => _emprunts.length;

  List<Emprunt> get emprunts => List.unmodifiable(_emprunts);

  bool peutEmprunter() => nbEmprunts < maxEmprunts;

  void ajouterEmprunt(String code) =>
      _emprunts.add(Emprunt(code, DateTime.now()));

  Emprunt? chercherEmprunt(String code) {
    for (final e in _emprunts) {
      if (e.codeDocument == code) return e;
    }
    return null;
  }

  void retirerEmprunt(String code) =>
      _emprunts.removeWhere((e) => e.codeDocument == code);
}
