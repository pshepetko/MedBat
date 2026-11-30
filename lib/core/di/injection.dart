import 'package:get_it/get_it.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // Initialize injectable
  await getIt.init();

  if (!getIt.isRegistered<DocumentCaptureService>()) {
    getIt.registerLazySingleton<DocumentCaptureService>(
      createDocumentCaptureService,
    );
  }

  registerByteRecognitionService(getIt);
}

@injectable
class PdfStorageService {
  // Implementation is in the artifact above
}
