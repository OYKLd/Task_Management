import 'dart:convert';
import 'dart:io';

import 'exceptions.dart';
import 'repository.dart';
import 'task.dart';

/// JSON-file backed implementation of [Repository] for [Task] entities.
class JsonTaskRepository implements Repository<Task> {
  final File _file;

  JsonTaskRepository(String path) : _file = File(path);

  Future<void> _ensureFile() async {
    if (!await _file.exists()) {
      await _file.create(recursive: true);
      await _file.writeAsString('[]');
    }
  }

  @override
  Future<List<Task>> getAll() async {
    await _ensureFile();
    try {
      final content = await _file.readAsString();
      if (content.trim().isEmpty) return [];
      final decoded = jsonDecode(content) as List<dynamic>;
      return decoded
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException catch (e) {
      throw StorageException('Fichier JSON illisible (${_file.path}): ${e.message}');
    }
  }

  Future<void> _saveAll(List<Task> tasks) async {
    await _ensureFile();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    try {
      await _file.writeAsString(encoded);
    } on FileSystemException catch (e) {
      throw StorageException('Impossible d\'ecrire dans ${_file.path}: ${e.message}');
    }
  }

  @override
  Future<Task?> getById(String id) async {
    final tasks = await getAll();
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Future<void> add(Task item) async {
    final tasks = await getAll();
    if (tasks.any((t) => t.id == item.id)) {
      throw InvalidTaskException('Une tache avec id "${item.id}" existe deja.');
    }
    tasks.add(item);
    await _saveAll(tasks);
  }

  @override
  Future<void> update(Task item) async {
    final tasks = await getAll();
    final index = tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    tasks[index] = item;
    await _saveAll(tasks);
  }

  @override
  Future<void> remove(String id) async {
    final tasks = await getAll();
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    tasks.removeAt(index);
    await _saveAll(tasks);
  }
}
