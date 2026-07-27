import '../exceptions/task_manager_exceptions.dart';

/// Priority level of a task. Order matters: index is used for sorting
/// (high first).
enum Priority { high, medium, low }

extension PriorityParsing on Priority {
  String get label => name;
}

/// Parses a raw string (e.g. coming from CLI args or JSON) into a [Priority].
Priority priorityFromString(String value) {
  switch (value.trim().toLowerCase()) {
    case 'low':
      return Priority.low;
    case 'medium':
      return Priority.medium;
    case 'high':
      return Priority.high;
    default:
      throw InvalidPriorityException(value);
  }
}
