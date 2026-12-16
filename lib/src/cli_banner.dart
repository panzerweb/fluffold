import 'dart:io';

class CliBanner {
  const CliBanner._();

  static const cyan = '\x1B[36m';
  static const green = '\x1B[32m';
  static const gray = '\x1B[90m';
  static const bold = '\x1B[1m';
  static const reset = '\x1B[0m';

  static String _style(String text, String style) {
    return stdout.supportsAnsiEscapes ? '$style$text$reset' : text;
  }

  static void display() {
    _displayLogo();
    _displayDescription();
  }

  static void _displayLogo() {
    const banner = r'''
 _____ _        __  __       _     _
|  ___| |_   _ / _|/ _| ___ | | __| |
| |_  | | | | | |_| |_ / _ \| |/ _` |
|  _| | | |_| |  _|  _| (_) | | (_| |
|_|   |_|\__,_|_| |_|  \___/|_|\__,_|
''';

    stdout.writeln(_style(banner, '$cyan$bold'));
  }

  static void _displayDescription() {
    stdout.writeln(_style('Flutter Scaffolding CLI', bold));
    stdout.writeln(_style('Build faster. Structure better.', gray));
    stdout.writeln();
  }

  static void displayExamples() {
    stdout.writeln(_style('COMMAND EXAMPLES', '$cyan$bold'));
    stdout.writeln();

    stdout.writeln(_style('Project Creation', bold));

    _example(
      'fluffold create app_name',
      'Create a Flutter project using default settings.',
    );

    _example(
      'fluffold create app_name --state bloc',
      'Create a project with Bloc state management.',
    );

    stdout.writeln(_style('  Supported: bloc, riverpod, provider', gray));

    stdout.writeln();

    stdout.writeln(_style('Foundation Generation', bold));

    _example(
      'fluffold generate-files',
      'Generate routing, dependency injection, styles, and more.',
    );

    _example(
      'fluffold generate-files --force',
      'Regenerate and overwrite existing foundational files.',
    );

    stdout.writeln(_style('Environment Setup (Windows)', bold));
    _example('fluffold doctor', 'Check the development environment.');
    _example(
      'fluffold setup-path',
      'Configure Dart CLI tool directories in PATH.',
    );

    stdout.writeln();
  }

  static void _example(String command, String description) {
    stdout.writeln('  ${_style(command, green)}');
    stdout.writeln('  ${_style(description, gray)}');
    stdout.writeln();
  }
}
