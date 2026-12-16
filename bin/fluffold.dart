import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/fluffold.dart' as fluffold;
import 'package:fluffold/src/cli_banner.dart';
import 'package:fluffold/src/generators/directory_generator.dart';
import 'package:fluffold/src/generators/file_generator.dart';
import 'package:fluffold/src/services/files_service.dart';
import 'package:fluffold/src/services/flutter_services.dart';

Future<void> main(List<String> arguments) async {
  // Initialize generators
  final DirectoryGenerator directoryGenerator = DirectoryGenerator();
  final FileGenerator fileGenerator = FileGenerator();

  // Initialize services
  final FlutterServices flutterServices = FlutterServices();
  final FilesService filesService = FilesService(fileGenerator);
  final environmentService = fluffold.EnvironmentService();

  final runner = CommandRunner<void>('fluffold', 'Flutter scaffolding CLI');

  // Register commands
  runner.addCommand(
    fluffold.CreateCommand(
      flutterServices: flutterServices,
      directoryGenerator: directoryGenerator,
    ),
  );

  runner.addCommand(fluffold.GenerateFilesCommand(filesService: filesService));
  runner.addCommand(
    fluffold.DoctorCommand(environmentService: environmentService),
  );
  runner.addCommand(
    fluffold.SetupPathCommand(environmentService: environmentService),
  );

  try {
    final isGlobalHelp =
        arguments.isEmpty ||
        (arguments.length == 1 &&
            ['--help', '-h', 'help'].contains(arguments.first));

    if (isGlobalHelp) {
      CliBanner.display();
      CliBanner.displayExamples();
    }

    await runner.run(arguments);
  } on UsageException catch (error) {
    stderr.writeln(error);
    exitCode = 64;
  } catch (error, stackTrace) {
    stderr.writeln('Error: $error');
    stderr.writeln(stackTrace);
    exitCode = 1;
  }
}
