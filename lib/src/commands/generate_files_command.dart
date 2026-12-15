import 'package:args/command_runner.dart';
import 'package:fluffold/src/project_config.dart';
import 'package:fluffold/src/services/files_service.dart';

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

  @override
  String get description => 'Generate the foundational project files.';

  @override
  String get name => 'generate-files';

  @override
  Future<void> run() async {
    // The overwrite depends if the user wants to
    // force to recreate the file if its existing.
    final overwrite = argResults!['force'] as bool;

    await filesService.generateCoreFiles(overwrite: overwrite);
    await filesService.generateMainFile(
      stateManagement: chosenState,
      overwrite: true,
    );
    print('Files generated successfully!');
  }
}
