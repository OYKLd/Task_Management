import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  group('Priority', () {
    test('priorityFromString parses valid values', () {
      expect(priorityFromString('low'), Priority.low);
      expect(priorityFromString('MEDIUM'), Priority.medium);
      expect(priorityFromString('High'), Priority.high);
    });

    test('priorityFromString throws InvalidPriorityException on garbage input',
        () {
      expect(() => priorityFromString('urgentissime'),
          throwsA(isA<InvalidPriorityException>()));
    });
  });

  group('Task', () {
    test('SimpleTask rejects an empty title', () {
      expect(
        () => SimpleTask(id: 't1', title: '   ', priority: Priority.low),
        throwsA(isA<InvalidTaskException>()),
      );
    });

    test('UrgentTask is always high priority and can escalate', () {
      final task = UrgentTask(
          id: 't2',
          title: 'Serveur down',
          escalationContact: 'oncall@example.com');
      expect(task.priority, Priority.high);
      expect(task.escalate(), contains('oncall@example.com'));
      expect(task.escalate(), contains('Serveur down'));
    });

    test('Task list sorts by priority via Comparable', () {
      final low = SimpleTask(id: 'a', title: 'Low', priority: Priority.low);
      final high = SimpleTask(id: 'b', title: 'High', priority: Priority.high);
      final medium =
          SimpleTask(id: 'c', title: 'Medium', priority: Priority.medium);

      final tasks = [low, high, medium]..sort();

      expect(tasks.map((t) => t.priority),
          [Priority.high, Priority.medium, Priority.low]);
    });

    test('SimpleTask round-trips through JSON', () {
      final due = DateTime.utc(2026, 8, 1);
      final original = SimpleTask(
          id: 't3',
          title: 'Payer la facture',
          priority: Priority.high,
          dueDate: due);

      final decoded = Task.fromJson(original.toJson());

      expect(decoded, isA<SimpleTask>());
      expect(decoded.id, 't3');
      expect(decoded.title, 'Payer la facture');
      expect(decoded.priority, Priority.high);
      expect(decoded.dueDate, due);
    });

    test('UrgentTask round-trips through JSON preserving escalationContact',
        () {
      final original = UrgentTask(
          id: 't4', title: 'Incident', escalationContact: 'sre@example.com');

      final decoded = Task.fromJson(original.toJson());

      expect(decoded, isA<UrgentTask>());
      expect((decoded as UrgentTask).escalationContact, 'sre@example.com');
      expect(decoded.priority, Priority.high);
    });

    test('toDebugString exposes the concrete runtime type and every field', () {
      final task =
          SimpleTask(id: 't5', title: 'Debug me', priority: Priority.medium);

      final debugString = task.toDebugString();

      expect(debugString, startsWith('SimpleTask('));
      expect(debugString, contains('id: t5'));
      expect(debugString, contains('isCompleted: false'));
    });
  });
}
