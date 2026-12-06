import 'dart:async';
import 'dart:io';
import 'package:medbat/core/config/constants/ai_model_config.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:medbat/features/scan/data/data_source/local/scan_local_data_source.dart';
import 'package:medbat/features/scan/data/data_source/network/scan_network_data_source.dart';
import 'package:medbat/features/scan/data/repository/scan_processing_repository.dart';
import 'package:medbat/features/scan/data/services/ai_generation_coordinator.dart';
import 'package:medbat/features/scan/data/services/ai_provider_resolver.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/scan/domain/repository/scan_repository.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service.dart';
import 'package:medbat/features/scan/domain/services/document_capture_service.dart';
import 'package:medbat/features/scan/domain/services/text_recognition_service.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/services/path_resolver.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

@LazySingleton(as: ScanRepository)
class ScanRepositoryImpl extends Object
    with ScanProcessingRepository
    implements ScanRepository {
  ScanRepositoryImpl(
    this._networkDataSource,
    this._localDataSource,
    this._textRecognitionService,
    this._pathResolver,
    this._aiGenerationCoordinator,
    this._aiProviderResolver,
  );

  final ScanNetworkDataSource _networkDataSource;
  final ScanLocalDataSource _localDataSource;
  final TextRecognitionService _textRecognitionService;
  final PathResolver _pathResolver;
  final AiGenerationCoordinator _aiGenerationCoordinator;
  final AiProviderResolver _aiProviderResolver;

  bool _isStreamActive = false;
  Completer<void>? _streamCompleter;
  bool _shouldCancelGeneration = false;

  DocumentCaptureService get _documentCaptureService =>
      getIt.isRegistered<DocumentCaptureService>()
          ? getIt<DocumentCaptureService>()
          : createDocumentCaptureService();

  @override
  ByteRecognitionService get byteRecognitionService =>
      getIt<ByteRecognitionService>();

  @override
  ScanNetworkDataSource get networkDataSource => _networkDataSource;

  @override
  AiGenerationCoordinator get aiGenerationCoordinator =>
      _aiGenerationCoordinator;

  @override
  TextRecognitionService get textRecognitionService => _textRecognitionService;

  @override
  RecognitionMode get recognitionMode {
    if (!getIt.isRegistered<SharedPreferences>()) {
      return RecognitionMode.auto;
    }
    return RecognitionMode.fromStorage(
      getIt<SharedPreferences>().getString(
        SharedPrefsConstants.recognitionMode,
      ),
    );
  }

  @override
  bool get shouldCancelGeneration => _shouldCancelGeneration;

  @override
  Future<List<String>> scanDocuments() async {
    try {
      final imagePaths =
          await _documentCaptureService.captureImages(maxPages: 10);

      return imagePaths.where((path) => path.isNotEmpty).toList();
    } on PlatformException catch (e) {
      throw Exception('Scanner platform error: ${e.message ?? e.code}');
    } catch (e) {
      throw Exception('Failed to scan: $e');
    }
  }

  @override
  Future<List<String>> scanDocumentsAsPdf({int maxPages = 5}) async {
    try {
      final pdfPath =
          await _documentCaptureService.capturePdf(maxPages: maxPages);

      return pdfPath == null ? [] : [pdfPath];
    } on PlatformException catch (e) {
      throw Exception('PDF Scanner platform error: ${e.message ?? e.code}');
    } catch (e) {
      throw Exception('Failed to scan PDF documents: $e');
    }
  }

  @override
  Future<List<String>> scanDocumentsDefault({int maxPages = 5}) async {
    try {
      return await _documentCaptureService.captureDefault(
        maxPages: maxPages,
      );
    } on PlatformException catch (e) {
      throw Exception('Default Scanner platform error: ${e.message ?? e.code}');
    } catch (e) {
      throw Exception('Failed to scan in default mode: $e');
    }
  }

  @override
  Future<String> saveScannedDocument(String sourcePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final scanDir = Directory(path.join(directory.path, 'scanned_documents'));

      if (!await scanDir.exists()) {
        await scanDir.create(recursive: true);
      }

      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        throw Exception('Source file does not exist: $sourcePath');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(sourcePath);
      final newFileName = 'document_$timestamp$extension';
      final newPath = path.join(scanDir.path, newFileName);

      await sourceFile.copy(newPath);

      return await _pathResolver.toRelative(newPath);
    } catch (e) {
      throw Exception('Failed to save document: $e');
    }
  }

  @override
  Future<List<String>> getSavedDocuments() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final scanDir = Directory(path.join(directory.path, 'scanned_documents'));

      if (!await scanDir.exists()) {
        return [];
      }

      final files = await scanDir
          .list()
          .where((entity) => entity is File)
          .cast<File>()
          .toList();

      final documentPaths = files
          .map((file) => file.path)
          .where((path) => _isValidDocumentFile(path))
          .toList();

      documentPaths.sort((a, b) {
        final aFile = File(a);
        final bFile = File(b);
        return bFile.lastModifiedSync().compareTo(aFile.lastModifiedSync());
      });

      return documentPaths;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> deleteDocument(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete document: $e');
    }
  }

  @override
  Future<void> clearAllDocuments({
    List<String>? scannedImagePaths,
    List<String>? importedImagePaths,
    List<String>? importedPdfPaths,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final scanDir = Directory(path.join(directory.path, 'scanned_documents'));

      if (await scanDir.exists()) {
        await scanDir.delete(recursive: true);
      }

      if (importedImagePaths != null) {
        for (var imagePath in importedImagePaths) {
          try {
            final file = File(imagePath);
            if (await file.exists()) {
              await file.delete();
            }
          } catch (e) {
            debugPrint('Failed to delete imported image $imagePath: $e');
          }
        }
      }

      if (importedPdfPaths != null) {
        for (var pdfPath in importedPdfPaths) {
          try {
            final file = File(pdfPath);
            if (await file.exists()) {
              await file.delete();
            }
          } catch (e) {
            debugPrint('Failed to delete imported PDF $pdfPath: $e');
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to clear all documents: $e');
    }
  }

  bool _isValidDocumentFile(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    return extension == '.jpg' ||
        extension == '.jpeg' ||
        extension == '.png' ||
        extension == '.pdf';
  }

  @override
  Future<ProcessingSession> createProcessingSession({
    required List<String> filePaths,
    required ProcessingOrigin origin,
  }) async {
    final relativePaths =
        await Future.wait(filePaths.map(_pathResolver.toRelative));
    final absolutePaths =
        await _pathResolver.resolveAll(relativePaths);

    final session = ProcessingSession(
      id: const Uuid().v4(),
      filePaths: absolutePaths,
      origin: origin,
      createdAt: DateTime.now(),
    );

    final sessionForDb = session.copyWith(filePaths: relativePaths);
    await _localDataSource.cacheProcessingSession(sessionForDb.toDbCompanion());

    return session;
  }

  @override
  Future<ProcessingSession> createByteProcessingSession({
    required List<DocumentBytesInput> documents,
    required ProcessingOrigin origin,
  }) async {
    final session = ProcessingSession(
      id: const Uuid().v4(),
      filePaths: const [],
      origin: origin,
      createdAt: DateTime.now(),
    );

    await _localDataSource.cacheProcessingSession(session.toDbCompanion());

    return session;
  }

  @override
  Future<List<ProcessingSession>> getProcessingSessions() async {
    final dtos = await _localDataSource.getProcessingSessions();
    final sessions = dtos.map(ProcessingSession.fromDto).toList();

    return Future.wait(sessions.map((s) async {
      final absolutePaths = await _pathResolver.resolveAll(s.filePaths);
      return s.copyWith(filePaths: absolutePaths);
    }));
  }

  @override
  Future<int> editProcessingSession(ProcessingSession session) async {
    final relativePaths =
        await Future.wait(session.filePaths.map(_pathResolver.toRelative));
    final sessionForDb = session.copyWith(filePaths: relativePaths);
    return _localDataSource.updateProcessingSession(
        session.id, sessionForDb.toDbCompanion());
  }

  @override
  Future<int> deleteProcessingSession(ProcessingSession session) async {
    for (final filePath in session.filePaths) {
      final absolutePath = await _pathResolver.toAbsolute(filePath);
      File(absolutePath).delete().ignore();
    }

    return _localDataSource.deleteProcessingSession(session.id);
  }

  @override
  Stream<double> downloadModel() {
    final controller = StreamController<double>();

    _networkDataSource.downloadModel(onProgress: (progress) {
      if (!controller.isClosed) {
        controller.add(progress.toDouble());
      }
    }).then((_) {
      controller.close();
    }).catchError((error) {
      controller.addError(error);
      controller.close();
    });

    return controller.stream;
  }

  @override
  Future<bool> canProcessDocuments() => _aiProviderResolver.canProcessDocuments();

  @override
  Future<bool> checkModelExistence() async {
    return _networkDataSource.checkModelExistence();
  }

  @override
  Stream<double> downloadModelForVariant(AiModelVariant variant) {
    final controller = StreamController<double>();

    _networkDataSource
        .downloadModelForVariant(variant, onProgress: (progress) {
      if (!controller.isClosed) {
        controller.add(progress.toDouble());
      }
    }).then((_) {
      controller.close();
    }).catchError((error) {
      controller.addError(error);
      controller.close();
    });

    return controller.stream;
  }

  @override
  Future<bool> checkModelExistenceForVariant(AiModelVariant variant) async {
    return _networkDataSource.checkModelExistenceForVariant(variant);
  }

  @override
  Future<void> deleteModelForVariant(AiModelVariant variant) async {
    return _networkDataSource.deleteModelForVariant(variant);
  }

  @override
  Stream<double> downloadMmprojForVariant(AiModelVariant variant) {
    final controller = StreamController<double>();

    _networkDataSource
        .downloadMmprojForVariant(variant, onProgress: (progress) {
      if (!controller.isClosed) {
        controller.add(progress.toDouble());
      }
    }).then((_) {
      controller.close();
    }).catchError((error) {
      controller.addError(error);
      controller.close();
    });

    return controller.stream;
  }

  @override
  Future<bool> checkMmprojExistenceForVariant(AiModelVariant variant) async {
    return _networkDataSource.checkMmprojExistenceForVariant(variant);
  }

  @override
  Future<(MappingPatient, MappingResource)> mapBasicInfo(
    List<String> imagePaths, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async {
    return processMapBasicInfo(
      imagePaths,
      maxTokens: maxTokens,
      gpuLayers: gpuLayers,
      threads: threads,
      contextSize: contextSize,
      recognitionMode: recognitionMode,
    );
  }

  @override
  Future<(MappingPatient, MappingResource)> mapBasicInfoFromBytes(
    List<DocumentBytesInput> documents, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) {
    return processMapBasicInfoFromBytes(
      documents,
      maxTokens: maxTokens,
      gpuLayers: gpuLayers,
      threads: threads,
      contextSize: contextSize,
      recognitionMode: recognitionMode,
    );
  }

  @override
  Stream<MappingResourcesWithProgress> mapRemainingResources(
    List<String> imagePaths, {
    String? documentCategory,
    bool useVision = false,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async* {
    try {
      _isStreamActive = true;
      _streamCompleter = Completer<void>();
      _shouldCancelGeneration = false;

      yield* processMapRemainingResources(
        imagePaths,
        documentCategory: documentCategory,
        useVision: useVision,
        maxTokens: maxTokens,
        gpuLayers: gpuLayers,
        threads: threads,
        contextSize: contextSize,
        recognitionMode: recognitionMode,
      );
    } finally {
      await disposeModel();

      _isStreamActive = false;
      _shouldCancelGeneration = false;
      _streamCompleter?.complete();
    }
  }

  @override
  Stream<MappingResourcesWithProgress> mapRemainingResourcesFromBytes(
    List<DocumentBytesInput> documents, {
    String? documentCategory,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async* {
    try {
      _isStreamActive = true;
      _streamCompleter = Completer<void>();
      _shouldCancelGeneration = false;

      yield* processMapRemainingResourcesFromBytes(
        documents,
        documentCategory: documentCategory,
        maxTokens: maxTokens,
        gpuLayers: gpuLayers,
        threads: threads,
        contextSize: contextSize,
        recognitionMode: recognitionMode,
      );
    } finally {
      _isStreamActive = false;
      _shouldCancelGeneration = false;
      _streamCompleter?.complete();
    }
  }

  @override
  Future<void> waitForStreamCompletion() async {
    if (_isStreamActive && _streamCompleter != null && !_streamCompleter!.isCompleted) {
      await _streamCompleter!.future;
    }
  }

  @override
  Future<void> cancelGeneration() async {
    _shouldCancelGeneration = true;
  }

  @override
  Future disposeModel() => _aiGenerationCoordinator.disposeLocal();
}
