import 'dart:io';

import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late JsonTaskRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('task_manager_test_');
    repository = JsonTaskRepository('${tempDir.path}/tasks.json');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  group('JsonTaskRepository', () {
    test('starts empty and persists an added task', () async {
      expect(await repository.getAll(), isEmpty);

      final task = SimpleTask(
          id: 'r1', title: 'Ecrire les tests', priority: Priority.medium);
      await repository.add(task);

      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.first.id, 'r1');
    });

    test('add throws InvalidTaskException on duplicate id', () async {
      await repository.add(
          SimpleTask(id: 'dup', title: 'Une tache', priority: Priority.low));

      expect(
        () => repository.add(SimpleTask(
            id: 'dup', title: 'Autre tache', priority: Priority.low)),
        throwsA(isA<InvalidTaskException>()),
      );
    });

    test('remove throws TaskNotFoundException for an unknown id', () async {
      expect(() => repository.remove('missing'),
          throwsA(isA<TaskNotFoundException>()));
    });

    test('update persists changes and survives reload from disk', () async {
      final task =
          SimpleTask(id: 'r2', title: 'A completer', priority: Priority.low);
      await repository.add(task);

      task.markCompleted();
      await repository.update(task);

      final reloaded = JsonTaskRepository('${tempDir.path}/tasks.json');
      final stored = await reloaded.getById('r2');
      expect(stored, isNotNull);
      expect(stored!.isCompleted, isTrue);
    });

    test('remove deletes the task from storage', () async {
      await repository.add(
          SimpleTask(id: 'r3', title: 'A supprimer', priority: Priority.low));
      await repository.remove('r3');

      expect(await repository.getById('r3'), isNull);
    });
  });
}
