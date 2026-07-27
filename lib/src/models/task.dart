import '../exceptions/task_manager_exceptions.dart';
import 'priority.dart';

/// Interface implemented by every object that can be serialized to JSON.
abstract class JsonConvertible {
  Map<String, dynamic> toJson();
}

/// Abstract base class for all tasks.
///
/// Concrete tasks are [SimpleTask] and [UrgentTask]. Sorting by priority
/// relies on [Comparable] (an interface implementation) so a list of tasks
/// can simply call `..sort()`.
abstract class Task implements JsonConvertible, Comparable<Task> {
  final String id;
  String title;
  Priority priority;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required String title,
    required this.priority,
    this.dueDate,
    this.isCompleted = false,
  }) : title = _validateTitle(title);

  static String _validateTitle(String title) {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('Le titre de la tache ne peut pas etre vide.');
    }
    return title.trim();
  }

  void markCompleted() {
    isCompleted = true;
  }

  /// Short label describing the concrete task type, used for display
  /// and for JSON round-tripping via [Task.fromJson].
  String get type;

  @override
  int compareTo(Task other) => priority.index.compareTo(other.priority.index);

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'simple';
    switch (type) {
      case 'urgent':
        return UrgentTask.fromJson(json);
      case 'simple':
        return SimpleTask.fromJson(json);
      default:
        throw InvalidTaskException('Type de tache inconnu: "$type".');
    }
  }

  @override
  String toString() {
    final status = isCompleted ? 'x' : ' ';
    final due = dueDate != null
        ? ' (echeance: ${dueDate!.toIso8601String().split('T').first})'
        : '';
    return '[$status] $id - $title [${priority.label}]$due';
  }

  /// Verbose, field-by-field representation intended for logs and
  /// debugging (as opposed to [toString], which is the CLI display format).
  String toDebugString() =>
      '$runtimeType(id: $id, title: "$title", priority: ${priority.name}, '
      'dueDate: ${dueDate?.toIso8601String()}, isCompleted: $isCompleted)';
}

/// A regular task with no special behaviour.
class SimpleTask extends Task {
  SimpleTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.isCompleted,
  });

  @override
  String get type => 'simple';

  factory SimpleTask.fromJson(Map<String, dynamic> json) => SimpleTask(
        id: json['id'] as String,
        title: json['title'] as String,
        priority: priorityFromString(json['priority'] as String),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}

/// A task that always carries [Priority.high] and additionally tracks who
/// should be contacted if it is not resolved in time. Demonstrates
/// inheritance from [Task].
class UrgentTask extends Task {
  final String escalationContact;

  UrgentTask({
    required super.id,
    required super.title,
    required this.escalationContact,
    super.dueDate,
    super.isCompleted,
  }) : super(priority: Priority.high);

  @override
  String get type => 'urgent';

  /// Urgent-only behaviour: builds an escalation message.
  String escalate() =>
      'URGENT: "$title" doit etre traite immediatement. Contact: $escalationContact';

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'escalationContact': escalationContact,
      };

  factory UrgentTask.fromJson(Map<String, dynamic> json) => UrgentTask(
        id: json['id'] as String,
        title: json['title'] as String,
        escalationContact:
            json['escalationContact'] as String? ?? 'non specifie',
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.parse(json['dueDate'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  @override
  String toString() => '${super.toString()} !! contact: $escalationContact';
}
