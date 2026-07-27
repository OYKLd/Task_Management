import 'dart:io';

import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late JsonTaskRepository repository;
  late List<String> lines;

  void capture(Object? message) => lines.add(message.toString());

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('task_manager_cli_test_');
    repository = JsonTaskRepository('${tempDir.path}/tasks.json');
    lines = [];
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('add then list then complete then delete works end to end', () async {
    await runCli(['add', 'Faire les courses', '--priority=high'], repository,
        output: capture);
    expect(lines.last, contains('Tache ajoutee'));

    final tasks = await repository.getAll();
    expect(tasks, hasLength(1));
    final id = tasks.first.id;

    lines.clear();
    await runCli(['list'], repository, output: capture);
    expect(lines.single, contains('Faire les courses'));

    lines.clear();
    await runCli(['complete', id], repository, output: capture);
    expect((await repository.getById(id))!.isCompleted, isTrue);

    lines.clear();
    await runCli(['delete', id], repository, output: capture);
    expect(await repository.getById(id), isNull);
  });

  test('complete on an unknown id reports an error instead of throwing',
      () async {
    await runCli(['complete', 'nope'], repository, output: capture);
    expect(lines.last, contains('Erreur'));
  });
}
