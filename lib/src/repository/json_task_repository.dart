import 'dart:convert';
import 'dart:io';

import '../exceptions/task_manager_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// JSON-file backed implementation of [Repository] for [Task] entities.
class JsonTaskRepository implements Repository<Task> {
  final File _file;

  JsonTaskRepository(String path) : _file = File(path);

  Future<void> _ensureFile() async {
    if (await _file.exists()) return;
    try {
      await _file.create(recursive: true);
      await _file.writeAsString('[]');
    } on FileSystemException catch (e) {
      throw StorageException(_describeFileSystemError('creer', e));
    }
  }

  @override
  Future<List<Task>> getAll() async {
    await _ensureFile();
    String content;
    try {
      content = await _file.readAsString();
    } on FileSystemException catch (e) {
      throw StorageException(_describeFileSystemError('lire', e));
    }
    try {
      if (content.trim().isEmpty) return [];
      final decoded = jsonDecode(content) as List<dynamic>;
      return decoded
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException catch (e) {
      throw StorageException(
          'Fichier JSON illisible (${_file.path}): ${e.message}');
    }
  }

  /// Turns a low-level [FileSystemException] into a message that
  /// distinguishes permission issues from other I/O failures.
  String _describeFileSystemError(String action, FileSystemException e) {
    final isPermissionDenied =
        e.osError?.errorCode == 13 || e.osError?.errorCode == 5;
    if (isPermissionDenied) {
      return 'Permission refusee pour $action le fichier ${_file.path}.';
    }
    return 'Impossible de $action le fichier ${_file.path}: ${e.osError?.message ?? e.message}';
  }

  Future<void> _saveAll(List<Task> tasks) async {
    await _ensureFile();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    try {
      await _file.writeAsString(encoded);
    } on FileSystemException catch (e) {
      throw StorageException(_describeFileSystemError('ecrire dans', e));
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
