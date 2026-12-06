import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/l10n/l10n.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:medbat/core/navigation/app_router.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_processing_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/services/ai_generation_service.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service.dart';
import 'package:medbat/features/scan/domain/services/scan_log_buffer.dart';
import 'package:medbat/features/scan/domain/services/tesseract_ocr_service.dart';
import 'package:medbat/features/notifications/domain/entities/notification.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/features/records/domain/repository/records_repository.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_diagnostic_report.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_encounter.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/scan/domain/entity/staged_resource.dart';
import 'package:medbat/features/scan/domain/repository/scan_repository.dart';
import 'package:medbat/features/scan/domain/services/byte_session_store.dart';
import 'package:medbat/features/scan/domain/services/document_reference_service.dart';
import 'package:medbat/features/scan/domain/services/ocr_processing_service.dart';
import 'package:medbat/features/scan/presentation/bloc/scan_bloc.dart';
import 'package:medbat/features/sync/domain/repository/sync_repository.dart';
import 'package:medbat/features/sync/domain/services/source_type_service.dart';
import 'package:medbat/features/user/domain/services/patient_deduplication_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Instruction prepended to recognised document text when delegating to A2A.
///
/// Kept next to the processing handler so the scanning flow always requests
/// FHIR R4 structured output, while manual entry on `A2ADelegationPage` stays
/// untouched.
const String _a2aFhirR4Instruction =
    'Витягни клінічні дані у структурований JSON із масивом resources '
    'у форматі FHIR R4 (Observation та Patient):';

/// Prepends [_a2aFhirR4Instruction] to [documentText] unless it already starts
/// with that instruction, preserving the full recognised text.
String _buildA2APrompt(String documentText) {
  final trimmed = documentText.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith(_a2aFhirR4Instruction)) return trimmed;
  return '$_a2aFhirR4Instruction\n\n$trimmed';
}

