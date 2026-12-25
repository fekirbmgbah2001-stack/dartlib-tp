/// Emprunt ou retour impossible.
class EmpruntException implements Exception {
  final String message;
  EmpruntException(this.message);

  @override
  String toString() => 'EmpruntException: $message';
}

/// Aucun document ne correspond au code demandé.
class DocumentIntrouvableException implements Exception {
  final String code;
  DocumentIntrouvableException(this.code);

  @override
  String toString() => 'DocumentIntrouvableException: $code';
}

/// L'adhérent a atteint le nombre maximal d'emprunts.
class LimiteEmpruntsException implements Exception {
  final String idAdherent;
  LimiteEmpruntsException(this.idAdherent);

  @override
  String toString() => 'LimiteEmpruntsException: $idAdherent';
}

/// Identifiant d'adhérent inconnu.
class AdherentInconnuException implements Exception {
  final String id;
  AdherentInconnuException(this.id);

  @override
  String toString() => 'AdherentInconnuException: $id';
}
