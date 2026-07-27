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

## Architecture / exigences techniques

- **Classes abstraites et heritage** : `Task` (abstraite) est etendue par
  `SimpleTask` et `UrgentTask` ([lib/src/task.dart](lib/src/task.dart)).
  `UrgentTask` force la priorite `high` et ajoute un comportement propre
  (`escalate()`).
- **Interfaces** : `Task` implemente l'interface `JsonConvertible`
  (contrat `toJson()`) ainsi que l'interface native `Comparable<Task>`
  pour permettre le tri (`tasks.sort()`).
- **Generiques** : `Repository<T>` ([lib/src/repository.dart](lib/src/repository.dart))
  est un contrat generique de persistance ; `JsonTaskRepository` l'implemente
  pour `T = Task`.
- **Exceptions personnalisees** : `TaskManagerException` et ses sous-classes
  `TaskNotFoundException`, `InvalidTaskException`, `InvalidPriorityException`,
  `StorageException` ([lib/src/exceptions.dart](lib/src/exceptions.dart)).
- **Tests unitaires** : 13 tests avec le package `test`, couvrant le modele
  de taches, le repository JSON et le CLI.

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
dart test
```

## Structure du projet

```
bin/main.dart              Point d'entree du CLI
lib/task_manager.dart      Barrel file exportant l'API publique
lib/src/task.dart          Task (abstraite), SimpleTask, UrgentTask, JsonConvertible
lib/src/priority.dart      Enum Priority + parsing
lib/src/exceptions.dart    Exceptions personnalisees
lib/src/repository.dart    Interface generique Repository<T>
lib/src/task_repository.dart  Implementation JSON de Repository<Task>
lib/src/cli.dart           Parsing des arguments et logique des commandes
lib/src/id_generator.dart  Generation d'identifiants de taches
test/                      Tests unitaires (package test)
```
