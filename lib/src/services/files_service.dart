import 'package:fluffold/src/generators/main_file_generator.dart';
import 'package:fluffold/src/services/strategy_factory.dart';
import 'package:fluffold/src/template/core/app_colors_template.dart';
import 'package:fluffold/src/template/core/app_text_styles_template.dart';
import 'package:fluffold/src/template/core/locator_template.dart';
import 'package:fluffold/src/template/core/routes_template.dart';
import 'package:path/path.dart' as p;
import 'package:fluffold/src/generators/file_generator.dart';
import 'package:fluffold/src/project_config.dart';

class FilesService {
  final FileGenerator fileGenerator;

  FilesService(this.fileGenerator);

  String get _root => ProjectConfig.instance.libPath;

  Future<void> generateCoreFiles({bool overwrite = false}) async {
    await generateLocatorFile(overwrite: overwrite);
    await generateRoutingFile(overwrite: overwrite);
    await generateAppColors(overwrite: overwrite);
    await generateAppTextStyles(overwrite: overwrite);
  }

  // Generate locator file
  // Call a template generator for the locator
  Future<void> generateLocatorFile({bool overwrite = false}) async {
    final servicesPath = p.join(_root, 'core', 'services');

    await fileGenerator.generateFile(
      path: servicesPath,
      fileNameWithExtension: 'service_locator.dart',
      content: LocatorTemplate.content,
      overwrite: overwrite,
    );
  }

  // Generate routes file
  // Call a template generator for the routes file to setup basic routing
  Future<void> generateRoutingFile({bool overwrite = false}) async {
    final routingPath = p.join(_root, 'core', 'router');

    await fileGenerator.generateFile(
      path: routingPath,
      fileNameWithExtension: 'app_routes.dart',
      content: RoutesTemplate.content,
      overwrite: overwrite,
    );
  }

  // Generate app colors file
  // Call a template generator for the routes file to setup basic app color
  Future<void> generateAppColors({bool overwrite = false}) async {
    final stylesPath = p.join(_root, 'core', 'styles');

    await fileGenerator.generateFile(
      path: stylesPath,
      fileNameWithExtension: 'app_colors.dart',
      content: AppColorsTemplate.content,
      overwrite: overwrite,
    );
  }

  // Generate app text styles file
  // Call a template generator for the routes file to setup basic text styles
  Future<void> generateAppTextStyles({bool overwrite = false}) async {
    final stylesPath = p.join(_root, 'core', 'styles');

    await fileGenerator.generateFile(
      path: stylesPath,
      fileNameWithExtension: 'app_text_styles.dart',
      content: AppTextStylesTemplate.content,
      overwrite: overwrite,
    );
  }

  // Revise the existing main.dart file
  // Here we also revise the main.dart according to the state
  // We revise the main.dart here instead of the create command
  // Since the router and locator files are still not present
  Future<void> generateMainFile({
    required String stateManagement,
    bool overwrite = false,
  }) async {
    final config = ProjectConfig.instance;

    final StateManagementStrategy strategy = StrategyFactory.create(
      stateManagement,
    );

    final MainFileGenerator generator = MainFileGenerator(strategy);

    final content = generator.buildMain(packageName: config.projectName);

    await fileGenerator.generateFile(
      path: config.libPath,
      fileNameWithExtension: 'main.dart',
      content: content,
      overwrite: overwrite,
    );
  }
}
