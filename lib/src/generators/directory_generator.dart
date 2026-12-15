import 'dart:io';

class DirectoryGenerator {
  Future<void> generateDirectories(String projectPath) async {
    final directories = [
      'lib/core/constants',
      'lib/core/services',
      'lib/core/router',
      'lib/core/styles',
      'lib/core/utils',
      'lib/features',
      'lib/shared/widgets',
    ];

    for (var directory in directories) {
      await Directory('$projectPath/$directory').create(recursive: true);
    }
  }
}
