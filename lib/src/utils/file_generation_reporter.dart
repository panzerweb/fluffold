import 'dart:io';

import 'package:fluffold/src/models/file_entity.dart';
import 'package:fluffold/src/generators/file_generator.dart';

class FileGenerationReporter {
  const FileGenerationReporter._();

  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _cyan = '\x1B[36m';
  static const _reset = '\x1B[0m';

  static void display(List<FileGenerationResult> results) {
    int created = 0;
    int overwritten = 0;
    int skipped = 0;

    for (final result in results) {
      switch (result.status) {
        case FileGenerationStatus.created:
          created++;
          _printStatus('CREATED', result.path, result.fileName, _green);
          break;

        case FileGenerationStatus.overwritten:
          overwritten++;
          _printStatus('OVERWRITTEN', result.path, result.fileName, _cyan);
          break;

        case FileGenerationStatus.skipped:
          skipped++;
          _printStatus('SKIPPED', result.path, result.fileName, _yellow);
          break;
      }
    }

    stdout.writeln();
    stdout.writeln('Files generated successfully!');
    stdout.writeln('$created created');
    stdout.writeln('$skipped skipped');
    stdout.writeln('$overwritten overwritten');
  }

  static void _printStatus(
    String status,
    String filePath,
    String fileName,
    String color,
  ) {
    final label = status.padRight(12);

    if (stdout.supportsAnsiEscapes) {
      stdout.writeln('$color$label$_reset $filePath/$fileName');
    } else {
      stdout.writeln('$label $filePath/$fileName');
    }
  }
}
