import 'package:get_it/get_it.dart';
import 'package:healthwithme/features/scan/data/services/vertex_ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_io.dart';
import 'package:healthwithme/features/scan/domain/services/ocr_processing_service.dart';

void registerByteRecognitionService(GetIt getIt) {
  if (getIt.isRegistered<ByteRecognitionService>()) return;
  getIt.registerLazySingleton<ByteRecognitionService>(
    () => ByteRecognitionServiceIo(
      getIt<OcrProcessingHelper>(),
      getIt<VertexAiGenerationService>(),
    ),
  );
}
