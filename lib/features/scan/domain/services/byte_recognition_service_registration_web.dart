import 'package:get_it/get_it.dart';
import 'package:medbat/features/scan/data/services/vertex_ai_generation_service.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service_contract.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service_web.dart';

void registerByteRecognitionService(GetIt getIt) {
  if (getIt.isRegistered<ByteRecognitionService>()) return;
  getIt.registerLazySingleton<ByteRecognitionService>(
    () => ByteRecognitionServiceWeb(getIt<VertexAiGenerationService>()),
  );
}
