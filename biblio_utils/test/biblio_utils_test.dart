import 'package:biblio_utils/biblio_utils.dart';
import 'package:test/test.dart';

void main() {
  group('calculerPenalite', () {
    test('utilise le tarif par défaut', () {
      expect(calculerPenalite(3), equals(1500));
    });

    test('accepte un tarif personnalisé', () {
      expect(calculerPenalite(2, tarif: 1000), equals(2000));
    });

    test('refuse un nombre de jours négatif', () {
      expect(() => calculerPenalite(-1), throwsArgumentError);
    });
  });

  group('isbnValide', () {
    test('accepte un ISBN-13 correct', () {
      expect(isbnValide('9780306406157'), isTrue);
      expect(isbnValide('978-3-16-148410-0'), isTrue);
    });

    test('refuse une mauvaise clé', () {
      expect(isbnValide('9780306406158'), isFalse);
    });

    test('refuse une longueur incorrecte ou des lettres', () {
      expect(isbnValide('12345'), isFalse);
      expect(isbnValide('97803064061AB'), isFalse);
    });
  });

  group('genererCode', () {
    test('respecte le format', () {
      expect(genererCode('DOC'), matches(r'^DOC-\d{4}$'));
    });

    test('refuse un préfixe vide', () {
      expect(() => genererCode(''), throwsArgumentError);
    });
  });
}
