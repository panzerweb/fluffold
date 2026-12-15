// Registers the project name as a singleton
// Registers the chosen state management as a singleton

/*
  This will register both project name and state management as singleton
  since both of the variables is necessary to be accessible at a global level.

  initialize in run():

    ProjectConfig.initialize(
      projectName: projectName,
      stateManagement: chosenPackage,
    );

  Use it in other classes:
    class FolderGenerator {
      Future<void> createStructure() async {
        final root = ProjectConfig.instance.projectName;
        final state = ProjectConfig.instance.stateManagement;

        print('Creating $root using $state...');
        // e.g., generateFile('$root/lib/main.dart', ...);
      }
    }

*/

class ProjectConfig {
  static ProjectConfig? _instance;

  final String projectName;
  final String stateManagement;

  ProjectConfig._({required this.projectName, required this.stateManagement});

  // Call this once in your Command's run() method
  static void initialize({
    required String projectName,
    required String stateManagement,
  }) {
    _instance = ProjectConfig._(
      projectName: projectName,
      stateManagement: stateManagement,
    );
  }

  // Access anywhere in the CLI
  static ProjectConfig get instance {
    if (_instance == null) {
      throw StateError("ProjectConfig must be initialized before use");
    }
    return _instance!;
  }

  // Getters
  String get rootPath => projectName;
  String get libPath => '$projectName/lib';
  String get pubspecPath => '$projectName/pubspec.yaml';
}
