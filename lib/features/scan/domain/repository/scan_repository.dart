import 'package:medbat/core/config/constants/ai_model_config.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';

abstract class ScanRepository {
  Future<List<String>> scanDocuments();

  Future<List<String>> scanDocumentsAsPdf({int maxPages = 5});

  Future<List<String>> scanDocumentsDefault({int maxPages = 5});

  Future<String> saveScannedDocument(String sourcePath);

  Future<List<String>> getSavedDocuments();

  Future<void> deleteDocument(String imagePath);

  Future<void> clearAllDocuments();

  Future<ProcessingSession> createProcessingSession({
    required List<String> filePaths,
    required ProcessingOrigin origin,
  });

  Future<ProcessingSession> createByteProcessingSession({
    required List<DocumentBytesInput> documents,
    required ProcessingOrigin origin,
  });

  Future<List<ProcessingSession>> getProcessingSessions();

  Future<int> editProcessingSession(ProcessingSession session);

  Future<int> deleteProcessingSession(ProcessingSession session);

  Stream<double> downloadModel();

  Stream<double> downloadModelForVariant(AiModelVariant variant);

  /// Whether documents can be processed by any available provider (cloud with
  /// consent + Firebase, or a compatible on-device model). Provider-agnostic.
  Future<bool> canProcessDocuments();

  /// Whether the on-device GGUF model file exists. Intended for explicit
  /// download / local model management flows, not as a processing gate.
  Future<bool> checkModelExistence();

  Future<bool> checkModelExistenceForVariant(AiModelVariant variant);

  Future<void> deleteModelForVariant(AiModelVariant variant);

  Stream<double> downloadMmprojForVariant(AiModelVariant variant);

  Future<bool> checkMmprojExistenceForVariant(AiModelVariant variant);

  Future<MappingResource> mapContainerOnly(
    String ocrText, {
    int? maxTokens,
    int? threads,
    int? contextSize,
  });

  Future<(MappingPatient, MappingResource)> mapBasicInfo(
    List<String> imagePaths, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  });

  Stream<MappingResourcesWithProgress> mapRemainingResources(
    List<String> imagePaths, {
    String? documentCategory,
    bool useVision = false,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  });

  Future<(MappingPatient, MappingResource)> mapBasicInfoFromBytes(
    List<DocumentBytesInput> documents, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  });

  Stream<MappingResourcesWithProgress> mapRemainingResourcesFromBytes(
    List<DocumentBytesInput> documents, {
    String? documentCategory,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  });

  Future<void> cancelGeneration();

  Future<void> waitForStreamCompletion();

  Future disposeModel();
}

typedef MappingResourcesWithProgress = (List<MappingResource>, double);
