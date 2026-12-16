import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:fluffold/src/services/environment_service.dart';

class SetupPathCommand extends Command<void> {
  final EnvironmentService environmentService;
  final StringSink output;
  final StringSink errorOutput;
  final void Function(int) _setExitCode;

  SetupPathCommand({
    required this.environmentService,
    StringSink? output,
    StringSink? errorOutput,
    void Function(int)? setExitCode,
  }) : output = output ?? stdout,
       errorOutput = errorOutput ?? stderr,
       _setExitCode = setExitCode ?? ((code) => exitCode = code);

  @override
  String get name => 'setup-path';

  @override
  String get description =>
      'Add Dart CLI tool directories to your Windows user PATH.';

  @override
  Future<void> run() async {
    if (argResults!.rest.isNotEmpty) {
      usageException('setup-path does not accept arguments.');
    }
    try {
      final added = await environmentService.setupPath();
      for (final directory in added) {
        output.writeln('Added to PATH: $directory');
      }
      output.writeln(
        added.isEmpty ? 'PATH already configured.' : 'PATH configured.',
      );
      output.writeln('Restart your terminal to use it.');
      _setExitCode(0);
    } on EnvironmentSetupException catch (error) {
      errorOutput.writeln(error);
      _setExitCode(1);
    }
  }
}
