import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<List<String>> existingFilePaths(Iterable<String> paths) async {
  final existingPaths = <String>[];

  for (final path in paths) {
    if (path.isEmpty) continue;
    if (await File(path).exists()) {
      existingPaths.add(path);
    }
  }

  return existingPaths;
}

Future<List<String>> persistImportedFiles(List<String> filePaths) async {
  final persistedPaths = <String>[];

  for (final filePath in filePaths) {
    final sourceFile = File(filePath);
    if (await sourceFile.exists()) {
      persistedPaths.add(await _persistImportedFile(sourceFile));
    }
  }

  return persistedPaths;
}

Future<String> _persistImportedFile(File sourceFile) async {
  final docsDir = await getApplicationDocumentsDirectory();
  final importsDir = Directory('${docsDir.path}/imports');
  if (!await importsDir.exists()) {
    await importsDir.create(recursive: true);
  }

  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final extension = p.extension(sourceFile.path);
  final baseName = p.basenameWithoutExtension(sourceFile.path);
  final fileName = '${baseName}_$timestamp$extension';
  final destPath = '${importsDir.path}/$fileName';

  await sourceFile.copy(destPath);
  return destPath;
}
