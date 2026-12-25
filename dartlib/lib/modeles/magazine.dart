import 'document.dart';

/// Un magazine ne s'emprunte pas.
class Magazine extends Document {
  final int numero;

  Magazine(String code, String titre, int annee, this.numero)
      : super(code, titre, annee);

  @override
  String description() => 'Magazine [$code] « $titre » n° $numero, $annee';

  @override
  Map<String, dynamic> toMap() => {
        'type': 'magazine',
        ...super.toMap(),
        'numero': numero,
      };
}
