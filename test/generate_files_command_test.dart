import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final entrypoint = p.absolute('bin', 'fluffold.dart');
  final packageConfig = p.absolute('.dart_tool', 'package_config.json');
  late Directory project;

  setUp(() async {
    project = await Directory.systemTemp.createTemp('fluffold_generate_test_');
  });

  tearDown(() async {
    await project.delete(recursive: true);
  });

  Future<ProcessResult> generate({bool force = false}) {
    return Process.run(Platform.resolvedExecutable, [
      '--packages=$packageConfig',
      entrypoint,
      'generate-files',
      if (force) '--force',
    ], workingDirectory: project.path);
  }

  const templateMarkers = {
    'flutter_bloc': 'MultiBlocProvider',
    'flutter_riverpod': 'ProviderScope',
    'provider': 'MultiProvider',
  };

  for (final entry in templateMarkers.entries) {
    for (final force in [false, true]) {
      test('generates ${entry.key} files with force=$force', () async {
        await File(p.join(project.path, 'pubspec.yaml')).writeAsString('''
name: accountee
dependencies:
  flutter:
    sdk: flutter
  ${entry.key}: any
''');
        final routes = File(
          p.join(project.path, 'lib', 'core', 'router', 'app_routes.dart'),
        );
        if (force) {
          await routes.parent.create(recursive: true);
          await routes.writeAsString('// Existing routes');
        }

        final result = await generate(force: force);

        expect(
          result.exitCode,
          0,
          reason: '${result.stdout}\n${result.stderr}',
        );
        expect(result.stdout, contains('Files generated successfully!'));
        final main = await File(
          p.join(project.path, 'lib', 'main.dart'),
        ).readAsString();
        expect(main, contains(entry.value));
        expect(main, contains('package:accountee/core/router/app_routes.dart'));
        expect(await routes.readAsString(), contains('class AppRoutes'));
        for (final path in [
          ['services', 'service_locator.dart'],
          ['styles', 'app_colors.dart'],
          ['styles', 'app_text_styles.dart'],
          ['styles', 'app_theme.dart'],
          ['constants', 'app_constants.dart'],
        ]) {
          expect(
            File(
              p.join(project.path, 'lib', 'core', path[0], path[1]),
            ).existsSync(),
            isTrue,
          );
        }
      });
    }
  }

  test('reports a missing pubspec before accessing project config', () async {
    final result = await generate();

    expect(result.exitCode, 64);
    expect(result.stderr, contains('No pubspec.yaml found.'));
    expect(Directory(p.join(project.path, 'lib')).existsSync(), isFalse);
  });

  test('preserves existing core files without force', () async {
    await File(p.join(project.path, 'pubspec.yaml')).writeAsString('''
name: accountee
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: any
''');

    final routes = File(
      p.join(project.path, 'lib', 'core', 'router', 'app_routes.dart'),
    );

    await routes.parent.create(recursive: true);
    await routes.writeAsString('// My customized routes');

    final result = await generate();

    expect(
      result.exitCode,
      0,
      reason:
          '''
STDOUT:
${result.stdout}

STDERR:
${result.stderr}
''',
    );
    expect(await routes.readAsString(), equals('// My customized routes'));
  });
}
