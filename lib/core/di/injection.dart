import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:medbat/core/data/local/app_database.dart';
import 'package:medbat/core/navigation/app_router.dart';
import 'package:medbat/core/services/external_files_service.dart';
import 'package:medbat/core/services/path_resolver.dart';
import 'package:medbat/core/services/pdf_storage_service.dart';
import 'package:medbat/core/services/share_intent_service.dart';
import 'package:medbat/features/dashboard/presentation/helpers/page_view_navigation_controller.dart';
import 'package:medbat/features/scan/data/services/pdf_generation_service.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service.dart';
import 'package:medbat/features/scan/domain/services/document_capture_service.dart';
import 'package:medbat/features/scan/domain/services/document_reference_service.dart';
import 'package:medbat/features/scan/domain/services/ocr_processing_service.dart';
import 'package:medbat/features/scan/domain/services/text_recognition_service.dart';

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

  if (!getIt.isRegistered<ShareIntentService>()) {
    getIt.registerLazySingleton<ShareIntentService>(
      () => ShareIntentService(
        getIt<ExternalFilesService>(),
        getIt<AppRouter>(),
        getIt<PageViewNavigationController>(),
        getIt<PathResolver>(),
      ),
    );
  }

  if (!getIt.isRegistered<PdfStorageService>()) {
    getIt.registerFactory<PdfStorageService>(
      () => PdfStorageService(getIt<PathResolver>()),
    );
  }

  if (!getIt.isRegistered<OcrProcessingHelper>()) {
    getIt.registerFactory<OcrProcessingHelper>(
      () => OcrProcessingHelper(getIt<TextRecognitionService>()),
    );
  }

  if (!getIt.isRegistered<DocumentReferenceService>()) {
    getIt.registerFactory<DocumentReferenceService>(
      () => DocumentReferenceService(
        getIt<AppDatabase>(),
        getIt<PdfGenerationService>(),
        getIt<PathResolver>(),
      ),
    );
  }
}
