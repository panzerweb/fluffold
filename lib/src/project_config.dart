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

import 'package:path/path.dart' as p;

class ProjectConfig {
  static ProjectConfig? _instance;

  final String projectName;
  final String stateManagement;
  final String rootPath;

  ProjectConfig._({
    required this.projectName,
    required this.stateManagement,
    required this.rootPath,
  });

  static void initialize({
    required String projectName,
    required String stateManagement,
    String? rootPath,
  }) {
    _instance = ProjectConfig._(
      projectName: projectName,
      stateManagement: stateManagement,
      rootPath: p.normalize(p.absolute(rootPath ?? projectName)),
    );
  }

  static bool get isInitialized => _instance != null;

  static ProjectConfig get instance {
    final config = _instance;

    if (config == null) {
      throw StateError('ProjectConfig must be initialized before use');
    }

    return config;
  }

  String get libPath => p.join(rootPath, 'lib');

  String get pubspecPath => p.join(rootPath, 'pubspec.yaml');
}
