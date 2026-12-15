import 'dart:io';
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
class FileGenerator {
  Future<void> generateFile({
    required String path,
    required String fileNameWithExtension,
    required String content,
    bool overwrite = false,
  }) async {
    final file = File(p.join(path, fileNameWithExtension));

    if (await file.exists() && !overwrite) {
      throw FileSystemException(
        'File already exists. Overwriting is disabled.',
        file.path,
      );
    }

    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }
}
