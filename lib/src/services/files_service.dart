import 'package:fluffold/src/constants/app_files.dart';
import 'package:fluffold/src/generators/main_file_generator.dart';
import 'package:fluffold/src/models/file_entity.dart';
import 'package:fluffold/src/services/strategy_factory.dart';
import 'package:fluffold/src/template/core/app_constants_template.dart';
import 'package:fluffold/src/template/core/locator_template.dart';
import 'package:fluffold/src/template/core/routes_template.dart';
import 'package:fluffold/src/template/shared/shared_widgets_readme.dart';
import 'package:path/path.dart' as p;
import 'package:fluffold/src/generators/file_generator.dart';
import 'package:fluffold/src/project_config.dart';

class FilesService {
  final FileGenerator fileGenerator;

  FilesService(this.fileGenerator);

  String get _root => ProjectConfig.instance.libPath;
  String get _appName => ProjectConfig.instance.projectName;

  Future<List<FileGenerationResult>> generateCoreFiles({
    bool overwrite = false,
  }) async {
    final results = <FileGenerationResult>[];

    results.add(await generateLocatorFile(overwrite: overwrite));
    results.add(await generateRoutingFile(overwrite: overwrite));
    results.add(await generateAppConstants(overwrite: overwrite));
    results.add(await generateSharedWidgetsReadMe(overwrite: overwrite));

    results.addAll(await generateMultipleStyleFiles());
    results.addAll(await generateMultipleUtilityFiles());

    return results;
  }

  // ============================================================================
  // GENERATING OF CORE FILES SUCH AS ROUTING, DEPENDENCY INJECTION, APP THEME,
  // APP COLORS, AND APP TEXT STYLES.
  // ============================================================================
  // Generate locator file
  // Call a template generator for the locator
  Future<FileGenerationResult> generateLocatorFile({
    bool overwrite = false,
  }) async {
    final servicesPath = p.join(_root, 'core', 'services');

    return fileGenerator.generateFile(
      path: servicesPath,
      fileNameWithExtension: 'service_locator.dart',
      content: LocatorTemplate.content,
      overwrite: overwrite,
    );
  }

  // Generate routes file
  // Call a template generator for the routes file to setup basic routing
  Future<FileGenerationResult> generateRoutingFile({
    bool overwrite = false,
  }) async {
    final routingPath = p.join(_root, 'core', 'router');

    return fileGenerator.generateFile(
      path: routingPath,
      fileNameWithExtension: 'app_routes.dart',
      content: RoutesTemplate.content,
      overwrite: overwrite,
    );
  }

  // Generate app_constants file
  // Call a template generator for the routes file to setup basic app constants
  Future<FileGenerationResult> generateAppConstants({
    bool overwrite = false,
  }) async {
    final constantPath = p.join(_root, 'core', 'constants');

    return fileGenerator.generateFile(
      path: constantPath,
      fileNameWithExtension: 'app_constants.dart',
      content: AppConstantsTemplate.content(appName: _appName),
      overwrite: overwrite,
    );
  }

  Future<List<FileGenerationResult>> generateMultipleStyleFiles({
    bool overwrite = false,
  }) async {
    final stylesPath = p.join(_root, 'core', 'styles');

    return fileGenerator.generateMultipleFiles(
      path: stylesPath,
      files: styleFiles,
      overwrite: overwrite,
    );
  }

  // Generate different utility files
  // Call a template generator for all the files
  Future<List<FileGenerationResult>> generateMultipleUtilityFiles({
    bool overwrite = false,
  }) async {
    final utilsPath = p.join(_root, 'core', 'utils');

    return fileGenerator.generateMultipleFiles(
      path: utilsPath,
      files: utilityFiles,
      overwrite: overwrite,
    );
  }

  // ============================================================================
  // GENERATING OF FILES OUTSIDE THE CORE FOLDER
  // ============================================================================
  Future<FileGenerationResult> generateSharedWidgetsReadMe({
    bool overwrite = false,
  }) async {
    final sharedWidgetsPath = p.join(_root, 'shared', 'widgets');

    return fileGenerator.generateFile(
      path: sharedWidgetsPath,
      fileNameWithExtension: 'README.md',
      content: SharedWidgetsReadme.content,
      overwrite: overwrite,
    );
  }

  // ============================================================================
  // GENERATING OF MAIN FILE
  // ============================================================================

  // Revise the existing main.dart file
  // Here we also revise the main.dart according to the state
  // We revise the main.dart here instead of the create command
  // Since the router and locator files are still not present
  Future<FileGenerationResult> generateMainFile({
    required String stateManagement,
    bool overwrite = false,
  }) async {
    final config = ProjectConfig.instance;

    final StateManagementStrategy strategy = StrategyFactory.create(
      stateManagement,
    );

    final MainFileGenerator generator = MainFileGenerator(strategy);

    final content = generator.buildMain(packageName: config.projectName);

    return fileGenerator.generateFile(
      path: config.libPath,
      fileNameWithExtension: 'main.dart',
      content: content,
      overwrite: overwrite,
    );
  }
}
