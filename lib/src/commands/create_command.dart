import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/src/generators/directory_generator.dart';
import 'package:fluffold/src/project_config.dart';
import 'package:fluffold/src/services/flutter_services.dart';
import 'package:fluffold/src/utils/state_management_choice.dart';

/*
  Main create command file

  Available commands here:
  - fluffold create app_name
  - fluffold create app_name --state stateName
*/

const List<String> defaultPackages = [
  "flutter_dotenv",
  "go_router",
  "get_it",
  "flutter_secure_storage",
];

final List<String> allowedOptions = stateManagements
    .map((state) => state.name.toLowerCase())
    .toList();

// Command here is to create a flutter project
// Establish the directories, and install the packages
class CreateCommand extends Command<void> {
  final FlutterServices flutterServices;
  final DirectoryGenerator directoryGenerator;
  final StateManagementChoice stateManagementChoice;

  CreateCommand({
    required this.flutterServices,
    required this.directoryGenerator,
    StateManagementChoice? stateManagementChoice,
  }) : stateManagementChoice =
           stateManagementChoice ?? StateManagementChoice() {
    argParser.addOption(
      'state',
      abbr: 's',
      help:
          'State Management Solution (flutter_bloc, flutter_riverpod, provider)',
      allowed: allowedOptions,
    );
  }

  @override
  String get description => "Create a Flutter project with one command";

  @override
  String get name => "create";

  @override
  Future<void> run() async {
    final arguments = argResults!.rest;

    if (arguments.length != 1) {
      usageException('Please provide exactly one project name.');
    }

    final projectName = arguments.first;

    final String? flagState = argResults?['state'] as String?;
    final String chosenPackage = flagState != null
        ? stateManagementChoice.chooseStateManagement(flagState)!
        : _promptForStateManagement();

    print("Chosen state: $chosenPackage");

    // Register the values
    ProjectConfig.initialize(
      projectName: projectName,
      stateManagement: chosenPackage,
    );

    print("Creating Flutter project: $projectName");
    print(
      '======================READ ME========================\n'
      'Recommended next steps if you want to generate the files:\n'
      '  cd $projectName\n'
      '  fluffold generate-files\n'
      '=====================================================\n',
    );
    final isProjectCreated = await flutterServices.createFlutterApp(
      projectName,
    );

    if (!isProjectCreated) {
      stderr.writeln("Failed to create Flutter project");
      return;
    }

    await flutterServices.installDependencies(projectName, [
      ...defaultPackages,
      chosenPackage,
    ]);

    // Generate directories
    await directoryGenerator.generateDirectories(projectName);

    print(
      'Flutter project ($projectName | State Management Package: $chosenPackage) created successfully!\n',
    );
  }

  String _promptForStateManagement() {
    final optionsLabel = stateManagements.map((state) => state.name).join(', ');

    while (true) {
      stdout.write(
        "What kind of state management will you use $optionsLabel: ",
      );

      final String? rawInput = stdin.readLineSync();

      if (rawInput == null) {
        stderr.writeln('\nInput cancelled.');
        exit(1);
      }

      final String? package = stateManagementChoice.chooseStateManagement(
        rawInput,
      );
      if (package != null) {
        return package;
      }
      print("Invalid choice. Please enter one of: $optionsLabel.\n");
    }
  }
}
