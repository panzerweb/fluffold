import 'package:fluffold/src/generators/file_generator.dart';

class FileEntity {
  final String fileNameWithExtension;
  final String content;

  FileEntity({required this.fileNameWithExtension, required this.content});
}

class FileGenerationResult {
  final String fileName;
  final String path;
  final FileGenerationStatus status;

  const FileGenerationResult({
    required this.fileName,
    required this.path,
    required this.status,
  });
}
