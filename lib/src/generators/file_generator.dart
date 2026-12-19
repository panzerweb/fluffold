import 'dart:io';
import 'package:fluffold/src/models/file_entity.dart';
import 'package:path/path.dart' as p;

/*
Default behavior — safe generation:
  await fileGenerator.generateFile(
    path: servicesPath,
    fileNameWithExtension: 'service_locator.dart',
    content: fileContent,
  );


Explicitly allow overwriting:
  await fileGenerator.generateFile(
    path: servicesPath,
    fileNameWithExtension: 'service_locator.dart',
    content: fileContent,
    overwrite: true,
  );
*/

enum FileGenerationStatus { created, overwritten, skipped }

class FileGenerator {
  Future<FileGenerationResult> generateFile({
    required String path,
    required String fileNameWithExtension,
    required String content,
    bool overwrite = false,
  }) async {
    final file = File(p.join(path, fileNameWithExtension));
    final exists = await file.exists();

    if (exists && !overwrite) {
      return FileGenerationResult(
        fileName: fileNameWithExtension,
        path: file.path,
        status: FileGenerationStatus.skipped,
      );
    }

    await file.parent.create(recursive: true);
    await file.writeAsString(content);

    return FileGenerationResult(
      fileName: fileNameWithExtension,
      path: file.path,
      status: exists
          ? FileGenerationStatus.overwritten
          : FileGenerationStatus.created,
    );
  }

  Future<List<FileGenerationResult>> generateMultipleFiles({
    required String path,
    required List<FileEntity> files,
    bool overwrite = false,
  }) async {
    // 1. Ensure the target folder exists once
    await Directory(path).create(recursive: true);
    // 2. Join each file name individually with the base folder path and write
    return Future.wait(
      files.map(
        (fileEntity) => generateFile(
          path: path,
          fileNameWithExtension: fileEntity.fileNameWithExtension,
          content: fileEntity.content,
          overwrite: overwrite,
        ),
      ),
    );
  }
}
