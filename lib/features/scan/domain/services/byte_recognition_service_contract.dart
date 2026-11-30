import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';

abstract interface class ByteRecognitionService {
  bool get isSupported;

  Future<bool> isAvailable();

  Future<String?> recognizeText({
    required List<AiImageBytes> images,
    String? prompt,
    int? maxTokens,
  });

  Future<String?> generateFromBytes({
    required String prompt,
    required List<AiImageBytes> images,
    int? maxTokens,
  });
}
