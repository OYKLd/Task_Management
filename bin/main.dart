import 'package:task_manager/task_manager.dart';

Future<void> main(List<String> arguments) async {
  final repository = JsonTaskRepository('tasks.json');
  await runCli(arguments, repository);
}
