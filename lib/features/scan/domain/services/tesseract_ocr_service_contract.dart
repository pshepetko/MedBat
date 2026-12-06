import 'dart:typed_data';

abstract interface class TesseractOcrServiceContract {
  bool get isSupported;

  Future<bool> isAvailable();

  Future<String?> recognizeText(
    Uint8List bytes, {
    String languages = 'ukr',
  });
}

class TesseractOcrException implements Exception {
  const TesseractOcrException(this.message);

  final String message;

  @override
  String toString() => 'TesseractOcrException: $message';
}
