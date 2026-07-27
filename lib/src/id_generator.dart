import 'dart:math';

/// Generates short, human-typeable ids such as "t-4f21".
String generateTaskId() {
  final random = Random();
  final suffix = random.nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
  final millis = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  return 't-$millis-$suffix';
}
