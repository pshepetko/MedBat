import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';

const String _defaultRecognitionPrompt =
    'Extract all visible text from the provided document image(s). '
    'Return only the extracted text, preserving line breaks. '
    'Do not add commentary or markdown fences.';

class ByteRecognitionServiceWeb implements ByteRecognitionService {
  ByteRecognitionServiceWeb(this._aiGenerationService);

  final AiGenerationService _aiGenerationService;

  @override
  bool get isSupported => true;

  @override
  Future<bool> isAvailable() => _aiGenerationService.isAvailable();

  @override
  Future<String?> recognizeText({
    required List<AiImageBytes> images,
    String? prompt,
    int? maxTokens,
  }) {
    if (images.isEmpty) return Future.value(null);

    final requestedPrompt = prompt?.trim();
    final effectivePrompt = requestedPrompt == null || requestedPrompt.isEmpty
        ? _defaultRecognitionPrompt
        : requestedPrompt;

    return _aiGenerationService.generateVisionFromBytes(
      prompt: effectivePrompt,
      images: images,
      maxTokens: maxTokens,
    );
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
}
