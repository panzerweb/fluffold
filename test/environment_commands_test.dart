import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/fluffold.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const dartTools = r'C:\Users\Tester\AppData\Local\Dart\install\bin';
const pubTools = r'C:\Users\Tester\AppData\Local\Pub\Cache\bin';

typedef ProcessCall = ({
  String executable,
  List<String> arguments,
  bool runInShell,
  Map<String, String>? environment,
});

class FakeProcesses {
  final responses = <String, Object>{};
  final calls = <ProcessCall>[];

  Future<ProcessResult> run(
    String executable,
    List<String> arguments, {
    required bool runInShell,
    Map<String, String>? environment,
  }) async {
    calls.add((
      executable: executable,
      arguments: arguments,
      runInShell: runInShell,
      environment: environment,
    ));
    final key = executable.endsWith('where.exe')
        ? 'where ${arguments.single}'
        : executable.endsWith('powershell.exe')
        ? 'setup'
        : executable;
    final response = responses[key];
    if (response is Exception) throw response;
    return response as ProcessResult? ??
        ProcessResult(0, 0, key == 'setup' ? '[]' : r'C:\tools\tool.exe', '');
  }

  int get setupCalls =>
      calls.where((call) => call.executable.endsWith('powershell.exe')).length;
}

class Fixture {
  final processes = FakeProcesses();
  final environment = <String, String>{
    'LOCALAPPDATA': r'C:\Users\Tester\AppData\Local',
    'SystemRoot': r'C:\Windows',
    'PATH': '$dartTools;$pubTools',
  };
  final directories = <String>{dartTools, pubTools};
  final files = <String>{};

  EnvironmentService service({bool isWindows = true}) => EnvironmentService(
    isWindows: isWindows,
    environment: environment,
    processRunner: processes.run,
    directoryExists: directories.contains,
    fileExists: files.contains,
  );
}

typedef CommandOutput = ({String output, String errors, int exitCode});

Future<CommandOutput> runCommand(
  EnvironmentService service,
  String command, {
  bool interactive = false,
  String? answer,
  List<String> arguments = const [],
}) async {
  final output = StringBuffer();
  final errors = StringBuffer();
  var code = -1;
  final runner = CommandRunner<void>('fluffold', 'Test CLI');
  runner.addCommand(
    DoctorCommand(
      environmentService: service,
      output: output,
      errorOutput: errors,
      isInteractive: () => interactive,
      readLine: () {
        expect(interactive, isTrue, reason: 'Do not read redirected stdin.');
        return answer;
      },
      setExitCode: (value) => code = value,
    ),
  );
  runner.addCommand(
    SetupPathCommand(
      environmentService: service,
      output: output,
      errorOutput: errors,
      setExitCode: (value) => code = value,
    ),
  );
  await runner.run([command, ...arguments]);
  return (output: output.toString(), errors: errors.toString(), exitCode: code);
}

