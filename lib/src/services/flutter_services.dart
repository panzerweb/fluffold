import 'dart:io';

// Create Flutter project
// Install dependencies
// Install dev dependencies
// Run Flutter doctor
// Run Flutter analyze
// Run Flutter test
// Check Flutter version

class FlutterServices {
  Future<bool> createFlutterApp(String name) async {
    final process = await Process.start(
      'flutter',
      ['create', name],
      runInShell: Platform.isWindows,
      mode: ProcessStartMode.inheritStdio,
    );
    final exitCode = await process.exitCode;

    if (exitCode != 0) {
      print('Failed to create Flutter project.');
      return false;
    }

    return true;
  }

  Future<void> installDependencies(
    String projectPath,
    List<String> dependencies,
  ) async {
    final process = await Process.start(
      'flutter',
      ['pub', 'add', ...dependencies],
      workingDirectory: projectPath,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    final exitCode = await process.exitCode;

    if (exitCode != 0) {
      throw Exception('Failed to install flutter dependencies.');
    }
  }
}
