/// Base class for every exception raised by the task manager.
abstract class TaskManagerException implements Exception {
  final String message;

  const TaskManagerException(this.message);

  @override
  String toString() => message;
}

/// Thrown when a task cannot be located by its id.
class TaskNotFoundException extends TaskManagerException {
  final String taskId;

  TaskNotFoundException(this.taskId)
      : super('Aucune tache trouvee avec id "$taskId".');
}

/// Thrown when task data fails validation (empty title, duplicate id, ...).
class InvalidTaskException extends TaskManagerException {
  InvalidTaskException(super.message);
}

/// Thrown when a raw string cannot be converted into a valid [Priority].
class InvalidPriorityException extends TaskManagerException {
  InvalidPriorityException(String value)
      : super(
            'Priorite invalide: "$value". Valeurs attendues: low, medium, high.');
}

/// Thrown when the JSON storage file cannot be read or written.
class StorageException extends TaskManagerException {
  StorageException(super.message);
}
