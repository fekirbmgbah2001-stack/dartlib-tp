# DartLib : gestion d'une médiathèque

TP Dart. Auteur : BAH GANDHO (travail en solo).

## Lancer le projet

```bash
cd dartlib
dart pub get
dart run                 # menu
dart run dartlib --demo  # démonstrations des parties 2 à 9, puis menu
```

Tests et vérifications :

```bash
cd biblio_utils
dart pub get
dart test
dart pub publish --dry-run
cd ..
dart format .
dart analyze dartlib biblio_utils
```

Les données sont fictives. Le fichier JSON conserve le catalogue, pas les emprunts en cours.

## Réponses aux questions

**Q1.1 Rôle de `main()`.** C'est le point d'entrée : l'exécution du programme commence par cette fonction.

**Q1.2 Plateformes.** Sur ordinateur et mobile, Dart est compilé en code machine natif (AOT pour la version finale, JIT pendant le développement). Sur le web, il est transpilé en JavaScript (ou compilé en WebAssembly) pour s'exécuter dans le navigateur.

**Q2.1 Pourquoi `DateTime.now()` ne peut pas être `const` ?** Une constante `const` doit être connue à la compilation. L'heure actuelle n'est connue qu'à l'exécution : on utilise `final`.

**Q2.2 `var` et `dynamic`.** Avec `var`, le type est déduit à la première affectation puis fixé. Avec `dynamic`, le type n'est pas vérifié à la compilation et peut changer.

```dart
dynamic a = 1;
a = 'texte'; // compile
var b = 1;
b = 'texte'; // erreur de compilation
```

**Q4.1 Avantage des paramètres nommés.** L'appel est plus lisible, l'ordre est libre, et on peut omettre les paramètres facultatifs ou imposer les autres avec `required`.

**Q6.1 Pourquoi pas `Document()` ?** `Document` est abstraite : elle contient une méthode sans implémentation (`description`) et ne peut pas être instanciée.

**Q6.2 `extends` et `implements`.** `extends` hérite du code de la classe mère (une seule classe mère). `implements` reprend seulement le contrat : il faut redéfinir tous les membres, et on peut implémenter plusieurs interfaces.

**Q6.3 Portée de `_`.** La confidentialité s'applique à la bibliothèque (en général le fichier), pas à la classe. Test : dans `document.dart`, une fonction placée hors de la classe peut lire `_code`. Depuis `livre.dart`, écrire `print(_code);` provoque une erreur de compilation ; il faut passer par le getter `code`.

**Q7.1 `catch (e) {}` vide.** L'erreur disparaît sans message : le programme continue dans un état incorrect et le bogue devient difficile à trouver.

**Q7.2 `Exception` et `Error`.** Une `Exception` représente une situation prévisible que le programme peut traiter (fichier absent, emprunt refusé). Une `Error` signale un défaut de programmation (index hors limites, argument invalide) qu'il faut corriger dans le code.

**Q7.3 Garbage collector et `const`.** Le ramasse-miettes libère automatiquement la mémoire des objets qui ne sont plus accessibles. Des objets `const` identiques sont créés une seule fois à la compilation et partagés : `const Duration(days: 14)` ne crée donc pas une nouvelle instance à chaque usage.

**Q9.1 Ordre des affichages.** « Programme continue. » apparaît avant « 3 livres reçus. ». Sans `await`, l'appel renvoie tout de suite un `Future` et le programme passe à la ligne suivante ; le `then` s'exécute environ 2 s plus tard.

**Q9.2 Durées.** Avec `Future.wait`, les trois tâches avancent en même temps : environ 3 s, la durée de la plus longue. En séquentiel : environ 1 + 2 + 3 = 6 s.

**Q9.3 `Future` / `Stream`, `async` / `async*`.** Un `Future` fournit un seul résultat plus tard ; un `Stream` en fournit une suite. Une fonction `async` renvoie un `Future` avec `return` ; une fonction `async*` renvoie un `Stream` et émet des valeurs avec `yield`.

## Partie 10 : packages

- `pubspec.yaml` décrit le projet : nom, version, version du SDK et dépendances avec leurs contraintes.
- `pubspec.lock` est généré par pub et fige les versions exactes installées.
- `dart pub get` installe les dépendances en respectant le fichier `pubspec.lock`.
- `dart pub upgrade` cherche les versions les plus récentes autorisées par `pubspec.yaml` et met à jour le fichier lock.
- `intl` sert ici à afficher les dates au format `dd/MM/yyyy` avec `DateFormat`.

### Avertissements de `dart pub publish --dry-run`
Aucun avertissement

## Captures des exécutions

### Tests
![Tests](captures/01_tests.png)

### Démonstration
![Démonstration](captures/02_demo.png)
![Asynchrone](captures/03_asynchrone.png)

### Menu
![Menu](captures/04_menu.png)
![Emprunt](captures/05_emprunt.png)
![Erreur gérée](captures/06_erreur.png)

### Vérification du package
![Publish dry-run](captures/07_publish.png).
