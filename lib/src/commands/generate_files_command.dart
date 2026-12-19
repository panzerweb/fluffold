import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/src/models/file_entity.dart';
import 'package:fluffold/src/project_config.dart';
import 'package:fluffold/src/services/files_service.dart';
import 'package:fluffold/src/utils/file_generation_reporter.dart';

/*
  Main generate files command

  Available commands here:
  - fluffold generate-files
  - fluffold generate-files --force
*/

class GenerateFilesCommand extends Command<void> {
  final FilesService filesService;

  GenerateFilesCommand({required this.filesService}) {
    argParser.addFlag(
      'force',
      abbr: 'f',
      negatable: false,
      help: 'Overwrite existing generated files',
    );
  }

  String get chosenState => ProjectConfig.instance.stateManagement;
  String get pubspecPath => 'pubspec.yaml';

  @override
  String get description => 'Generate the foundational project files.';

  @override
  String get name => 'generate-files';

  @override
  Future<void> run() async {
    // Read project info from the current directory's pubspec.yaml
    final pubspecFile = File(pubspecPath);
    if (!pubspecFile.existsSync()) {
      throw UsageException(
        'No pubspec.yaml found. Run this inside a Flutter project.',
        usage,
      );
    }
    final content = pubspecFile.readAsStringSync();
    final projectName = _extractProjectName(content);
    final stateManagement = _detectStateManagement(content);
    final results = <FileGenerationResult>[];

    print("Chosen state: $stateManagement");

    // Initialize ProjectConfig before accessing chosenState or filesService
    ProjectConfig.initialize(
      projectName: projectName,
      stateManagement: stateManagement,
      rootPath: '.',
    );

    // The overwrite depends if the user wants to
    // force to recreate the file if its existing.
    final overwrite = argResults!['force'] as bool;

    results.addAll(await filesService.generateCoreFiles(overwrite: overwrite));
    results.add(
      await filesService.generateMainFile(
        stateManagement: chosenState,
        overwrite: true,
      ),
    );

    FileGenerationReporter.display(results);
  }

  String _extractProjectName(String pubspecContent) {
    final match = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspecContent);
    if (match == null) {
      throw UsageException(
        'Could not find project name in pubspec.yaml.',
        usage,
      );
    }
    return match.group(1)!;
  }

  String _detectStateManagement(String pubspecContent) {
    if (RegExp(
      r'^\s*flutter_bloc:',
      multiLine: true,
    ).hasMatch(pubspecContent)) {
      return 'flutter_bloc';
    }

    if (RegExp(
      r'^\s*flutter_riverpod:',
      multiLine: true,
    ).hasMatch(pubspecContent)) {
      return 'flutter_riverpod';
    }

    if (RegExp(r'^\s*provider:', multiLine: true).hasMatch(pubspecContent)) {
      return 'provider';
    }

    throw UsageException('No supported state management package found.', usage);
  }
}
