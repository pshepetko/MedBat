import 'dart:io';
import 'dart:typed_data';

import 'package:medbat/features/scan/data/utils/image_bytes_normalizer.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<T> withNormalizedScanImages<T>(
  List<String> imagePaths,
  Future<T> Function(List<String> normalizedPaths) run,
) async {
  if (imagePaths.isEmpty) return run(imagePaths);

  final Directory tempDir;
  try {
    tempDir = await getTemporaryDirectory();
  } catch (_) {
    return run(imagePaths);
  }

  final tempFiles = <File>[];
  final normalizedPaths = <String>[];

  try {
    for (var i = 0; i < imagePaths.length; i++) {
      final imagePath = imagePaths[i];

      if (p.extension(imagePath).toLowerCase() == '.pdf') {
        normalizedPaths.add(imagePath);
        continue;
      }

      try {
        final source = File(imagePath);
        if (!await source.exists()) {
          normalizedPaths.add(imagePath);
          continue;
        }

        final originalBytes = await source.readAsBytes();
        final normalizedBytes = await ImageBytesNormalizer.normalize(
          originalBytes,
        );

        final extension = _extensionFor(normalizedBytes, imagePath);
        final tempFile = File(
          p.join(
            tempDir.path,
            'scan_norm_${DateTime.now().microsecondsSinceEpoch}_$i$extension',
          ),
        );
        await tempFile.writeAsBytes(normalizedBytes, flush: true);

        tempFiles.add(tempFile);
        normalizedPaths.add(tempFile.path);
      } catch (_) {
        normalizedPaths.add(imagePath);
      }
    }

    return await run(normalizedPaths);
  } finally {
    for (final tempFile in tempFiles) {
      try {
        if (await tempFile.exists()) await tempFile.delete();
      } catch (_) {}
    }
  }
}

String _extensionFor(Uint8List bytes, String originalPath) {
  if (_isJpeg(bytes)) return '.jpg';

  final extension = p.extension(originalPath).toLowerCase();
  return extension.isEmpty ? '.jpg' : extension;
}

bool _isJpeg(Uint8List bytes) {
  return bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
}
