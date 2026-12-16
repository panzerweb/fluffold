import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/src/services/environment_service.dart';

class DoctorCommand extends Command<void> {
  final EnvironmentService environmentService;
  final StringSink output;
  final StringSink errorOutput;
  final bool Function() _isInteractive;
  final String? Function() _readLine;
  final void Function(int) _setExitCode;

  DoctorCommand({
    required this.environmentService,
    StringSink? output,
    StringSink? errorOutput,
    bool Function()? isInteractive,
    String? Function()? readLine,
    void Function(int)? setExitCode,
  }) : output = output ?? stdout,
       errorOutput = errorOutput ?? stderr,
       _isInteractive = isInteractive ?? (() => stdin.hasTerminal),
       _readLine = readLine ?? stdin.readLineSync,
       _setExitCode = setExitCode ?? ((code) => exitCode = code);

  @override
  String get name => 'doctor';

  @override
  String get description =>
      'Check the Fluffold development environment (Windows).';

  @override
  Future<void> run() async {
    if (argResults!.rest.isNotEmpty) {
      usageException('doctor does not accept arguments.');
    }
    output.writeln('Fluffold Doctor');
    output.writeln('Checking development environment...');
    if (!environmentService.isWindows) {
      errorOutput.writeln('Fluffold doctor currently supports Windows only.');
      _setExitCode(1);
      return;
    }

    var checksPassed = true;
    for (final tool in {
      'dart': 'Dart SDK',
      'flutter': 'Flutter SDK',
      'git': 'Git',
    }.entries) {
      final check = await environmentService.checkCommand(tool.key, tool.value);
      if (check.available) {
        output.writeln('[OK] ${check.label} detected');
      } else {
        checksPassed = false;
        output.writeln('[!] ${check.label} unavailable. ${check.problem}');
      }
    }
    final installed = await environmentService.isFluffoldInstalled();
    output.writeln(
      installed
          ? '[OK] Fluffold installation detected'
          : '[!] Fluffold global installation not detected.',
    );
    checksPassed = checksPassed && installed;

    final missing = environmentService.missingToolDirectories();
    var pathConfigured = missing.isEmpty;
    for (final directory in missing) {
      output.writeln(
        '[!] Dart CLI tools directory missing from PATH: $directory',
      );
    }
    if (missing.isNotEmpty) {
      if (_isInteractive()) {
        output.write('Would you like to configure PATH? (y/N) ');
        final answer = _readLine()?.trim().toLowerCase();
        if (answer == 'y' || answer == 'yes') {
          try {
            final added = await environmentService.setupPath();
            for (final directory in added) {
              output.writeln('Added to PATH: $directory');
            }
            output.writeln('PATH configured. Restart your terminal to use it.');
            pathConfigured = true;
          } on EnvironmentSetupException catch (error) {
            errorOutput.writeln(error);
          }
        }
      } else {
        output.writeln('Run fluffold setup-path to configure your user PATH.');
      }
    }
    _setExitCode(checksPassed && pathConfigured ? 0 : 1);
  }
}
