import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';

class ByteRecognitionServiceStub implements ByteRecognitionService {
  const ByteRecognitionServiceStub();

  @override
  bool get isSupported => false;

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<String?> recognizeText({
    required List<AiImageBytes> images,
    String? prompt,
    int? maxTokens,
  }) async {
    return null;
  }

  @override
  Future<String?> generateFromBytes({
    required String prompt,
    required List<AiImageBytes> images,
    int? maxTokens,
  }) async {
    return null;
  }
}
