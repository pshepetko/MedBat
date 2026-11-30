import 'package:get_it/get_it.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_stub.dart';

void registerByteRecognitionService(GetIt getIt) {
  if (getIt.isRegistered<ByteRecognitionService>()) return;
  getIt.registerLazySingleton<ByteRecognitionService>(
    () => const ByteRecognitionServiceStub(),
  );
}
