import 'document.dart';
import 'empruntable.dart';

class Dvd extends Document implements Empruntable {
  /// Durée en minutes.
  final int duree;
  bool _disponible = true;

  Dvd(String code, String titre, int annee, this.duree)
      : super(code, titre, annee);

  @override
  bool get estDisponible => _disponible;

  @override
  void emprunter() => _disponible = false;

  @override
  void rendre() => _disponible = true;

  @override
  String description() => 'DVD [$code] « $titre », $annee, $duree min';

  @override
  Map<String, dynamic> toMap() => {
        'type': 'dvd',
        ...super.toMap(),
        'duree': duree,
      };
}
