import 'dart:typed_data';

import 'package:medbat/features/scan/domain/services/tesseract_ocr_service_contract.dart';

TesseractOcrServiceContract createTesseractOcrService() =>
    const TesseractOcrService();

class TesseractOcrService implements TesseractOcrServiceContract {
  const TesseractOcrService();

  @override
  bool get isSupported => false;

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<String?> recognizeText(
    Uint8List bytes, {
    String languages = 'ukr',
  }) async =>
      null;
}
