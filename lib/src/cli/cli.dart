import '../exceptions/task_manager_exceptions.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../repository/repository.dart';
import 'id_generator.dart';

const _helpText = '''
Gestionnaire de taches - usage:

  add <titre> --priority=<low|medium|high> [--due=YYYY-MM-DD] [--urgent] [--contact=<nom>]
  list [--sort=priority|date]
  complete <id>
  delete <id>
  help

Exemples:
  dart run bin/main.dart add "Payer la facture" --priority=high --due=2026-08-01
  dart run bin/main.dart add "Serveur en feu" --urgent --contact=oncall@example.com
  dart run bin/main.dart list --sort=priority
  dart run bin/main.dart complete t-abc123
  dart run bin/main.dart delete t-abc123
''';

/// Parses `--key=value` and bare `--flag` style options from [args],
/// returning everything else as positional arguments.
class ParsedArgs {
  final List<String> positional;
  final Map<String, String> options;
  final Set<String> flags;

  ParsedArgs(this.positional, this.options, this.flags);

  factory ParsedArgs.parse(List<String> args) {
    final positional = <String>[];
    final options = <String, String>{};
    final flags = <String>{};
    for (final arg in args) {
      if (arg.startsWith('--')) {
        final body = arg.substring(2);
        final eqIndex = body.indexOf('=');
        if (eqIndex == -1) {
          flags.add(body);
        } else {
          options[body.substring(0, eqIndex)] = body.substring(eqIndex + 1);
        }
      } else {
        positional.add(arg);
      }
    }
    return ParsedArgs(positional, options, flags);
  }
}

/// Runs a single CLI command against [repository]. [print] is injectable so
/// tests can capture output without touching stdout.
Future<void> runCli(
  List<String> arguments,
  Repository<Task> repository, {
  void Function(Object?) output = print,
}) async {
  if (arguments.isEmpty) {
    output(_helpText);
    return;
  }

  final command = arguments.first;
  final rest = ParsedArgs.parse(arguments.skip(1).toList());

  try {
    switch (command) {
      case 'help':
      case '--help':
      case '-h':
        output(_helpText);
        break;
      case 'add':
        await _handleAdd(rest, repository, output);
        break;
      case 'list':
        await _handleList(rest, repository, output);
        break;
      case 'complete':
        await _handleComplete(rest, repository, output);
        break;
      case 'delete':
        await _handleDelete(rest, repository, output);
        break;
      default:
        output(
            'Commande inconnue: "$command". Tape "help" pour la liste des commandes.');
    }
  } on TaskManagerException catch (e) {
    output('Erreur: ${e.message}');
  }
}

Future<void> _handleAdd(
  ParsedArgs args,
  Repository<Task> repository,
  void Function(Object?) output,
) async {
  if (args.positional.isEmpty) {
    throw InvalidTaskException(
        'Le titre de la tache est requis: add "<titre>" [options]');
  }
  final title = args.positional.join(' ');
  final isUrgent = args.flags.contains('urgent');
  final priority = args.options.containsKey('priority')
      ? priorityFromString(args.options['priority']!)
      : Priority.medium;
  final dueDate = args.options.containsKey('due')
      ? DateTime.parse(args.options['due']!)
      : null;

  final id = generateTaskId();
  final task = isUrgent
      ? UrgentTask(
          id: id,
          title: title,
          escalationContact: args.options['contact'] ?? 'non specifie',
          dueDate: dueDate,
        )
      : SimpleTask(id: id, title: title, priority: priority, dueDate: dueDate);

  await repository.add(task);
  output('Tache ajoutee: $task');
}

Future<void> _handleList(
  ParsedArgs args,
  Repository<Task> repository,
  void Function(Object?) output,
) async {
  final tasks = await repository.getAll();
  if (tasks.isEmpty) {
    output('Aucune tache enregistree.');
    return;
  }

  final sortBy = args.options['sort'];
  if (sortBy == 'priority') {
    tasks.sort();
  } else if (sortBy == 'date') {
    tasks.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
  }

  for (final task in tasks) {
    output(task);
  }
}

Future<void> _handleComplete(
  ParsedArgs args,
  Repository<Task> repository,
  void Function(Object?) output,
) async {
  if (args.positional.isEmpty) {
    throw InvalidTaskException('Id de la tache requis: complete <id>');
  }
  final id = args.positional.first;
  final task = await repository.getById(id);
  if (task == null) throw TaskNotFoundException(id);
  task.markCompleted();
  await repository.update(task);
  output('Tache marquee comme terminee: $task');
}

Future<void> _handleDelete(
  ParsedArgs args,
  Repository<Task> repository,
  void Function(Object?) output,
) async {
  if (args.positional.isEmpty) {
    throw InvalidTaskException('Id de la tache requis: delete <id>');
  }
  final id = args.positional.first;
  await repository.remove(id);
  output('Tache supprimee: $id');
}
