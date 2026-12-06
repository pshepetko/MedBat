import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:medbat/features/scan/data/utils/image_bytes_normalizer.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/services/scan_log_buffer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medbat/core/l10n/l10n.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_diagnostic_report.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_encounter.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/domain/entity/staged_resource.dart';
import 'package:medbat/features/scan/domain/repository/scan_repository.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service.dart';
import 'package:medbat/features/scan/domain/services/byte_session_store.dart';
import 'package:medbat/features/scan/domain/services/ocr_processing_service.dart';
import 'package:medbat/features/scan/domain/services/tesseract_ocr_service.dart';
import 'package:medbat/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:medbat/features/scan/presentation/helpers/local_file_access.dart';

const String _tesseractOcrConsolePrefix = '[TESSERACT_OCR_UKR_ENG]';

mixin ScanSessionHandler on Bloc<ScanEvent, ScanState> {
  OcrProcessingHelper get ocrProcessingHelper;
  ScanRepository get scanRepository;
  ByteRecognitionService get byteRecognitionService;

  void updateSession(
    Emitter<ScanState> emit, {
    required String sessionId,
    double? progress,
    ProcessingStatus? status,
    List<MappingResource>? resources,
    StagedPatient? patient,
    StagedEncounter? encounter,
    StagedDiagnosticReport? diagnosticReport,
    bool? isDocumentAttached,
    bool updateDb = false,
  });

  void startNextPendingSession();

  Future<void> onDocumentImported(
    DocumentImported event,
    Emitter<ScanState> emit,
  ) async {
    emit(state.copyWith(status: const ScanStatus.loading()));
    try {
      final persistedPaths = await persistImportedFiles(event.filePaths);

      if (persistedPaths.isEmpty) {
        emit(
          state.copyWith(
            status: ScanStatus.failure(
              error: currentAppLocalizations.noValidFilesFound,
            ),
          ),
        );
        return;
      }

      final orderedPaths = persistedPaths.length > 1
          ? await _autoReorderByPageNumber(persistedPaths)
          : persistedPaths;

      await createSession(
        emit,
        filePaths: orderedPaths,
        origin: ProcessingOrigin.import,
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ScanStatus.failure(
            error: currentAppLocalizations.failedToImportDocument('$e'),
          ),
        ),
      );
    }
  }

  Future<void> onDocumentBytesImported(
    DocumentBytesImported event,
    Emitter<ScanState> emit,
  ) async {
    emit(state.copyWith(status: const ScanStatus.loading()));
    try {
      if (event.documents.isEmpty) {
        emit(
          state.copyWith(
            status: ScanStatus.failure(
              error: currentAppLocalizations.noReadableFilesFound,
            ),
          ),
        );
        return;
      }

      final session = await scanRepository.createByteProcessingSession(
        documents: event.documents,
        origin: event.origin,
      );
      ByteSessionStore.put(session.id, event.documents);
      unawaited(_logWebTesseractOcr(event.documents));

      emit(
        state.copyWith(
          status: ScanStatus.sessionCreated(session: session),
          sessions: [session, ...state.sessions],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ScanStatus.failure(
            error: currentAppLocalizations.failedToImportDocument('$e'),
          ),
        ),
      );
    }
  }

  Future<void> _logWebTesseractOcr(List<DocumentBytesInput> documents) async {
    if (!kIsWeb) return;

    final imageDocuments = documents
        .where(
          (document) =>
              document.mimeType.toLowerCase().startsWith('image/') &&
              document.bytes.isNotEmpty,
        )
        .toList();
    if (imageDocuments.isEmpty) return;

    final service = createTesseractOcrService();
    if (!service.isSupported) return;

    for (final document in imageDocuments) {
      try {
        final normalized = await ImageBytesNormalizer.normalize(document.bytes);
        final text = await service
            .recognizeText(normalized, languages: 'ukr+eng')
            .timeout(const Duration(seconds: 120));

        if (text == null || text.trim().isEmpty) {
          debugPrint(
            '$_tesseractOcrConsolePrefix ${document.name}: no text recognized',
          );
          continue;
        }

        debugPrint(
          '$_tesseractOcrConsolePrefix ${document.name}: BEGIN\n'
          '$text\n'
          '$_tesseractOcrConsolePrefix ${document.name}: END',
        );
      } on TesseractOcrException catch (error) {
        debugPrint(
          '$_tesseractOcrConsolePrefix ${document.name}: '
          'OCR failed: ${error.message}',
        );
      } on TimeoutException {
        debugPrint(
          '$_tesseractOcrConsolePrefix ${document.name}: OCR timed out',
        );
      } catch (error) {
        debugPrint(
          '$_tesseractOcrConsolePrefix ${document.name}: '
          'OCR failed: $error',
        );
      }
    }
  }

  Future createSession(
    Emitter<ScanState> emit, {
    required List<String> filePaths,
    required ProcessingOrigin origin,
  }) async {
    final session = await scanRepository.createProcessingSession(
      filePaths: filePaths,
      origin: origin,
    );

    emit(
      state.copyWith(
        status: ScanStatus.sessionCreated(session: session),
        sessions: [session, ...state.sessions],
      ),
    );
  }

  void onScanSessionChangedProgress(
    ScanSessionChangedProgress event,
    Emitter<ScanState> emit,
  ) {
    final newSessions = [...state.sessions]
      ..removeWhere((session) => session.id == event.session.id);

    emit(state.copyWith(sessions: [event.session, ...newSessions]));

    if (event.session.status == ProcessingStatus.draft) {
      scanRepository.editProcessingSession(event.session);
    }
  }

  void onScanSessionCleared(
    ScanSessionCleared event,
    Emitter<ScanState> emit,
  ) async {
    try {
      if (event.session.isProcessing) {
        emit(
          state.copyWith(
            status: const ScanStatus.loading(),
            deletingSessionId: event.session.id,
          ),
        );

        try {
          await scanRepository.cancelGeneration();
          await scanRepository.waitForStreamCompletion();
        } catch (error) {
          debugPrint('[ScanSessionCleared] cancel failed: $error');
        }
      }

      final newSessions = [...state.sessions]
        ..removeWhere((session) => session.id == event.session.id);

      final updatedImageMap = Map<String, List<String>>.from(
        state.sessionImagePaths,
      )..remove(event.session.id);

      emit(
        state.copyWith(
          sessions: newSessions,
          sessionImagePaths: updatedImageMap,
          status: const ScanStatus.initial(),
          deletingSessionId: null,
        ),
      );

      await scanRepository.deleteProcessingSession(event.session);
      ByteSessionStore.remove(event.session.id);

      final hasPendingSessions = newSessions.any(
        (s) => s.status == ProcessingStatus.pending,
      );

      if (hasPendingSessions) {
        await Future.delayed(const Duration(milliseconds: 100));
        startNextPendingSession();
      }
    } on Exception catch (e) {
      emit(
        state.copyWith(
          status: ScanStatus.failure(error: e.toString()),
          deletingSessionId: null,
        ),
      );
    }
  }

  Future<void> onScanSessionActivated(
    ScanSessionActivated event,
    Emitter<ScanState> emit,
  ) async {
    final anotherSessionProcessing = state.sessions.any(
      (s) => s.id != event.sessionId && s.isProcessing,
    );

    try {
      final session = state.sessions.firstWhere((s) => s.id == event.sessionId);
      final byteDocuments = ByteSessionStore.get(event.sessionId);

      if (byteDocuments != null && byteDocuments.isNotEmpty) {
        emit(
          state.copyWith(
            allImagePathsForOCR: const [],
            displayedSessionId: event.sessionId,
          ),
        );

        if (anotherSessionProcessing &&
            session.status != ProcessingStatus.draft) {
          return;
        }

        if (session.status == ProcessingStatus.pending) {
          // Bytes can be processed by the byte recognizer or, when it is
          // unavailable, delegated to a configured external A2A agent. The
          // repository check is A2A-aware, so an enabled delegation must not be
          // blocked by a missing local/cloud AI provider.
          final canRecognize = await byteRecognitionService.isAvailable();
          final canProcess =
              canRecognize || await scanRepository.canProcessDocuments();
          if (canProcess) {
            add(ScanMappingInitiated(sessionId: event.sessionId));
          } else {
            emit(
              state.copyWith(
                status: ScanStatus.failure(
                  error: currentAppLocalizations.cloudAiUnavailable,
                ),
              ),
            );
          }
        }
        return;
      }

      final cachedImages = state.sessionImagePaths[event.sessionId];

      List<String> allImages;
      if (cachedImages != null && cachedImages.isNotEmpty) {
        allImages = cachedImages;
      } else {
        if (!anotherSessionProcessing) {
          emit(state.copyWith(status: const ScanStatus.convertingPdfs()));
        }
        allImages = await ocrProcessingHelper.prepareAllImages(
          filePaths: session.filePaths,
        );
      }

      final updatedImageMap = Map<String, List<String>>.from(
        state.sessionImagePaths,
      )..[event.sessionId] = allImages;

      emit(
        state.copyWith(
          allImagePathsForOCR: allImages,
          sessionImagePaths: updatedImageMap,
        ),
      );

      if (anotherSessionProcessing &&
          session.status != ProcessingStatus.draft) {
        return;
      }

      emit(state.copyWith(displayedSessionId: event.sessionId));

      if (session.status == ProcessingStatus.pending) {
        try {
          final canProcess = await scanRepository.canProcessDocuments();

          if (canProcess) {
            add(ScanMappingInitiated(sessionId: event.sessionId));
          } else {
            emit(state.copyWith(status: const ScanStatus.initial()));
          }
        } catch (e) {
          emit(state.copyWith(status: const ScanStatus.initial()));
        }
      }
    } catch (e) {
      emit(state.copyWith(status: ScanStatus.failure(error: e.toString())));
    }
  }

  Future<void> onScanPagesReordered(
    ScanPagesReordered event,
    Emitter<ScanState> emit,
  ) async {
    final sessionIndex = state.sessions.indexWhere(
      (s) => s.id == event.sessionId,
    );
    if (sessionIndex == -1) return;

    final updatedSession = state.sessions[sessionIndex].copyWith(
      filePaths: event.reorderedPaths,
    );
    final updatedSessions = [...state.sessions];
    updatedSessions[sessionIndex] = updatedSession;

    final updatedImageMap = Map<String, List<String>>.from(
      state.sessionImagePaths,
    )..[event.sessionId] = event.reorderedPaths;

    emit(
      state.copyWith(
        sessions: updatedSessions,
        sessionImagePaths: updatedImageMap,
      ),
    );

    await scanRepository.editProcessingSession(updatedSession);
  }

  void onScanResourceChanged(
    ScanResourceChanged event,
    Emitter<ScanState> emit,
  ) {
    final activeSession = state.sessions.firstWhere(
      (s) => s.id == event.sessionId,
    );

    if (event.isDraftPatient == true) {
      MappingPatient draftPatient;
      ImportMode newMode;

      if (activeSession.patient.mode == ImportMode.linkExisting &&
          activeSession.patient.existing != null) {
        draftPatient =
            activeSession.patient.draft ??
            MappingPatient.fromFhirResource(activeSession.patient.existing!);
        newMode = ImportMode.linkExisting;
        ScanLogBuffer.instance.log(
          '[${DateTime.now().toIso8601String().substring(11, 23)}][ScanAI] patient modified: ${event.propertyKey} changed, will create new patient',
        );
      } else {
        draftPatient = activeSession.patient.draft ?? const MappingPatient();
        newMode = activeSession.patient.mode;
      }

      updateSession(
        emit,
        sessionId: event.sessionId,
        patient: StagedPatient(
          draft:
              draftPatient.copyWithMap({event.propertyKey: event.newValue})
                  as MappingPatient,
          existing: activeSession.patient.existing,
          mode: newMode,
        ),
        updateDb: true,
      );
      return;
    }

    if (event.isDraftDiagnosticReport == true) {
      MappingDiagnosticReport draftReport =
          activeSession.diagnosticReport?.draft ??
          const MappingDiagnosticReport();

      updateSession(
        emit,
        sessionId: event.sessionId,
        diagnosticReport:
            (activeSession.diagnosticReport ?? const StagedDiagnosticReport())
                .copyWith(
                  draft:
                      draftReport.copyWithMap({
                            event.propertyKey: event.newValue,
                          })
                          as MappingDiagnosticReport,
                ),
      );
      return;
    }

    if (event.isDraftEncounter == true) {
      final existingEncounter = activeSession.encounter.existing;
      MappingEncounter draftEncounter =
          activeSession.encounter.draft ??
          (existingEncounter != null
              ? MappingEncounter.fromFhirResource(existingEncounter)
              : const MappingEncounter());

      updateSession(
        emit,
        sessionId: event.sessionId,
        encounter: activeSession.encounter.copyWith(
          draft:
              draftEncounter.copyWithMap({event.propertyKey: event.newValue})
                  as MappingEncounter,
        ),
      );
      return;
    }

    MappingResource updatedResource = activeSession.resources[event.index]
        .copyWithMap({event.propertyKey: event.newValue});

    final newResources = [...activeSession.resources];
    newResources[event.index] = updatedResource;

    updateSession(
      emit,
      sessionId: event.sessionId,
      resources: newResources,
      updateDb: true,
    );
  }

  void onScanPatientReverted(
    ScanPatientReverted event,
    Emitter<ScanState> emit,
  ) {
    final activeSession = state.sessions.firstWhere(
      (s) => s.id == event.sessionId,
    );
    if (activeSession.patient.existing == null) return;

    updateSession(
      emit,
      sessionId: event.sessionId,
      patient: StagedPatient(
        existing: activeSession.patient.existing,
        mode: ImportMode.linkExisting,
      ),
      updateDb: true,
    );
  }

  void onScanResourceRemoved(
    ScanResourceRemoved event,
    Emitter<ScanState> emit,
  ) {
    final activeSession = state.sessions.firstWhere(
      (s) => s.id == event.sessionId,
    );
    final newResources = [...activeSession.resources];
    newResources.removeAt(event.index);

    updateSession(
      emit,
      sessionId: event.sessionId,
      resources: newResources,
      updateDb: true,
    );
  }

  void onScanResourcesAdded(ScanResourcesAdded event, Emitter<ScanState> emit) {
    final activeSession = state.sessions.firstWhere(
      (s) => s.id == event.sessionId,
    );

    final List<MappingResource> newResources = [];

    for (final resourceType in event.resourceTypes) {
      MappingResource newResource = MappingResource.empty(resourceType);
      newResources.add(newResource);
    }

    final updatedResources = [...activeSession.resources, ...newResources];
    updateSession(
      emit,
      sessionId: event.sessionId,
      resources: updatedResources,
      updateDb: true,
    );
  }

  void onScanEncounterAttached(
    ScanEncounterAttached event,
    Emitter<ScanState> emit,
  ) {
    updateSession(
      emit,
      sessionId: event.sessionId,
      patient: event.patient,
      encounter: event.encounter,
      updateDb: true,
    );
  }

  Future<List<String>> _autoReorderByPageNumber(List<String> paths) async {
    try {
      final pagePattern = RegExp(
        r'(?:page|pagina|seite|p\.?)\s*(\d+)\s*(?:of|von|de|/)\s*(\d+)',
        caseSensitive: false,
      );

      final entries = <_PageEntry>[];

      for (int i = 0; i < paths.length; i++) {
        final text = await ocrProcessingHelper.processOcrForImages([paths[i]]);
        final match = pagePattern.firstMatch(text);

        if (match != null) {
          final pageNum = int.tryParse(match.group(1)!);
          final totalPages = int.tryParse(match.group(2)!);
          if (pageNum != null && totalPages != null) {
            entries.add(
              _PageEntry(
                path: paths[i],
                pageNumber: pageNum,
                totalPages: totalPages,
                originalIndex: i,
              ),
            );
            continue;
          }
        }
        entries.add(
          _PageEntry(
            path: paths[i],
            pageNumber: null,
            totalPages: null,
            originalIndex: i,
          ),
        );
      }

      final detected = entries.where((e) => e.pageNumber != null).toList();
      if (detected.length < 2) return paths;

      final totals = detected.map((e) => e.totalPages).toSet();
      if (totals.length != 1) return paths;

      final expectedTotal = totals.first!;
      if (expectedTotal != paths.length) return paths;

      final pageNumbers = detected.map((e) => e.pageNumber!).toSet();
      if (pageNumbers.length != detected.length) return paths;

      if (pageNumbers.any((n) => n < 1 || n > expectedTotal)) return paths;

      entries.sort((a, b) {
        if (a.pageNumber != null && b.pageNumber != null) {
          return a.pageNumber!.compareTo(b.pageNumber!);
        }
        if (a.pageNumber != null) return -1;
        if (b.pageNumber != null) return 1;
        return a.originalIndex.compareTo(b.originalIndex);
      });

      return entries.map((e) => e.path).toList();
    } catch (_) {
      return paths;
    }
  }
}

class _PageEntry {
  final String path;
  final int? pageNumber;
  final int? totalPages;
  final int originalIndex;

  _PageEntry({
    required this.path,
    required this.pageNumber,
    required this.totalPages,
    required this.originalIndex,
  });
}