void main() {
  late Fixture fixture;
  setUp(() => fixture = Fixture());

  test('CLI entrypoint registers both commands in global help', () async {
    final result = await Process.run(Platform.resolvedExecutable, [
      '--packages=${p.absolute('.dart_tool', 'package_config.json')}',
      p.absolute('bin', 'fluffold.dart'),
      '--help',
    ]);
    expect(result.exitCode, 0, reason: result.stderr.toString());
    expect(result.stdout, contains('doctor'));
    expect(result.stdout, contains('setup-path'));
  });

  group('environment detection', () {
    test('resolves existing tool directories in installation order', () {
      expect(fixture.service().toolDirectories(), [dartTools, pubTools]);
      fixture.directories.remove(pubTools);
      expect(fixture.service().toolDirectories(), [dartTools]);
    });

    test('honors custom locations and ignores absent defaults', () {
      fixture.environment.addAll({
        'DART_DATA_HOME': r'D:\Dart',
        'PUB_CACHE': r'E:\Pub',
      });
      fixture.directories.addAll([r'D:\Dart\install\bin', r'E:\Pub\bin']);
      expect(fixture.service().toolDirectories(), [
        r'D:\Dart\install\bin',
        r'E:\Pub\bin',
      ]);
      fixture.environment.clear();
      expect(fixture.service().toolDirectories(), isEmpty);
    });

    test('compares PATH case, quotes, separators and expanded variables', () {
      fixture.environment['PATH'] =
          '"%localappdata%/Dart/install/bin/";${pubTools.toUpperCase()}\\';
      expect(fixture.service().missingToolDirectories(), isEmpty);
      fixture.environment['PATH'] = pubTools;
      expect(fixture.service().missingToolDirectories(), [dartTools]);
    });

    test('deduplicates tool directories', () {
      fixture.environment['PUB_CACHE'] =
          r'C:\Users\Tester\AppData\Local\Dart\install';
      expect(fixture.service().toolDirectories(), [dartTools]);
    });

    test('checks command discovery before running a version check', () async {
      final check = await fixture.service().checkCommand(
        'flutter',
        'Flutter SDK',
      );
      expect(check.available, isTrue);
      expect(fixture.processes.calls.first.arguments, ['flutter']);
      expect(fixture.processes.calls.first.runInShell, isFalse);
      expect(fixture.processes.calls.last.arguments, ['--version']);
      expect(fixture.processes.calls.last.runInShell, isTrue);
    });

    test('distinguishes missing commands from unsuccessful commands', () async {
      fixture.processes.responses['where dart'] = ProcessResult(0, 1, '', '');
      final missing = await fixture.service().checkCommand('dart', 'Dart SDK');
      expect(missing.available, isFalse);
      expect(missing.problem, contains('not found on PATH'));
      expect(fixture.processes.calls, hasLength(1));
      fixture.processes.responses['git'] = ProcessResult(0, 2, '', 'broken');
      final failed = await fixture.service().checkCommand('git', 'Git');
      expect(failed.available, isFalse);
      expect(failed.problem, contains('exit code 2'));
    });

    test('reports process start failures and timeouts', () async {
      fixture.processes.responses['dart'] = const ProcessException(
        'dart',
        [],
        'Denied',
      );
      expect(
        (await fixture.service().checkCommand('dart', 'Dart SDK')).problem,
        contains('could not start'),
      );
      fixture.processes.responses['dart'] = TimeoutException('Timed out');
      expect(
        (await fixture.service().checkCommand('dart', 'Dart SDK')).problem,
        contains('timed out'),
      );
    });

    for (final extension in ['exe', 'bat', 'cmd']) {
      test('detects installed fluffold.$extension without PATH', () async {
        fixture.files.add('$pubTools\\fluffold.$extension');
        expect(await fixture.service().isFluffoldInstalled(), isTrue);
        expect(fixture.processes.calls, isEmpty);
      });
    }

    test(
      'supports PATH installs but does not count running source as installed',
      () async {
        expect(await fixture.service().isFluffoldInstalled(), isTrue);
        fixture.processes.responses['where fluffold'] = ProcessResult(
          0,
          1,
          '',
          '',
        );
        expect(await fixture.service().isFluffoldInstalled(), isFalse);
      },
    );
  });

  group('PATH setup service', () {
    test(
      'passes directories as JSON data to a fixed PowerShell script',
      () async {
        fixture.processes.responses['setup'] = ProcessResult(
          0,
          0,
          jsonEncode([dartTools]),
          '',
        );
        expect(await fixture.service().setupPath(), [dartTools]);
        final call = fixture.processes.calls.single;
        expect(
          call.executable,
          r'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe',
        );
        expect(call.runInShell, isFalse);
        expect(call.arguments, contains('-NonInteractive'));
        expect(jsonDecode(call.environment!['FLUFFOLD_PATH_DIRECTORIES']!), [
          dartTools,
          pubTools,
        ]);
        expect(call.arguments.last, isNot(contains(dartTools)));
      },
    );

    test('does not launch PowerShell when no tool directories exist', () async {
      fixture.directories.clear();
      await expectLater(
        fixture.service().setupPath(),
        throwsA(isA<EnvironmentSetupException>()),
      );
      expect(fixture.processes.calls, isEmpty);
    });

    for (final response in <Object>[
      ProcessResult(0, 1, '', 'Access denied'),
      const ProcessException('powershell', [], 'Not found'),
      ProcessResult(0, 0, 'bad JSON', ''),
      ProcessResult(0, 0, '{}', ''),
      ProcessResult(0, 0, '[1]', ''),
    ]) {
      test('reports setup failure: $response', () async {
        fixture.processes.responses['setup'] = response;
        await expectLater(
          fixture.service().setupPath(),
          throwsA(isA<EnvironmentSetupException>()),
        );
      });
    }
  });

  group('doctor command', () {
    test('reports all healthy tools and skips prompting', () async {
      final result = await runCommand(
        fixture.service(),
        'doctor',
        interactive: true,
      );
      expect(result.exitCode, 0);
      for (final label in [
        'Dart SDK',
        'Flutter SDK',
        'Git',
        'Fluffold installation',
      ]) {
        expect(result.output, contains('$label detected'));
      }
      expect(result.output, isNot(contains('(y/N)')));
      expect(fixture.processes.setupCalls, 0);
    });

    test('continues checking after missing or unsuccessful tools', () async {
      fixture.processes.responses['where dart'] = ProcessResult(0, 1, '', '');
      fixture.processes.responses['flutter'] = ProcessResult(0, 3, '', '');
      fixture.processes.responses['where fluffold'] = ProcessResult(
        0,
        1,
        '',
        '',
      );
      final result = await runCommand(fixture.service(), 'doctor');
      expect(result.exitCode, 1);
      expect(result.output, contains('not found on PATH'));
      expect(result.output, contains('exit code 3'));
      expect(result.output, contains('Git detected'));
      expect(result.output, contains('global installation not detected'));
    });

    test(
      'noninteractive usage prints instructions without reading stdin',
      () async {
        fixture.environment['PATH'] = '';
        final result = await runCommand(fixture.service(), 'doctor');
        expect(result.exitCode, 1);
        expect(result.output, contains('fluffold setup-path'));
        expect(result.output, isNot(contains('(y/N)')));
        expect(fixture.processes.setupCalls, 0);
      },
    );

    for (final answer in [null, '', 'n', 'no', 'something']) {
      test('declines PATH setup for ${answer ?? 'EOF'}', () async {
        fixture.environment['PATH'] = '';
        final result = await runCommand(
          fixture.service(),
          'doctor',
          interactive: true,
          answer: answer,
        );
        expect(result.exitCode, 1);
        expect(result.output, contains('(y/N)'));
        expect(fixture.processes.setupCalls, 0);
      });
    }

    for (final answer in ['y', ' YES ']) {
      test('repairs PATH when accepting with $answer', () async {
        fixture.environment['PATH'] = '';
        final result = await runCommand(
          fixture.service(),
          'doctor',
          interactive: true,
          answer: answer,
        );
        expect(result.exitCode, 0);
        expect(result.output, contains('Restart your terminal'));
        expect(fixture.processes.setupCalls, 1);
      });
    }

    test('repair does not hide missing SDK commands', () async {
      fixture.environment['PATH'] = '';
      fixture.processes.responses['where git'] = ProcessResult(0, 1, '', '');
      final result = await runCommand(
        fixture.service(),
        'doctor',
        interactive: true,
        answer: 'y',
      );
      expect(result.exitCode, 1);
      expect(fixture.processes.setupCalls, 1);
    });

    test(
      'repair failures go to stderr and leave an unsuccessful exit code',
      () async {
        fixture.environment['PATH'] = '';
        fixture.processes.responses['setup'] = ProcessResult(
          0,
          1,
          '',
          'Access denied',
        );
        final result = await runCommand(
          fixture.service(),
          'doctor',
          interactive: true,
          answer: 'yes',
        );
        expect(result.exitCode, 1);
        expect(result.errors, contains('Access denied'));
      },
    );
  });

  group('setup-path command', () {
    test('prints added directories and restart instructions', () async {
      fixture.processes.responses['setup'] = ProcessResult(
        0,
        0,
        jsonEncode([dartTools, pubTools]),
        '',
      );
      final result = await runCommand(fixture.service(), 'setup-path');
      expect(result.exitCode, 0);
      expect(result.output, contains('Added to PATH: $dartTools'));
      expect(result.output, contains('Added to PATH: $pubTools'));
      expect(result.output, contains('Restart your terminal'));
    });

    test('already configured PATH is successful', () async {
      final result = await runCommand(fixture.service(), 'setup-path');
      expect(result.exitCode, 0);
      expect(result.output, contains('already configured'));
    });

    test('reports failed writes to stderr', () async {
      fixture.processes.responses['setup'] = ProcessResult(
        0,
        1,
        '',
        'Access denied',
      );
      final result = await runCommand(fixture.service(), 'setup-path');
      expect(result.exitCode, 1);
      expect(result.errors, contains('Access denied'));
      expect(result.output, isNot(contains('Restart')));
    });
  });

  for (final command in ['doctor', 'setup-path']) {
    test('$command rejects extra arguments', () async {
      await expectLater(
        runCommand(fixture.service(), command, arguments: ['extra']),
        throwsA(isA<UsageException>()),
      );
      expect(fixture.processes.calls, isEmpty);
    });

    test(
      '$command rejects unsupported platforms without subprocesses',
      () async {
        final result = await runCommand(
          fixture.service(isWindows: false),
          command,
        );
        expect(result.exitCode, 1);
        expect(result.errors, contains('Windows only'));
        expect(fixture.processes.calls, isEmpty);
      },
    );
  }

  group('PowerShell PATH merging', () {
    late Directory temporary;
    late EnvironmentService service;
    late String savedPath;
    late List<String> added;
    late String? writtenPath;
    var machinePath = '';
    var writes = 0;
    final childEnvironment = <String, String>{};

    setUp(() async {
      temporary = await Directory.systemTemp.createTemp('fluffold_path_test_');
      // Include shell metacharacters and Unicode to exercise the data boundary.
      final dartHome = p.join(temporary.path, "Dart & (tools)' \u00e9");
      final pubCache = p.join(temporary.path, 'Pub');
      for (final path in [
        p.join(dartHome, 'install', 'bin'),
        p.join(pubCache, 'bin'),
      ]) {
        await Directory(path).create(recursive: true);
      }
      savedPath = '';
      machinePath = '';
      writes = 0;
      writtenPath = null;
      childEnvironment.clear();
      service = EnvironmentService(
        environment: {
          ...Platform.environment,
          'DART_DATA_HOME': dartHome,
          'PUB_CACHE': pubCache,
        },
        processRunner: (executable, arguments, {required runInShell, environment}) async {
          var script = arguments.last;
          // Replace storage calls only. Run the actual merge/normalization logic.
          // No test invokes Get-UserPath or Set-UserPath against real storage.
          script = script
              .replaceFirst(
                r'$savedPath = Get-UserPath',
                r"$savedPath = [pscustomobject]@{ Value = $env:FLUFFOLD_TEST_USER_PATH; Kind = 'ExpandString' }",
              )
              .replaceFirst(
                r"$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')",
                r'$machinePath = $env:FLUFFOLD_TEST_MACHINE_PATH',
              )
              .replaceFirst(
                r'Set-UserPath $userPath $savedPath.Kind',
                r'$env:FLUFFOLD_TEST_WRITTEN_PATH = $userPath',
              )
              .replaceFirst(
                r'ConvertTo-Json -InputObject @($added.ToArray()) -Compress',
                r'ConvertTo-Json -InputObject @{ added = @($added.ToArray()); written = $env:FLUFFOLD_TEST_WRITTEN_PATH } -Compress',
              );
          expect(script, isNot(contains(r'$savedPath = Get-UserPath')));
          expect(
            script,
            isNot(contains(r'Set-UserPath $userPath $savedPath.Kind')),
          );
          final result = await Process.run(
            executable,
            [...arguments.take(arguments.length - 1), script],
            environment: {
              ...?environment,
              ...childEnvironment,
              'FLUFFOLD_TEST_USER_PATH': savedPath,
              'FLUFFOLD_TEST_MACHINE_PATH': machinePath,
              'FLUFFOLD_TEST_WRITTEN_PATH': '',
            },
            stdoutEncoding: utf8,
            stderrEncoding: utf8,
          );
          expect(result.exitCode, 0, reason: result.stderr.toString());
          final decoded = jsonDecode(result.stdout.toString()) as Map;
          added = List<String>.from(decoded['added'] as List);
          writtenPath = decoded['written'] as String?;
          if (writtenPath != null && writtenPath!.isNotEmpty) {
            writes++;
            savedPath = writtenPath!;
          }
          return ProcessResult(0, 0, jsonEncode(added), '');
        },
      );
    });

    tearDown(() async => temporary.delete(recursive: true));

    test(
      'appends directories once in order without executing path text',
      () async {
        final directories = service.toolDirectories();
        expect(await service.setupPath(), directories);
        expect(savedPath, directories.join(';'));
        expect(writes, 1);
        expect(await service.setupPath(), isEmpty);
        expect(writes, 1, reason: 'Repeated setup must not write again.');
      },
    );

    test('preserves original entries and skips machine PATH entries', () async {
      final directories = service.toolDirectories();
      const original = r'%USERPROFILE%\Tools;;C:\Existing;';
      savedPath = original;
      machinePath = '${directories.first.toUpperCase()}\\';
      expect(await service.setupPath(), [directories.last]);
      expect(savedPath, '$original${directories.last}');
    });

    test(
      'recognizes expanded variables, quoted paths and trailing separators',
      () async {
        final directories = service.toolDirectories();
        savedPath =
            '"%FLUFFOLD_TEST_TOOL_ROOT%/install/bin/";${directories.last}\\';
        final root = p.dirname(p.dirname(directories.first));
        childEnvironment['FLUFFOLD_TEST_TOOL_ROOT'] = root;
        expect(await service.setupPath(), isEmpty);
        expect(writes, 0);
      },
    );
  }, skip: !Platform.isWindows);
}
