# Task Management — CLI de gestion de taches (Dart pur)

Application en ligne de commande pour gerer une liste de taches, ecrite en
Dart pur (sans Flutter). Les taches sont persistees dans un fichier JSON
local (`tasks.json`).

## Fonctionnalites

- Ajouter une tache (titre, priorite `low`/`medium`/`high`, date limite optionnelle)
- Lister toutes les taches, avec tri par priorite ou par date
- Marquer une tache comme terminee
- Supprimer une tache
- Persistance automatique dans `tasks.json`

## Architecture

Le code applicatif vit sous `lib/src`, organise par responsabilite plutot
qu'en un seul dossier plat :

```
lib/
  task_manager.dart          Barrel file exportant l'API publique du package
  src/
    models/                  Entites metier
      priority.dart          Enum Priority + parsing/validation
      task.dart               Task (abstraite), SimpleTask, UrgentTask, JsonConvertible
    exceptions/               Exceptions personnalisees
      task_manager_exceptions.dart
    repository/                Couche de persistance
      repository.dart          Interface generique Repository<T>
      json_task_repository.dart  Implementation JSON de Repository<Task>
    cli/                       Couche presentation / commandes
      cli.dart                 Parsing des arguments et logique des commandes
      id_generator.dart        Generation d'identifiants de taches
bin/
  main.dart                    Point d'entree: instancie le repository et delegue a runCli()
test/                          Tests unitaires (package test), un fichier par couche
```

`bin/main.dart` ne fait qu'assembler les couches (composition root) : il cree
un `JsonTaskRepository` puis appelle `runCli`. Toute la logique testable vit
dans `lib/`, ce qui permet de tester le CLI (`runCli`) sans jamais toucher a
`stdout` reel, en injectant une fonction `output` de capture (voir
`test/cli_test.dart`).

### Choix de conception

- **Modele (`models/`)** : `Task` est abstraite et implemente deux
  interfaces : `JsonConvertible` (contrat maison, `toJson()`) et
  `Comparable<Task>` (interface native de Dart), ce qui permet de trier une
  liste de taches simplement avec `tasks.sort()`. `UrgentTask` herite de
  `Task`, force la priorite `high` dans son constructeur et ajoute un
  comportement propre (`escalate()`) absent de `SimpleTask`.
- **Persistance (`repository/`)** : `Repository<T>` est un contrat generique
  (`add`, `update`, `remove`, `getAll`, `getById`) independant du support de
  stockage. `JsonTaskRepository` l'implemente pour `T = Task` en lisant/
  ecrivant un tableau JSON sur disque ; les erreurs I/O (fichier verrouille,
  permission refusee, JSON corrompu) sont converties en `StorageException`
  plutot que de laisser fuiter une `FileSystemException` brute.
- **Exceptions (`exceptions/`)** : toutes les erreurs metier heritent de
  `TaskManagerException`, ce qui permet au CLI de n'attraper qu'un seul type
  a la racine (`runCli`) et d'afficher un message clair sans jamais planter
  le process sur une erreur utilisateur (id inconnu, priorite invalide,
  titre vide, etc.).
- **CLI (`cli/`)** : `ParsedArgs.parse` transforme `List<String>` en
  positionnels/options/flags sans dependance externe. Chaque commande
  (`add`, `list`, `complete`, `delete`) est une fonction privee dediee, ce
  qui garde `runCli` lisible et facile a etendre.

### Pistes d'evolution

- Ajouter des commandes `update`/`edit` pour modifier une tache existante.
- Support d'un chemin de fichier configurable via une variable d'environnement.
- Remplacer le stockage JSON par SQLite (`sqlite3` package) en ajoutant une
  seconde implementation de `Repository<Task>`, sans toucher au CLI.

## Prerequis

- [Dart SDK](https://dart.dev/get-dart) >= 3.0

## Installation

```bash
git clone https://github.com/OYKLd/Task_Management.git
cd Task_Management
dart pub get
```

## Lancer l'application

```bash
dart run bin/main.dart <commande> [options]
```

### Commandes disponibles

```
add <titre> --priority=<low|medium|high> [--due=YYYY-MM-DD] [--urgent] [--contact=<nom>]
list [--sort=priority|date]
complete <id>
delete <id>
help
```

### Exemples

```bash
# Ajouter une tache normale
dart run bin/main.dart add "Payer la facture" --priority=high --due=2026-08-01

# Ajouter une tache urgente (priorite haute forcee + contact d'escalade)
dart run bin/main.dart add "Serveur en feu" --urgent --contact=oncall@example.com

# Lister les taches triees par priorite
dart run bin/main.dart list --sort=priority

# Lister les taches triees par date d'echeance
dart run bin/main.dart list --sort=date

# Marquer une tache comme terminee (utiliser l'id affiche par "list")
dart run bin/main.dart complete t-abc123-0001

# Supprimer une tache
dart run bin/main.dart delete t-abc123-0001
```

Les taches sont stockees dans `tasks.json`, cree automatiquement a la racine
du projet au premier lancement.

## Lancer les tests

```bash
dart pub get
dart test
```

16 tests couvrent le modele (`test/task_test.dart`), la persistance JSON
(`test/task_repository_test.dart`) et le CLI de bout en bout
(`test/cli_test.dart`).

## Qualite de code

```bash
dart analyze   # regles definies dans analysis_options.yaml (package:lints)
dart format .  # formatage standard Dart
```

Un workflow GitHub Actions ([.github/workflows/ci.yaml](.github/workflows/ci.yaml))
execute `dart format --set-exit-if-changed`, `dart analyze --fatal-infos` et
`dart test` a chaque push/pull request sur `main`.
