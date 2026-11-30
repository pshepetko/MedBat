import 'dart:io';

import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';
import 'package:healthwithme/features/scan/domain/services/ocr_processing_service.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ByteRecognitionServiceIo implements ByteRecognitionService {
  ByteRecognitionServiceIo(this._ocrProcessingHelper, this._aiGenerationService);

  final OcrProcessingHelper _ocrProcessingHelper;
  final AiGenerationService _aiGenerationService;

  @override
  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  @override
  Future<bool> isAvailable() async => isSupported;

  @override
  Future<String?> recognizeText({
    required List<AiImageBytes> images,
    String? prompt,
    int? maxTokens,
  }) async {
    if (images.isEmpty) return null;

    final tempDir = await getTemporaryDirectory();
    final tempPaths = <String>[];

    try {
      for (var i = 0; i < images.length; i++) {
        final extension = _extensionForMime(images[i].mimeType);
        final file = File(path.join(
          tempDir.path,
          'byte_ocr_${DateTime.now().microsecondsSinceEpoch}_$i$extension',
        ));
        await file.writeAsBytes(images[i].bytes, flush: true);
        tempPaths.add(file.path);
      }

      final text = await _ocrProcessingHelper.processOcrForImages(tempPaths);
      final trimmed = text.trim();
      return trimmed.isEmpty ? null : trimmed;
    } finally {
      for (final tempPath in tempPaths) {
        try {
          final file = File(tempPath);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }

  @override
  Future<String?> generateFromBytes({
    required String prompt,
    required List<AiImageBytes> images,
    int? maxTokens,
  }) {
    if (images.isEmpty) return Future.value(null);
    return _aiGenerationService.generateVisionFromBytes(
      prompt: prompt,
      images: images,
      maxTokens: maxTokens,
    );
  }

  String _extensionForMime(String mimeType) {
    switch (mimeType.toLowerCase()) {
      case 'image/png':
        return '.png';
      case 'image/webp':
        return '.webp';
      case 'image/heic':
      case 'image/heif':
        return '.heic';
      case 'image/jpeg':
      case 'image/jpg':
      default:
        return '.jpg';
    }
  }
}
