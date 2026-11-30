import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readAiImageBytes(String imagePath) {
  return File(imagePath).readAsBytes();
}