mixin ScanProcessingHandler on Bloc<ScanEvent, ScanState> {
  ScanRepository get scanRepository;
  OcrProcessingHelper get ocrProcessingHelper;
  RecordsRepository get recordsRepository;
  SyncRepository get syncRepository;
  DocumentReferenceService get documentReferenceService;
  PatientDeduplicationService get deduplicationService;
  SourceTypeService get sourceTypeService;
  SharedPreferences get prefs;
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

  bool isCapacityError(String errorString);
  void startNextPendingSession();

  /// Loads A2A settings when the user has explicitly enabled delegation and
  /// provided consent, endpoint and a valid agent configuration.
  Future<A2ADelegationSettings?> _loadA2ADelegationSettings() async {
    if (!getIt.isRegistered<A2ADelegationSettingsRepository>()) {
      logger.w('[ScanA2A] settings repository is not registered');
      return null;
    }
    try {
      final settings = await getIt<A2ADelegationSettingsRepository>().load();
      logger.d(
        '[ScanA2A] settings: enabled=${settings.enabled}, '
        'consent=${settings.consentGiven}, '
        'endpoint=${settings.endpoint != null}, '
        'tokenConfigured=${settings.tokenConfigured}',
      );
      if (!settings.enabled ||
          !settings.consentGiven ||
          settings.endpoint == null) {
        logger.w('[ScanA2A] delegation rejected: disabled/consent/endpoint');
        return null;
      }
      final validation = settings.validateForDelegation();
      if (validation != null) {
        logger.w('[ScanA2A] delegation invalid: ${validation.message}');
        return null;
      }
      logger.d('[ScanA2A] delegation settings are valid');
      return settings;
    } catch (error) {
      logger.e('[ScanA2A] failed to load delegation settings: $error');
      return null;
    }
  }

  /// Recognises raw text from imported document bytes so it can be handed to an
  /// external A2A agent. Returns an empty string when recognition is
  /// unavailable or fails, allowing the caller to fall back to local mapping.
  Future<String> _recognizeBytesText(
    List<DocumentBytesInput> documents,
  ) async {
    final images = documents
        .where(
          (document) =>
              document.mimeType.toLowerCase().startsWith('image/') &&
              document.bytes.isNotEmpty,
        )
        .map(
          (document) => AiImageBytes(
            bytes: document.bytes,
            mimeType: document.mimeType,
          ),
        )
        .toList();
    if (images.isEmpty) return '';
    try {
      final text = await byteRecognitionService.recognizeText(images: images);
      final trimmed = text?.trim() ?? '';
      logger.d('[ScanA2A] byte recognition chars=${trimmed.length}');
      if (trimmed.isNotEmpty) return trimmed;
    } catch (error) {
      logger.w('[ScanA2A] byte recognition threw: $error');
    }

    // The configured byte recognizer may rely on an unavailable cloud/local AI
    // provider. Fall back to Tesseract OCR (available on web) so A2A delegation
    // still receives the recognised document text.
    try {
      final tesseract = createTesseractOcrService();
      if (!tesseract.isSupported || !await tesseract.isAvailable()) {
        logger.w('[ScanA2A] tesseract fallback is not available');
        return '';
      }
      final texts = <String>[];
      for (final image in images) {
        try {
          final text = await tesseract.recognizeText(
            image.bytes,
            languages: 'ukr+eng',
          );
          final trimmed = text?.trim() ?? '';
          if (trimmed.isNotEmpty) texts.add(trimmed);
        } catch (error) {
          logger.w('[ScanA2A] tesseract recognizeText failed: $error');
        }
      }
      final combined = texts.join('\n').trim();
      logger.d('[ScanA2A] tesseract fallback chars=${combined.length}');
      return combined;
    } catch (error) {
      logger.e('[ScanA2A] tesseract fallback failed: $error');
      return '';
    }
  }

  Future<String> _resolveA2ASubjectId(
    ProcessingSession session,
    String ocrText,
  ) async {
    final existing = session.patient.existing;
    if (existing != null && existing.id.isNotEmpty) return existing.id;

    if (ocrText.isNotEmpty) {
      final matched = await _tryMatchPatientFromOcr(ocrText);
      if (matched != null && matched.id.isNotEmpty) return matched.id;
    }

    return prefs.getString('selected_patient_id') ?? '';
  }

  /// Runs A2A delegation for the recognised document text and maps a valid
  /// FHIR R4 response into the standard "Processing" state (patient, encounter
  /// and observation cards), so the user can edit and press "Done" in place.
  ///
  /// Returns true when the standard state was populated. Any failure — missing
  /// subject, non-terminal response, or unmappable resources — returns false so
  /// the caller can fall back to the local/cloud extraction flow.
  Future<bool> _tryCompleteA2ADelegation(
    Emitter<ScanState> emit, {
    required String sessionId,
    required String text,
    required ProcessingSession session,
    required A2ADelegationSettings settings,
  }) async {
    final documentText = text.trim();
    if (documentText.isEmpty) {
      logger.w('[ScanA2A] skipping delegation: empty OCR text');
      return false;
    }
    logger.d(
      '[ScanA2A] starting delegation: textChars=${documentText.length}, '
      'sessionId=$sessionId, origin=${session.origin.name}',
    );

    String subjectId;
    try {
      subjectId = (await _resolveA2ASubjectId(session, documentText)).trim();
      logger.d(
        '[ScanA2A] resolved subjectId from existing/OCR/prefs: '
        '${subjectId.isEmpty ? '(none)' : subjectId}',
      );
    } catch (error) {
      logger.e('[ScanA2A] subject resolution failed: $error');
      subjectId = '';
    }
    if (subjectId.isEmpty) {
      // A2A staging requires a non-empty subject. The patient is created/edited
      // from the A2A response and persisted through the standard processing
      // flow using its own mapping id, so a per-request placeholder is safe for
      // staging a brand-new patient (no pre-existing OCR/pref match).
      subjectId = const Uuid().v4();
      logger.w(
        '[ScanA2A] no subjectId resolved; using staging placeholder '
        '$subjectId',
      );
    }

    try {
      final delegator = getIt<A2ADelegatorFactory>().create(
        configuration: settings.toAgentConfiguration(),
        polling: getIt<A2APollingPolicy>(),
      );
      logger.d('[ScanA2A] dispatching request to ${settings.endpoint}');
      final result = await delegator.delegate(
        prompt: _buildA2APrompt(documentText),
      );
      if (emit.isDone) {
        logger.d('[ScanA2A] bloc closed after delegation; stopping');
        return true;
      }
      logger.d(
        '[ScanA2A] agent response: state=${result.state.name}, '
        'hasStructured=${result.hasStructuredData}, '
        'textChars=${result.text?.trim().length ?? 0}, '
        'statusMessageChars=${result.statusMessage?.trim().length ?? 0}',
      );

      final succeeded = result.state == A2ADelegationState.completed ||
          result.state == A2ADelegationState.unknown;
      if (!succeeded) {
        logger.w(
          '[ScanA2A] agent returned non-terminal state ${result.state.name}; '
          'falling back to local extraction.',
        );
        return false;
      }

      final encounterId =
          session.encounter.existing?.id ?? session.encounter.draft?.id;
      final staged = getIt<A2AReviewRepository>().stage(
        structuredData: result.structuredData,
        text: result.text,
        provenance: const A2AProvenance(),
        subjectId: subjectId,
        encounterId:
            (encounterId != null && encounterId.isNotEmpty) ? encounterId : null,
      );
      logger.d(
        '[ScanA2A] staged: resources=${staged.resources.length}, '
        'issues=${staged.issues.length}, canConfirm=${staged.canConfirm}',
      );

      final mapped = const A2AProcessingMapper().map(
        staged,
        fallbackEncounterLabel: currentAppLocalizations.documentLabel,
      );
      if (mapped == null) {
        logger.w(
          '[ScanA2A] mapping to processing cards returned null '
          '(no Patient resource in the A2A response); '
          'falling back to local extraction.',
        );
        return false;
      }
      logger.d(
        '[ScanA2A] mapped to processing cards: '
        'resources=${mapped.resources.length}, '
        'patientNamePresent='
        '${mapped.patient.givenName.value.isNotEmpty || mapped.patient.familyName.value.isNotEmpty}',
      );

      final stagedPatient = await _matchOrCreatePatient(mapped.patient);
      if (emit.isDone) return true;

      updateSession(
        emit,
        sessionId: sessionId,
        status: ProcessingStatus.draft,
        progress: 1,
        resources: mapped.resources,
        patient: stagedPatient,
        encounter: StagedEncounter(draft: mapped.encounter),
        diagnosticReport: const StagedDiagnosticReport(),
        updateDb: true,
      );

      final originLabel = switch (session.origin) {
        ProcessingOrigin.import => currentAppLocalizations.importLabel,
        ProcessingOrigin.scan => currentAppLocalizations.onboardingScanButton,
      };
      emit(
        state.copyWith(
          notification: Notification(
            text: currentAppLocalizations.patientInfoExtracted(originLabel),
            route: ProcessingRoute(sessionId: sessionId),
            time: DateTime.now(),
          ),
        ),
      );
      startNextPendingSession();
      return true;
    } on A2ADelegationError catch (error) {
      logger.w(
        '[ScanA2A] delegation failed (${error.message}); '
        'falling back to local extraction.',
      );
      return false;
    } catch (error, stackTrace) {
      logger.e(
        '[ScanA2A] delegation/staging/mapping failed; '
        'falling back to local extraction.',
        error,
        stackTrace,
      );
      return false;
    }
  }

  void onScanMappingInitiated(
    ScanMappingInitiated event,
    Emitter<ScanState> emit,
  ) async {
    emit(state.copyWith(status: const ScanStatus.loading()));
    final session = state.sessions.firstWhereOrNull(
      (s) => s.id == event.sessionId,
    );
    if (session == null) return;
    if (session.isProcessing || session.status == ProcessingStatus.draft) {
      return;
    }
    final anotherSessionProcessing = state.sessions.any(
      (s) => s.id != event.sessionId && s.isProcessing,
    );
    if (anotherSessionProcessing) return;

    try {
      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.processingPatient,
      );

      final byteDocuments = ByteSessionStore.get(event.sessionId);
      if (byteDocuments != null && byteDocuments.isNotEmpty) {
        final a2aSettings = await _loadA2ADelegationSettings();
        if (a2aSettings != null) {
          final byteText = await _recognizeBytesText(byteDocuments);
          final completed = await _tryCompleteA2ADelegation(
            emit,
            sessionId: event.sessionId,
            text: byteText,
            session: session,
            settings: a2aSettings,
          );
          if (completed) return;
        }

        final savedMaxTokens = prefs.getInt(SharedPrefsConstants.aiMaxTokens);
        final savedGpuLayers = prefs.getInt(SharedPrefsConstants.aiGpuLayers);
        final savedThreads = prefs.getInt(SharedPrefsConstants.aiThreads);
        final savedContextSize = prefs.getInt(
          SharedPrefsConstants.aiContextSize,
        );

        final (patient, container) = await scanRepository.mapBasicInfoFromBytes(
          byteDocuments,
          maxTokens: savedMaxTokens,
          gpuLayers: savedGpuLayers,
          threads: savedThreads,
          contextSize: savedContextSize,
        );
        final stagedPatient = await _matchOrCreatePatient(patient);
        final finalSession = state.sessions.firstWhereOrNull(
          (s) => s.id == event.sessionId,
        );

        if (container is MappingDiagnosticReport) {
          updateSession(
            emit,
            sessionId: event.sessionId,
            status: ProcessingStatus.patientExtracted,
            patient: stagedPatient,
            encounter: const StagedEncounter(),
            diagnosticReport: StagedDiagnosticReport(draft: container),
            updateDb: true,
          );
        } else {
          updateSession(
            emit,
            sessionId: event.sessionId,
            status: ProcessingStatus.patientExtracted,
            patient: stagedPatient,
            encounter: StagedEncounter(draft: container as MappingEncounter),
            diagnosticReport: const StagedDiagnosticReport(),
            updateDb: true,
          );
        }

        final originLabel = switch (finalSession?.origin) {
          ProcessingOrigin.import => currentAppLocalizations.importLabel,
          ProcessingOrigin.scan => currentAppLocalizations.onboardingScanButton,
          null => currentAppLocalizations.documentLabel,
        };
        emit(
          state.copyWith(
            notification: Notification(
              text: currentAppLocalizations.patientInfoExtracted(originLabel),
              route: ProcessingRoute(sessionId: event.sessionId),
              time: DateTime.now(),
            ),
          ),
        );

        startNextPendingSession();
        return;
      }

      final sessionImages =
          state.sessionImagePaths[event.sessionId] ?? state.allImagePathsForOCR;
      if (sessionImages.isEmpty) {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.pending,
          progress: 0.0,
        );
        emit(
          state.copyWith(
            status: ScanStatus.failure(
              error: currentAppLocalizations.noImagesGenerated,
            ),
          ),
        );
        return;
      }
      final medicalText = await ocrProcessingHelper.processOcrForImages(
        sessionImages,
      );
      if (medicalText.isEmpty || medicalText.trim().isEmpty) {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.draft,
        );
        return;
      }
      final a2aSettings = await _loadA2ADelegationSettings();
      if (a2aSettings != null) {
        final completed = await _tryCompleteA2ADelegation(
          emit,
          sessionId: event.sessionId,
          text: medicalText,
          session: session,
          settings: a2aSettings,
        );
        if (completed) return;
      }
      final ocrPreMatch = await _tryMatchPatientFromOcr(medicalText);
      if (ocrPreMatch != null) {
        ScanLogBuffer.instance.log(
          '[${DateTime.now().toIso8601String().substring(11, 23)}][ScanAI] OCR pre-match: ${ocrPreMatch.displayTitle}, running container-only AI',
        );
        final stagedPatient = StagedPatient(
          existing: ocrPreMatch,
          mode: ImportMode.linkExisting,
        );
        final savedMaxTokens = prefs.getInt(SharedPrefsConstants.aiMaxTokens);
        final savedThreads = prefs.getInt(SharedPrefsConstants.aiThreads);
        final savedContextSize = prefs.getInt(
          SharedPrefsConstants.aiContextSize,
        );
        final container = await scanRepository.mapContainerOnly(
          medicalText,
          maxTokens: savedMaxTokens,
          threads: savedThreads,
          contextSize: savedContextSize,
        );
        final finalSession = state.sessions.firstWhereOrNull(
          (s) => s.id == event.sessionId,
        );
        if (container is MappingDiagnosticReport) {
          updateSession(
            emit,
            sessionId: event.sessionId,
            status: ProcessingStatus.patientExtracted,
            patient: stagedPatient,
            encounter: const StagedEncounter(),
            diagnosticReport: StagedDiagnosticReport(draft: container),
            updateDb: true,
          );
        } else {
          updateSession(
            emit,
            sessionId: event.sessionId,
            status: ProcessingStatus.patientExtracted,
            patient: stagedPatient,
            encounter: StagedEncounter(draft: container as MappingEncounter),
            diagnosticReport: const StagedDiagnosticReport(),
            updateDb: true,
          );
        }
        emit(
          state.copyWith(
            notification: Notification(
              text: "${finalSession?.origin ?? 'Document'} patient matched",
              route: ProcessingRoute(sessionId: event.sessionId),
              time: DateTime.now(),
            ),
          ),
        );
        startNextPendingSession();
        return;
      }

      final savedMaxTokens = prefs.getInt(SharedPrefsConstants.aiMaxTokens);
      final savedGpuLayers = prefs.getInt(SharedPrefsConstants.aiGpuLayers);
      final savedThreads = prefs.getInt(SharedPrefsConstants.aiThreads);
      final savedContextSize = prefs.getInt(SharedPrefsConstants.aiContextSize);
      final (patient, container) = await scanRepository.mapBasicInfo(
        sessionImages,
        maxTokens: savedMaxTokens,
        gpuLayers: savedGpuLayers,
        threads: savedThreads,
        contextSize: savedContextSize,
      );
      final stagedPatient = await _matchOrCreatePatient(patient);
      final finalSession = state.sessions.firstWhereOrNull(
        (s) => s.id == event.sessionId,
      );
      if (container is MappingDiagnosticReport) {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.patientExtracted,
          patient: stagedPatient,
          encounter: const StagedEncounter(),
          diagnosticReport: StagedDiagnosticReport(draft: container),
          updateDb: true,
        );
      } else {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.patientExtracted,
          patient: stagedPatient,
          encounter: StagedEncounter(draft: container as MappingEncounter),
          diagnosticReport: const StagedDiagnosticReport(),
          updateDb: true,
        );
      }
      final originLabel = switch (finalSession?.origin) {
        ProcessingOrigin.import => currentAppLocalizations.importLabel,
        ProcessingOrigin.scan => currentAppLocalizations.onboardingScanButton,
        null => currentAppLocalizations.documentLabel,
      };
      emit(
        state.copyWith(
          notification: Notification(
            text: currentAppLocalizations.patientInfoExtracted(originLabel),
            route: ProcessingRoute(sessionId: event.sessionId),
            time: DateTime.now(),
          ),
        ),
      );

      startNextPendingSession();
    } on Exception catch (e) {
      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.pending,
        updateDb: true,
      );
      if (!emit.isDone) {
        if (isCapacityError(e.toString())) {
          emit(
            state.copyWith(
              status: ScanStatus.capacityFailure(sessionId: event.sessionId),
            ),
          );
        } else {
          emit(state.copyWith(status: ScanStatus.failure(error: e.toString())));
        }
      }
    }
  }

  Future<void> onScanVisionRecognitionRequested(
    ScanVisionRecognitionRequested event,
    Emitter<ScanState> emit,
  ) async {
    final originalSession = state.sessions.firstWhereOrNull(
      (s) => s.id == event.sessionId,
    );
    if (originalSession == null || originalSession.isProcessing) return;

    final anotherSessionProcessing = state.sessions.any(
      (s) => s.id != event.sessionId && s.isProcessing,
    );
    if (anotherSessionProcessing) return;

    emit(state.copyWith(status: const ScanStatus.loading()));

    try {
      final byteDocuments = ByteSessionStore.get(event.sessionId);
      final hasBytes = byteDocuments != null && byteDocuments.isNotEmpty;
      var sessionImages =
          state.sessionImagePaths[event.sessionId] ?? state.allImagePathsForOCR;

      if (!hasBytes && sessionImages.isEmpty) {
        sessionImages = await ocrProcessingHelper.prepareAllImages(
          filePaths: originalSession.filePaths,
        );
        if (sessionImages.isEmpty) {
          throw Exception(currentAppLocalizations.noImagesGenerated);
        }
        final updatedImageMap =
            Map<String, List<String>>.from(state.sessionImagePaths)
              ..[event.sessionId] = sessionImages;
        emit(
          state.copyWith(
            sessionImagePaths: updatedImageMap,
            allImagePathsForOCR: sessionImages,
          ),
        );
      }

      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.processingPatient,
        progress: 0,
        updateDb: true,
      );

      final savedMaxTokens = prefs.getInt(SharedPrefsConstants.aiMaxTokens);
      final savedGpuLayers = prefs.getInt(SharedPrefsConstants.aiGpuLayers);
      final savedThreads = prefs.getInt(SharedPrefsConstants.aiThreads);
      final savedContextSize = prefs.getInt(
        SharedPrefsConstants.aiContextSize,
      );

      final (patient, container) = hasBytes
          ? await scanRepository.mapBasicInfoFromBytes(
              byteDocuments,
              maxTokens: savedMaxTokens,
              gpuLayers: savedGpuLayers,
              threads: savedThreads,
              contextSize: savedContextSize,
              recognitionMode: RecognitionMode.visionOnly,
            )
          : await scanRepository.mapBasicInfo(
              sessionImages,
              maxTokens: savedMaxTokens,
              gpuLayers: savedGpuLayers,
              threads: savedThreads,
              contextSize: savedContextSize,
              recognitionMode: RecognitionMode.visionOnly,
            );

      if (emit.isDone) return;

      final hasPatient = patient.familyName.value.isNotEmpty ||
          patient.givenName.value.isNotEmpty ||
          patient.patientIdentifier.value.isNotEmpty;
      if (!hasPatient && !container.isValid) {
        throw Exception('Vision recognition returned no usable result');
      }

      final stagedPatient = await _matchOrCreatePatient(patient);
      if (container is MappingDiagnosticReport) {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.patientExtracted,
          patient: stagedPatient,
          encounter: const StagedEncounter(),
          diagnosticReport: StagedDiagnosticReport(draft: container),
          updateDb: true,
        );
      } else {
        updateSession(
          emit,
          sessionId: event.sessionId,
          status: ProcessingStatus.patientExtracted,
          patient: stagedPatient,
          encounter: StagedEncounter(draft: container as MappingEncounter),
          diagnosticReport: const StagedDiagnosticReport(),
          updateDb: true,
        );
      }

      final currentSession = state.sessions.firstWhereOrNull(
        (s) => s.id == event.sessionId,
      );
      if (currentSession == null) return;

      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.processing,
        progress: 0,
        updateDb: true,
      );

      final documentCategory = container is MappingDiagnosticReport
          ? 'lab_report'
          : 'visit';
      final Stream<MappingResourcesWithProgress> stream = hasBytes
          ? scanRepository.mapRemainingResourcesFromBytes(
              byteDocuments,
              documentCategory: documentCategory,
              maxTokens: savedMaxTokens,
              gpuLayers: savedGpuLayers,
              threads: savedThreads,
              contextSize: savedContextSize,
              recognitionMode: RecognitionMode.visionOnly,
            )
          : scanRepository.mapRemainingResources(
              sessionImages,
              documentCategory: documentCategory,
              useVision: true,
              maxTokens: savedMaxTokens,
              gpuLayers: savedGpuLayers,
              threads: savedThreads,
              contextSize: savedContextSize,
              recognitionMode: RecognitionMode.visionOnly,
            );

      var visionResources = const <MappingResource>[];
      await for (final (resources, progress) in stream) {
        visionResources = resources;
        final activeSession = state.sessions.firstWhereOrNull(
          (s) => s.id == event.sessionId,
        );
        if (emit.isDone ||
            activeSession?.status != ProcessingStatus.processing) {
          return;
        }
        updateSession(
          emit,
          sessionId: event.sessionId,
          resources: resources,
          progress: progress,
          updateDb: true,
        );
      }

      updateSession(
        emit,
        sessionId: event.sessionId,
        resources: visionResources,
        status: ProcessingStatus.draft,
        progress: 1,
        updateDb: true,
      );
      emit(state.copyWith(status: const ScanStatus.initial()));
      startNextPendingSession();
    } catch (e) {
      final sessions = [...state.sessions];
      final sessionIndex = sessions.indexWhere((s) => s.id == event.sessionId);
      if (sessionIndex != -1) {
        sessions[sessionIndex] = originalSession;
      }
      if (!emit.isDone) {
        emit(
          state.copyWith(
            sessions: sessions,
            status: ScanStatus.failure(error: e.toString()),
          ),
        );
      }
      await scanRepository.editProcessingSession(originalSession);
    }
  }

  Future<Patient?> _tryMatchPatientFromOcr(String ocrText) async {
    if (ocrText.isEmpty) return null;
    try {
      final allPatientsResources = await recordsRepository.getResources(
        resourceTypes: [FhirType.Patient],
        limit: 1000,
      );
      final allPatients = allPatientsResources.whereType<Patient>().toList();
      if (allPatients.isEmpty) return null;

      for (final patient in allPatients) {
        if (patient.identifier == null) continue;
        for (final id in patient.identifier!) {
          final value = id.value?.valueString;
          if (value == null || value.length < 5) continue;
          if (ocrText.contains(value) ||
              _fuzzyIdentifierMatch(value, ocrText)) {
            ScanLogBuffer.instance.log(
              '[${DateTime.now().toIso8601String().substring(11, 23)}][ScanAI] OCR pre-match: found identifier $value',
            );
            return patient;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  bool _fuzzyIdentifierMatch(String identifier, String ocrText) {
    final digitsOnly = identifier.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 5) return false;

    if (ocrText.contains(digitsOnly)) return true;

    if (digitsOnly.length > 10) {
      final trimmed = digitsOnly.substring(0, digitsOnly.length - 1);
      if (ocrText.contains(trimmed)) return true;
    }

    return false;
  }

  Future<StagedPatient> _matchOrCreatePatient(MappingPatient patient) async {
    try {
      final allPatientsResources = await recordsRepository.getResources(
        resourceTypes: [FhirType.Patient],
        limit: 1000,
      );
      final allPatients = allPatientsResources.whereType<Patient>().toList();
      final matchedPatient = deduplicationService.findMatchingPatient(
        patient,
        allPatients,
      );
      if (matchedPatient != null) {
        return StagedPatient(
          existing: matchedPatient,
          mode: ImportMode.linkExisting,
        );
      }
      return StagedPatient(draft: patient, mode: ImportMode.createNew);
    } catch (e) {
      logger.e('Error matching patient: $e');
      return StagedPatient(draft: patient, mode: ImportMode.createNew);
    }
  }

  void onScanProcessRemainingResources(
    ScanProcessRemainingResources event,
    Emitter<ScanState> emit,
  ) async {
    emit(state.copyWith(status: const ScanStatus.loading()));
    final session = state.sessions.firstWhereOrNull(
      (s) => s.id == event.sessionId,
    );
    if (session == null) return;
    final anotherSessionProcessing = state.sessions.any(
      (s) => s.id != event.sessionId && s.isProcessing,
    );
    if (anotherSessionProcessing) return;

    try {
      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.processing,
      );
      final byteDocuments = ByteSessionStore.get(event.sessionId);
      final activeSession = state.sessions.firstWhereOrNull(
        (s) => s.id == event.sessionId,
      );
      final docCategory = activeSession?.isDiagnosticReportContainer == true
          ? 'lab_report'
          : 'visit';
      final savedMaxTokens = prefs.getInt(SharedPrefsConstants.aiMaxTokens);
      final savedGpuLayers = prefs.getInt(SharedPrefsConstants.aiGpuLayers);
      final savedThreads = prefs.getInt(SharedPrefsConstants.aiThreads);
      final savedContextSize = prefs.getInt(SharedPrefsConstants.aiContextSize);

      final Stream<MappingResourcesWithProgress> stream;
      if (byteDocuments != null && byteDocuments.isNotEmpty) {
        stream = scanRepository.mapRemainingResourcesFromBytes(
          byteDocuments,
          documentCategory: docCategory,
          maxTokens: savedMaxTokens,
          gpuLayers: savedGpuLayers,
          threads: savedThreads,
          contextSize: savedContextSize,
        );
      } else {
        final sessionImages =
            state.sessionImagePaths[event.sessionId] ??
            state.allImagePathsForOCR;
        final useVision =
            prefs.getBool(SharedPrefsConstants.aiUseVision) ?? false;
        stream = scanRepository.mapRemainingResources(
          sessionImages,
          documentCategory: docCategory,
          useVision: useVision,
          maxTokens: savedMaxTokens,
          gpuLayers: savedGpuLayers,
          threads: savedThreads,
          contextSize: savedContextSize,
        );
      }

      await for (final (resources, progress) in stream) {
        final currentSession = state.sessions.firstWhereOrNull(
          (s) => s.id == event.sessionId,
        );
        if (emit.isDone ||
            currentSession?.status != ProcessingStatus.processing) {
          return;
        }
        updateSession(
          emit,
          sessionId: event.sessionId,
          resources: [...currentSession!.resources, ...resources],
          progress: progress,
          updateDb: true,
        );
      }
      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.draft,
        updateDb: true,
      );
      emit(
        state.copyWith(
          notification: Notification(
            text: "${session.origin} processing finished",
            route: ProcessingRoute(sessionId: event.sessionId),
            time: DateTime.now(),
          ),
        ),
      );
      startNextPendingSession();
    } catch (e) {
      final failedSession = state.sessions.firstWhereOrNull(
        (s) => s.id == event.sessionId,
      );
      updateSession(
        emit,
        sessionId: event.sessionId,
        status: ProcessingStatus.patientExtracted,
        resources: failedSession?.resources,
        updateDb: true,
      );
      if (!emit.isDone) {
        if (isCapacityError(e.toString())) {
          emit(
            state.copyWith(
              status: ScanStatus.capacityFailure(sessionId: event.sessionId),
            ),
          );
        } else {
          emit(state.copyWith(status: ScanStatus.failure(error: e.toString())));
        }
      }
    }
  }

  void onScanMappingCancelled(
    ScanMappingCancelled event,
    Emitter<ScanState> emit,
  ) async {
    final session = state.sessions.firstWhereOrNull(
      (s) => s.id == event.sessionId,
    );
    if (session == null) return;
    final hasPatientData = session.patient.hasSelection;
    final newStatus =
        (session.status == ProcessingStatus.processing || hasPatientData)
        ? ProcessingStatus.patientExtracted
        : ProcessingStatus.cancelled;
    updateSession(
      emit,
      sessionId: event.sessionId,
      status: newStatus,
      resources: [],
      progress: 0.0,
    );
    if (!ByteSessionStore.hasBytes(event.sessionId)) {
      await scanRepository.disposeModel();
    }
  }

  void onScanResourceCreationInitiated(
    ScanResourceCreationInitiated event,
    Emitter<ScanState> emit,
  ) async {
    emit(state.copyWith(status: const ScanStatus.savingResources()));
    final activeSession = state.sessions.firstWhere(
      (s) => s.id == event.sessionId,
    );
    try {
      final (subjectId, sourceId, finalContainer, _) =
          await _persistPrimaryResources(activeSession);
      await prefs.setString('selected_patient_id', subjectId);
      final otherResources = activeSession.resources
          .where(
            (r) =>
                r is! MappingPatient &&
                r is! MappingEncounter &&
                r is! MappingDiagnosticReport,
          )
          .toList();
      List<IFhirResource> fhirResources = otherResources
          .map(
            (resource) => resource.toFhirResource(
              sourceId: sourceId,
              subjectId: subjectId,
              encounterId: finalContainer.id,
            ),
          )
          .toList();
      if (fhirResources.isNotEmpty) {
        await syncRepository.saveResources(fhirResources);
      }
      final encounterForDoc = finalContainer is Encounter
          ? finalContainer
          : null;
      await documentReferenceService.deleteDocumentReferences(
        sourceId: sourceId,
        encounterId: finalContainer.id,
      );
      await documentReferenceService.saveGroupedDocumentsAsFhirRecords(
        filePaths: activeSession.filePaths,
        patientId: subjectId,
        encounter: encounterForDoc,
        sourceId: sourceId,
        title: finalContainer.displayTitle,
      );
      emit(state.copyWith(status: const ScanStatus.success()));
    } catch (e) {
      logger.e('[ScanBloc] resource creation failed: $e');
      emit(state.copyWith(status: ScanStatus.failure(error: e.toString())));
    }
  }

  void onScanDocumentAttached(
    ScanDocumentAttached event,
    Emitter<ScanState> emit,
  ) {
    final session = state.sessions.firstWhereOrNull(
      (s) => s.id == event.sessionId,
    );
    if (session == null) return;

    updateSession(
      emit,
      sessionId: event.sessionId,
      isDocumentAttached: true,
      updateDb: true,
    );
  }

  Future<(String, String, IFhirResource, Patient)> _persistPrimaryResources(
    ProcessingSession activeSession,
  ) async {
    String subjectId;
    String sourceId;
    List<IFhirResource> resourcesToSave = [];
    final availableSources = await syncRepository.getSources();
    if (activeSession.patient.mode == ImportMode.linkExisting &&
        activeSession.patient.existing != null) {
      Patient existingPatient = activeSession.patient.existing!;
      final walletSource = await sourceTypeService.ensureWalletSourceForPatient(
        patientId: existingPatient.id,
        patientName: existingPatient.displayTitle,
        availableSources: availableSources,
      );
      subjectId = existingPatient.id;
      sourceId = walletSource.id;

      if (activeSession.patient.draft != null) {
        final draftWithExistingId = activeSession.patient.draft!.copyWith(
          id: existingPatient.id,
        );
        resourcesToSave.add(
          draftWithExistingId.toFhirResource(
            sourceId: existingPatient.sourceId,
            subjectId: '',
            encounterId: '',
          ),
        );
      }
    } else {
      MappingPatient draftPatient = activeSession.patient.draft!;
      final walletSource = await sourceTypeService.ensureWalletSourceForPatient(
        patientId: draftPatient.id,
        patientName:
            "${draftPatient.givenName.value} ${draftPatient.familyName.value}",
        availableSources: availableSources,
      );
      subjectId = draftPatient.id;
      sourceId = walletSource.id;
      resourcesToSave.add(
        draftPatient.toFhirResource(
          sourceId: sourceId,
          subjectId: '',
          encounterId: '',
        ),
      );
    }
    IFhirResource finalContainer;
    if (activeSession.isDiagnosticReportContainer) {
      MappingDiagnosticReport draftReport =
          activeSession.diagnosticReport!.draft!;
      finalContainer = draftReport.toFhirResource(
        sourceId: sourceId,
        subjectId: subjectId,
        encounterId: draftReport.id,
      );
      resourcesToSave.add(finalContainer);
    } else if (activeSession.encounter.existing != null) {
      finalContainer = activeSession.encounter.existing!;
    } else {
      MappingEncounter draftEncounter = activeSession.encounter.draft!;
      finalContainer = draftEncounter.toFhirResource(
        sourceId: sourceId,
        subjectId: subjectId,
        encounterId: draftEncounter.id,
      );
      resourcesToSave.add(finalContainer);
    }
    if (resourcesToSave.isNotEmpty) {
      await syncRepository.saveResources(resourcesToSave);
    }

    final Patient finalPatient;
    final savedPatient = resourcesToSave.whereType<Patient>().firstOrNull;
    if (savedPatient != null) {
      finalPatient = savedPatient;
    } else if (activeSession.patient.existing != null) {
      finalPatient = activeSession.patient.existing!;
    } else {
      finalPatient = resourcesToSave.firstWhere((r) => r is Patient) as Patient;
    }

    return (subjectId, sourceId, finalContainer, finalPatient);
  }
}
