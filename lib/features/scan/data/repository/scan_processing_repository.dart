import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:medbat/features/scan/data/data_source/network/scan_network_data_source.dart';
import 'package:medbat/features/scan/data/services/ai_generation_coordinator.dart';
import 'package:medbat/features/scan/data/model/prompt_template/basic_info_prompt.dart';
import 'package:medbat/features/scan/data/model/prompt_template/basic_info_vision_prompt.dart';
import 'package:medbat/features/scan/data/model/prompt_template/remaining_resources_vision_prompt.dart';
import 'package:medbat/features/scan/data/utils/image_bytes_normalizer.dart';
import 'package:medbat/features/scan/data/utils/observation_ocr_validator.dart';
import 'package:medbat/features/scan/data/utils/patient_post_processor.dart';
import 'package:medbat/features/scan/data/utils/scan_image_path_normalizer.dart';
import 'package:medbat/features/scan/domain/entity/document_bytes_input.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_diagnostic_report.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_encounter.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/scan/domain/repository/scan_repository.dart';
import 'package:medbat/features/scan/domain/services/ai_generation_service.dart';
import 'package:medbat/features/scan/domain/services/byte_recognition_service.dart';
import 'package:medbat/features/scan/domain/services/scan_log_buffer.dart';
import 'package:medbat/features/scan/domain/services/tesseract_ocr_service.dart';
import 'package:medbat/features/scan/domain/services/text_recognition_service.dart';

mixin ScanProcessingRepository {
  static final _markdownFenceRegex = RegExp(r'```(?:json)?\s*');

  static const int _minOcrCharsForTextOnly = 200;
  static const int _visionBatchSize = 2;
  static const int _visionOcrMaxLength = 800;
  static const int _hybridOcrMaxLength = 4000;
  static const Duration _webOcrTimeout = Duration(seconds: 120);
  static const String _webOcrLanguages = 'ukr+eng';

  static const _basicInfoTypes = {'Patient', 'Encounter', 'DiagnosticReport'};
  static final _numericValue = RegExp(r'^[\d.,\-+/<>= ]+$');
  static final _sectionHeaders = RegExp(
    r'^(anamnèse|anamn[eè]se|atcd|antécédents|examen|examen clinique|histoire|motif|conclusion|résumé|bilan|remarques?)\b',
    caseSensitive: false,
  );
  static const _booleanValues = {
    'true', 'false', 'yes', 'no', 'oui', 'non', 'vrai', 'faux',
  };

  ScanNetworkDataSource get networkDataSource;
  AiGenerationCoordinator get aiGenerationCoordinator;
  TextRecognitionService get textRecognitionService;
  ByteRecognitionService get byteRecognitionService;
  RecognitionMode get recognitionMode;
  bool get shouldCancelGeneration;
  Future<void> disposeModel();

  String get _ts => DateTime.now().toIso8601String().substring(11, 23);

  RecognitionMode _resolveRecognitionMode(RecognitionMode? override) =>
      override ?? recognitionMode;

  /// Cloud failures must be surfaced clearly and never treated as a local
  /// capacity/token limit.
  bool _isCloudFailure(Object error) =>
      error is AiGenerationException &&
      error.provider == AiProviderKind.cloud &&
      !error.isCapacityFailure;

  String _stripMarkdownFences(String text) {
    return text.replaceAll(_markdownFenceRegex, '').trim();
  }

  String _repairTruncatedJsonArray(String text) {
    final trimmed = text.trim();
    if (!trimmed.startsWith('[')) return trimmed;

    try {
      jsonDecode(trimmed);
      return trimmed;
    } catch (_) {}

    int depth = 0;
    int lastCompleteObjectEnd = -1;
    bool inString = false;
    bool escaped = false;

    for (int i = 0; i < trimmed.length; i++) {
      final c = trimmed[i];

      if (escaped) {
        escaped = false;
        continue;
      }
      if (c == '\\' && inString) {
        escaped = true;
        continue;
      }
      if (c == '"') {
        inString = !inString;
        continue;
      }
      if (inString) continue;

      if (c == '{' || c == '[') {
        depth++;
      } else if (c == '}' || c == ']') {
        depth--;
        if (depth == 1 && c == '}') {
          lastCompleteObjectEnd = i;
        }
      }
    }

    if (lastCompleteObjectEnd > 0) {
      final repaired = '${trimmed.substring(0, lastCompleteObjectEnd + 1)}]';
      ScanLogBuffer.instance.log('[${DateTime.now().toIso8601String().substring(11, 23)}][ScanAI] repaired truncated JSON array (cut at char $lastCompleteObjectEnd of ${trimmed.length})');
      return repaired;
    }

    return trimmed;
  }

  MappingResource _selectContainer({
    required List<MappingResource> resources,
    required String documentCategory,
  }) {
    final diagnosticReport = resources
        .whereType<MappingDiagnosticReport>()
        .firstOrNull;
    final encounter = resources
        .whereType<MappingEncounter>()
        .firstOrNull;

    if (documentCategory == 'lab_report' &&
        diagnosticReport != null &&
        diagnosticReport.isValid) {
      return diagnosticReport;
    } else if (documentCategory == 'visit' &&
        encounter != null &&
        encounter.isValid) {
      return encounter;
    } else if (encounter != null && encounter.isValid) {
      return encounter;
    } else if (diagnosticReport != null && diagnosticReport.isValid) {
      return diagnosticReport;
    } else {
      return MappingEncounter.empty();
    }
  }

  (MappingPatient, MappingResource, String) _parseBasicInfoResponse(
    String? response,
    String inputTextForConfidence,
  ) {
    final cleaned = _stripMarkdownFences(response ?? '');
    final repaired = _repairTruncatedJsonArray(cleaned);
    List<dynamic> jsonList = jsonDecode(repaired);

    String? aiCategory;
    for (final json in jsonList) {
      if (json is Map<String, dynamic> && json['resourceType'] == 'Patient') {
        aiCategory = (json['documentCategory'] as String?)?.toLowerCase();
        break;
      }
    }

    List<MappingResource> resources = [];
    for (Map<String, dynamic> json in jsonList) {
      MappingResource resource = MappingResource.fromJson(json);
      if (inputTextForConfidence.isNotEmpty) {
        resource = resource.populateConfidence(inputTextForConfidence);
      } else {
        resource = resource.populateConfidence(
          json.values.whereType<String>().where((v) => v.isNotEmpty).join(' '),
        );
      }

      if (resource.isValid) {
        resources.add(resource);
      }
    }

    final documentCategory = aiCategory ?? '';
    final resourceTypes = resources.map((r) => r.runtimeType.toString().replaceAll(r'_$', '').replaceAll('Impl', '')).join(', ');
    ScanLogBuffer.instance.log('[${DateTime.now().toIso8601String().substring(11, 23)}][ScanAI] parsed ${jsonList.length} JSON objects -> ${resources.length} valid resources [$resourceTypes], category=${documentCategory.isEmpty ? '(empty)' : documentCategory}');

    final container = _selectContainer(
      resources: resources,
      documentCategory: documentCategory,
    );

    MappingPatient patient =
        resources.firstWhereOrNull((resource) => resource is MappingPatient)
                as MappingPatient? ??
            MappingPatient.empty();

    return (patient, container, documentCategory);
  }

  Future<String> _runOcrOnImages(List<String> imagePaths) async {
    final results = await Future.wait(
      imagePaths.map((p) => textRecognitionService.recognizeTextFromImage(p)),
    );
    return results.join('\n');
  }

  bool _isUsableResult(MappingPatient patient) {
    return patient.familyName.value.isNotEmpty ||
        patient.givenName.value.isNotEmpty ||
        patient.patientIdentifier.value.isNotEmpty;
  }

  Future<String> _runWebTesseractOcr(List<AiImageBytes> images) async {
    if (!kIsWeb) return '';

    final service = createTesseractOcrService();
    if (!service.isSupported) return '';

    final texts = <String>[];
    final stopwatch = Stopwatch()..start();
    for (final image in images) {
      if (!image.mimeType.toLowerCase().startsWith('image/')) continue;
      if (image.bytes.isEmpty) continue;

      final remaining = _webOcrTimeout - stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] web OCR timed out');
        break;
      }

      try {
        final text = await service
            .recognizeText(image.bytes, languages: _webOcrLanguages)
            .timeout(remaining);
        final trimmed = text?.trim() ?? '';
        if (trimmed.isNotEmpty) texts.add(trimmed);
      } on TesseractOcrException catch (error) {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] web OCR failed: ${error.message}',
        );
      } on TimeoutException {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] web OCR timed out');
      } catch (error) {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] web OCR failed: $error');
      }
    }

    return texts.join('\n');
  }

  Future<(MappingPatient, MappingResource)?> _tryOcrTextBasicInfo(
    String ocrText, {
    int? maxTokens,
    int? threads,
    int? contextSize,
  }) async {
    final textCtx = (contextSize == null || contextSize < 2048)
        ? 2048
        : contextSize;
    final prompt = BasicInfoPrompt(
      maxTextLength: _hybridOcrMaxLength,
    ).buildPrompt(ocrText);

    ScanLogBuffer.instance.log(
      '[$_ts][ScanAI] OCR text basic info: ${ocrText.length} chars, '
      'prompt ${prompt.length} chars',
    );

    try {
      final response = await aiGenerationCoordinator.generateText(
        prompt: prompt,
        maxTokens: maxTokens,
        localOptions: AiLocalGenerationOptions(
          contextSize: textCtx,
          threads: threads,
        ),
      );

      if (response == null || response.trim().isEmpty) {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] OCR text basic info: empty response',
        );
        return null;
      }

      final (patient, container, _) = _parseBasicInfoResponse(
        response,
        ocrText,
      );
      final postProcessed = PatientPostProcessor.postProcess(patient, ocrText);
      if (!_isUsableResult(postProcessed)) {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] OCR text basic info: unusable patient, using vision',
        );
        return null;
      }

      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] OCR text basic info succeeded: '
        '${postProcessed.givenName.value} ${postProcessed.familyName.value}',
      );
      return (postProcessed, container);
    } catch (error) {
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] OCR text basic info failed: $error',
      );
      return null;
    }
  }

  Future<List<MappingResource>> _tryOcrTextRemainingResources(
    String ocrText, {
    String? documentCategory,
    int? maxTokens,
    int? threads,
    int? contextSize,
  }) async {
    try {
      final promptBuilder = await RemainingResourcesVisionPrompt.create(
        documentCategory: documentCategory,
        ocrText: ocrText,
        maxOcrLength: _hybridOcrMaxLength,
        includeFewShot: true,
      );
      final prompt = promptBuilder.buildPrompt();
      final textCtx = (contextSize == null || contextSize < 2048)
          ? 2048
          : contextSize;

      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] OCR text remaining resources: ${ocrText.length} chars, '
        'prompt ${prompt.length} chars',
      );

      final response = await aiGenerationCoordinator.generateText(
        prompt: prompt,
        maxTokens: maxTokens,
        localOptions: AiLocalGenerationOptions(
          contextSize: textCtx,
          threads: threads,
        ),
      );

      if (response == null || response.trim().isEmpty) {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] OCR text remaining resources: empty response',
        );
        return const [];
      }

      final parsed = _parseResourcesFromResponse(response, ocrText);
      final validated = ObservationOcrValidator.validate(parsed, ocrText);
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] OCR text remaining resources: ${validated.length} resources',
      );
      return validated;
    } catch (error) {
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] OCR text remaining resources failed: $error',
      );
      return const [];
    }
  }

  Future<(MappingPatient, MappingResource)> processMapBasicInfo(
    List<String> imagePaths, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async {
    ScanLogBuffer.instance.log('[$_ts][ScanAI] === BASIC INFO EXTRACTION ===');

    final mode = _resolveRecognitionMode(recognitionMode);
    if (mode == RecognitionMode.visionOnly) {
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] visionOnly: skipping OCR for basic info',
      );
      return _visionBasicInfo(
        imagePaths,
        '',
        maxTokens,
        gpuLayers,
        threads,
        contextSize,
      );
    }

    final ocrSw = Stopwatch()..start();
    final ocrText = await _runOcrOnImages(imagePaths);
    ocrSw.stop();
    ScanLogBuffer.instance.log('[$_ts][ScanAI] OCR: ${ocrText.length} chars in ${(ocrSw.elapsedMilliseconds / 1000.0).toStringAsFixed(1)}s');

    if (mode == RecognitionMode.ocrOnly) {
      if (ocrText.trim().length >= _minOcrCharsForTextOnly) {
        final result = await _tryOcrTextBasicInfo(
          ocrText,
          maxTokens: maxTokens,
          threads: threads,
          contextSize: contextSize,
        );
        await disposeModel();
        if (result != null) return result;
      }
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] ocrOnly: no usable OCR text for basic info',
      );
      return (MappingPatient.empty(), MappingEncounter.empty());
    }

    if (ocrText.trim().length >= _minOcrCharsForTextOnly) {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] OCR has enough text, trying text-only (fast path)...');
      try {
        final textResult = await _tryTextOnlyBasicInfo(ocrText, maxTokens, threads, contextSize);
        if (textResult != null) {
          final (patient, container, docCategory) = textResult;
          final postProcessed = PatientPostProcessor.postProcess(patient, ocrText);
          if (_isUsableResult(postProcessed)) {
            final containerType = container is MappingDiagnosticReport ? 'DiagnosticReport' : 'Encounter';
            ScanLogBuffer.instance.log('[$_ts][ScanAI] text-only succeeded: ${postProcessed.givenName.value} ${postProcessed.familyName.value}, label=${postProcessed.identifierLabel}, container=$containerType, category=$docCategory');
            return (postProcessed, container);
          }
          ScanLogBuffer.instance.log('[$_ts][ScanAI] text-only result was empty, falling back to vision...');
        }
      } catch (e) {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] text-only failed: $e, falling back to vision...');
      } finally {
        await disposeModel();
      }
    } else {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] OCR too short (${ocrText.trim().length} < $_minOcrCharsForTextOnly chars), using vision directly...');
    }

    return _visionBasicInfo(imagePaths, ocrText, maxTokens, gpuLayers, threads, contextSize);
  }

  Future<List<AiImageBytes>> _toAiImageBytes(
    List<DocumentBytesInput> documents,
  ) async {
    final images = <AiImageBytes>[];
    for (final document in documents) {
      final bytes = await ImageBytesNormalizer.normalize(document.bytes);
      images.add(
        AiImageBytes(
          bytes: bytes,
          mimeType: _mimeTypeAfterNormalization(document.mimeType, bytes),
        ),
      );
    }
    return images;
  }

  String _mimeTypeAfterNormalization(String originalMimeType, Uint8List bytes) {
    final isJpeg = bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;
    return isJpeg ? 'image/jpeg' : originalMimeType;
  }

  Future<(MappingPatient, MappingResource)> processMapBasicInfoFromBytes(
    List<DocumentBytesInput> documents, {
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async {
    ScanLogBuffer.instance
        .log('[$_ts][ScanAI] === BASIC INFO EXTRACTION (bytes) ===');

    final mode = _resolveRecognitionMode(recognitionMode);
    final images = await _toAiImageBytes(documents);
    if (images.isEmpty) {
      return (MappingPatient.empty(), MappingEncounter.empty());
    }

    if (kIsWeb && mode != RecognitionMode.visionOnly) {
      final ocrText = (await _runWebTesseractOcr(images)).trim();
      if (ocrText.length >= _minOcrCharsForTextOnly) {
        final hybrid = await _tryOcrTextBasicInfo(
          ocrText,
          maxTokens: maxTokens,
          threads: threads,
          contextSize: contextSize,
        );
        if (hybrid != null) return hybrid;
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] OCR text basic info did not produce a result',
        );
      } else {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] web OCR too short for text path '
          '(${ocrText.length} < $_minOcrCharsForTextOnly)',
        );
      }
    }

    if (mode == RecognitionMode.ocrOnly) {
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] ocrOnly: no usable OCR text for basic info',
      );
      return (MappingPatient.empty(), MappingEncounter.empty());
    }

    final prompt = BasicInfoVisionPrompt().buildPrompt();
    final response = await byteRecognitionService.generateFromBytes(
      prompt: prompt,
      images: images,
      maxTokens: maxTokens,
    );

    if (response == null || response.trim().isEmpty) {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] bytes basic: empty response');
      return (MappingPatient.empty(), MappingEncounter.empty());
    }

    final (patient, container, docCategory) =
        _parseBasicInfoResponse(response, '');
    final postProcessed = PatientPostProcessor.postProcess(patient, '');

    final containerType =
        container is MappingDiagnosticReport ? 'DiagnosticReport' : 'Encounter';
    ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] bytes vision result: ${postProcessed.givenName.value} ${postProcessed.familyName.value}, container=$containerType, category=$docCategory');

    return (postProcessed, container);
  }

  Future<MappingResource> mapContainerOnly(
    String ocrText, {
    int? maxTokens,
    int? threads,
    int? contextSize,
  }) async {
    ScanLogBuffer.instance.log('[$_ts][ScanAI] === CONTAINER-ONLY EXTRACTION (pre-matched patient) ===');

    final textCtx = (contextSize == null || contextSize < 2048) ? 2048 : contextSize;

    final truncated = ocrText.length > 1500 ? ocrText.substring(0, 1500) : ocrText;
    final prompt = '''What type of medical document is this? Return ONLY a single JSON object.
Text:
$truncated
---
Most documents are hospital visits. Use Encounter for: discharge letters, admission notes, consultation notes, observation sheets, referrals, prescriptions, any hospital/clinic visit document.
{"resourceType":"Encounter","encounterType":"<the document heading/title>","periodStart":"YYYY-MM-DD"}

Use DiagnosticReport ONLY for standalone lab test results (blood tests, urine tests, imaging reports):
{"resourceType":"DiagnosticReport","reportName":"<test name>","conclusion":"","issuedDate":"YYYY-MM-DD"}

Rules:
- encounterType = the document HEADING at the top (e.g. "Bilet de iesire din spital", "Foaie de observatie", "Scrisoare medicala", "Consult cardiologie"). NOT the diagnosis. NOT "Admission" or "Visit".
- "Diagnostic externare", "Diagnostic", "Epicriza" are SECTIONS inside a discharge letter, not the document type. Use "Bilet de iesire din spital" instead.
- periodStart/issuedDate MUST be full date with year: YYYY-MM-DD (e.g. 2025-09-02). Never omit the year.
- Empty string for missing fields.''';

    ScanLogBuffer.instance.log('[$_ts][ScanAI] running container-only inference, prompt ${prompt.length} chars...');

    final response = await aiGenerationCoordinator.generateText(
      prompt: prompt,
      maxTokens: maxTokens ?? 256,
      localOptions: AiLocalGenerationOptions(
        contextSize: textCtx,
        threads: threads,
      ),
    );

    await disposeModel();

    if (response == null || response.isEmpty) {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] container-only: empty response');
      return MappingEncounter.empty();
    }

    ScanLogBuffer.instance.log('[$_ts][ScanAI] container-only response: ${response.length > 200 ? response.substring(0, 200) : response}');

    try {
      final cleaned = response.replaceAll(_markdownFenceRegex, '').trim();
      final json = jsonDecode(cleaned.startsWith('[') ? cleaned : '[$cleaned]') as List;
      if (json.isEmpty) return MappingEncounter.empty();

      final first = json.first as Map<String, dynamic>;
      if (first['resourceType'] == 'DiagnosticReport') {
        return MappingDiagnosticReport.fromJson(first);
      }
      return MappingEncounter.fromJson(first);
    } catch (e) {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] container-only parse failed: $e');
      return MappingEncounter.empty();
    }
  }

  Future<(MappingPatient, MappingResource, String)?> _tryTextOnlyBasicInfo(
    String ocrText,
    int? maxTokens,
    int? threads,
    int? contextSize,
  ) async {
    final textCtx = (contextSize == null || contextSize < 2048) ? 2048 : contextSize;
    ScanLogBuffer.instance.log('[$_ts][ScanAI] requesting text-only generation...');

    final prompt = BasicInfoPrompt().buildPrompt(ocrText);
    ScanLogBuffer.instance.log('[$_ts][ScanAI] running text inference, prompt ${prompt.length} chars...');

    final response = await aiGenerationCoordinator.generateText(
      prompt: prompt,
      maxTokens: maxTokens,
      localOptions: AiLocalGenerationOptions(
        contextSize: textCtx,
        threads: threads,
      ),
    );

    ScanLogBuffer.instance.log('[$_ts][ScanAI] parsing text-only response...');
    return _parseBasicInfoResponse(response, ocrText);
  }

  Future<(MappingPatient, MappingResource)> _visionBasicInfo(
    List<String> imagePaths,
    String ocrText,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
  ) async {
    ScanLogBuffer.instance.log('[$_ts][ScanAI] --- VISION FALLBACK ---');
    ScanLogBuffer.instance.log('[$_ts][ScanAI] requesting vision generation...');

    try {
      final prompt = BasicInfoVisionPrompt(ocrText: ocrText).buildPrompt();
      ScanLogBuffer.instance.log('[$_ts][ScanAI] running vision inference...');

      final response = await withNormalizedScanImages(
        imagePaths,
        (normalizedPaths) => aiGenerationCoordinator.generateVision(
          prompt: prompt,
          imagePaths: normalizedPaths,
          maxTokens: maxTokens,
          localOptions: AiLocalGenerationOptions(
            contextSize: contextSize,
            gpuLayers: gpuLayers,
            threads: threads,
          ),
        ),
      );

      ScanLogBuffer.instance.log('[$_ts][ScanAI] parsing vision response...');
      final (patient, container, docCategory) = _parseBasicInfoResponse(response, ocrText);

      final postProcessed = PatientPostProcessor.postProcess(patient, ocrText);

      final containerType = container is MappingDiagnosticReport ? 'DiagnosticReport' : 'Encounter';
      ScanLogBuffer.instance.log('[$_ts][ScanAI] vision result: ${postProcessed.givenName.value} ${postProcessed.familyName.value}, label=${postProcessed.identifierLabel}, container=$containerType, category=$docCategory');

      return (postProcessed, container);
    } finally {
      await disposeModel();
    }
  }

  Stream<MappingResourcesWithProgress> processMapRemainingResources(
    List<String> imagePaths, {
    String? documentCategory,
    bool useVision = false,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async* {
    final mode = _resolveRecognitionMode(recognitionMode);
    final ocrText = mode == RecognitionMode.visionOnly
        ? ''
        : await _runOcrOnImages(imagePaths);
    final shouldUseVision =
        mode == RecognitionMode.visionOnly || useVision;

    ScanLogBuffer.instance.log('[$_ts][ScanAI] === REMAINING RESOURCES EXTRACTION ===');
    ScanLogBuffer.instance.log('[$_ts][ScanAI] category=$documentCategory, OCR ${ocrText.length} chars, pages=${imagePaths.length}, maxTokens=${maxTokens ?? 'default'}, useVision=$shouldUseVision, mode=${mode.name}');

    List<MappingResource> allResources = [];
    final confidenceText = ocrText.isNotEmpty ? ocrText : null;

    if (mode == RecognitionMode.ocrOnly) {
      if (ocrText.trim().length < _minOcrCharsForTextOnly) {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] ocrOnly: OCR too short for remaining resources',
        );
        yield (const [], 1.0);
        return;
      }
      final resources = await _tryOcrTextRemainingResources(
        ocrText,
        documentCategory: documentCategory,
        maxTokens: maxTokens,
        threads: threads,
        contextSize: contextSize,
      );
      yield (resources.toSet().toList(), 1.0);
      return;
    }

    // Local-only preflight (RAM/context) must not run on the cloud path.
    final providerSelection =
        await aiGenerationCoordinator.resolveProvider();
    final isLocalProvider =
        providerSelection.kind == AiProviderKind.onDevice;
    ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] provider=${providerSelection.kind.name} (${providerSelection.reason.name})');

    if (shouldUseVision) {
      final promptBuilder = await RemainingResourcesVisionPrompt.create(
        documentCategory: documentCategory,
        ocrText: ocrText,
        maxOcrLength: _visionOcrMaxLength,
        includeFewShot: false,
      );
      final prompt = promptBuilder.buildPrompt();

      final batches = <List<String>>[];
      for (var i = 0; i < imagePaths.length; i += _visionBatchSize) {
        batches.add(
          imagePaths.sublist(
            i,
            i + _visionBatchSize > imagePaths.length
                ? imagePaths.length
                : i + _visionBatchSize,
          ),
        );
      }

      ScanLogBuffer.instance.log('[$_ts][ScanAI] vision: ${batches.length} batch(es) of up to $_visionBatchSize images, OCR trimmed to $_visionOcrMaxLength chars, no few-shot');

      for (var batchIdx = 0; batchIdx < batches.length; batchIdx++) {
        if (shouldCancelGeneration) return;

        if (isLocalProvider) {
          final health = await networkDataSource.checkMemoryHealth(
            withVision: true,
            contextSize: contextSize,
          );
          if (!health.canProceed) {
            ScanLogBuffer.instance.log('[$_ts][ScanAI] memory too low (${health.availableMB}MB < ${health.requiredMB}MB), switching to text fallback');
            break;
          }
        }

        final batch = batches[batchIdx];
        try {
          ScanLogBuffer.instance.log('[$_ts][ScanAI] vision batch ${batchIdx + 1}/${batches.length} (${batch.length} images)...');

          final response = await withNormalizedScanImages(
            batch,
            (normalizedPaths) => aiGenerationCoordinator.generateVision(
              prompt: prompt,
              imagePaths: normalizedPaths,
              maxTokens: maxTokens,
              localOptions: AiLocalGenerationOptions(
                contextSize: contextSize,
                gpuLayers: gpuLayers,
                threads: threads,
              ),
            ),
          );

          final parsed = _parseResourcesFromResponse(response, confidenceText);
          allResources.addAll(parsed);
          ScanLogBuffer.instance.log('[$_ts][ScanAI] batch ${batchIdx + 1}: ${parsed.length} resources');

          final progress = (batchIdx + 1) / (batches.length + 1);
          yield (allResources.toSet().toList(), progress);
        } catch (e) {
          ScanLogBuffer.instance.log('[$_ts][ScanAI] vision batch ${batchIdx + 1} failed: $e');
          if (_isCloudFailure(e)) rethrow;
        }
      }
    } else {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] vision disabled by user, using text-only');
    }

    if (allResources.isEmpty && ocrText.trim().isNotEmpty) {
      ScanLogBuffer.instance.log('[$_ts][ScanAI] --- TEXT-ONLY FALLBACK ---');
      await disposeModel();

      final fallbackPromptBuilder = await RemainingResourcesVisionPrompt.create(
        documentCategory: documentCategory,
        ocrText: ocrText,
        maxOcrLength: 2000,
        includeFewShot: true,
      );
      final fallbackPrompt = fallbackPromptBuilder.buildPrompt();

      final textCtx = (contextSize == null || contextSize < 2048) ? 2048 : contextSize;

      try {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] running text-only inference, prompt ${fallbackPrompt.length} chars...');
        final response = await aiGenerationCoordinator.generateText(
          prompt: fallbackPrompt,
          maxTokens: maxTokens,
          localOptions: AiLocalGenerationOptions(
            contextSize: textCtx,
            threads: threads,
          ),
        );

        allResources = _parseResourcesFromResponse(response, confidenceText);
        ScanLogBuffer.instance.log('[$_ts][ScanAI] text fallback: ${allResources.length} resources');
      } catch (e) {
        ScanLogBuffer.instance.log('[$_ts][ScanAI] text fallback failed: $e');
        if (_isCloudFailure(e)) rethrow;
        final msg = e.toString().toLowerCase();
        if (msg.contains('tokenization') || msg.contains('prompt too long')) {
          rethrow;
        }
      }
    }

    if (ocrText.isNotEmpty) {
      allResources = ObservationOcrValidator.validate(allResources, ocrText);
    }

    yield (allResources.toSet().toList(), 1.0);
  }

  Stream<MappingResourcesWithProgress> processMapRemainingResourcesFromBytes(
    List<DocumentBytesInput> documents, {
    String? documentCategory,
    int? maxTokens,
    int? gpuLayers,
    int? threads,
    int? contextSize,
    RecognitionMode? recognitionMode,
  }) async* {
    ScanLogBuffer.instance
        .log('[$_ts][ScanAI] === REMAINING RESOURCES EXTRACTION (bytes) ===');

    final mode = _resolveRecognitionMode(recognitionMode);
    final images = await _toAiImageBytes(documents);
    ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] category=$documentCategory, pages=${images.length}, maxTokens=${maxTokens ?? 'default'}, mode=${mode.name}');

    if (images.isEmpty) {
      yield (const [], 1.0);
      return;
    }

    if (kIsWeb && mode != RecognitionMode.visionOnly) {
      if (shouldCancelGeneration) return;

      final ocrText = (await _runWebTesseractOcr(images)).trim();
      if (ocrText.length >= _minOcrCharsForTextOnly) {
        final resources = await _tryOcrTextRemainingResources(
          ocrText,
          documentCategory: documentCategory,
          maxTokens: maxTokens,
          threads: threads,
          contextSize: contextSize,
        );
        if (resources.isNotEmpty) {
          yield (resources.toSet().toList(), 1.0);
          return;
        }
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] OCR text remaining resources did not produce a '
          'result, falling back to vision',
        );
      } else {
        ScanLogBuffer.instance.log(
          '[$_ts][ScanAI] web OCR too short for text path '
          '(${ocrText.length} < $_minOcrCharsForTextOnly)',
        );
      }
    }

    if (mode == RecognitionMode.ocrOnly) {
      ScanLogBuffer.instance.log(
        '[$_ts][ScanAI] ocrOnly: no usable OCR text for remaining resources',
      );
      yield (const [], 1.0);
      return;
    }

    final promptBuilder = await RemainingResourcesVisionPrompt.create(
      documentCategory: documentCategory,
      ocrText: null,
      maxOcrLength: 0,
      includeFewShot: false,
    );
    final prompt = promptBuilder.buildPrompt();

    final batches = <List<AiImageBytes>>[];
    for (var i = 0; i < images.length; i += _visionBatchSize) {
      batches.add(
        images.sublist(
          i,
          i + _visionBatchSize > images.length
              ? images.length
              : i + _visionBatchSize,
        ),
      );
    }

    var allResources = <MappingResource>[];

    for (var batchIdx = 0; batchIdx < batches.length; batchIdx++) {
      if (shouldCancelGeneration) return;

      try {
        ScanLogBuffer.instance.log(
            '[$_ts][ScanAI] bytes vision batch ${batchIdx + 1}/${batches.length} (${batches[batchIdx].length} images)...');

        final response = await byteRecognitionService.generateFromBytes(
          prompt: prompt,
          images: batches[batchIdx],
          maxTokens: maxTokens,
        );

        final parsed = _parseResourcesFromResponse(response, null);
        allResources = allResources.toSet().toList()..addAll(parsed);
        ScanLogBuffer.instance.log(
            '[$_ts][ScanAI] bytes batch ${batchIdx + 1}: ${parsed.length} resources');

        yield (
          allResources.toSet().toList(),
          (batchIdx + 1) / (batches.length + 1)
        );
      } catch (e) {
        ScanLogBuffer.instance.log(
            '[$_ts][ScanAI] bytes vision batch ${batchIdx + 1} failed: $e');
        if (_isCloudFailure(e)) rethrow;
      }
    }

    yield (allResources.toSet().toList(), 1.0);
  }

  static bool _shouldSkipResource(Map<String, dynamic> json) {
    final type = json['resourceType'] as String?;
    if (type == null) return true;
    if (_basicInfoTypes.contains(type)) return true;

    if (type == 'Observation') {
      final value = (json['value'] as String?)?.trim() ?? '';
      if (value.isEmpty) return false;
      if (_booleanValues.contains(value.toLowerCase())) return true;
      if (!_numericValue.hasMatch(value) && value.split(RegExp(r'\s+')).length > 2) return true;
    }

    if (type == 'Condition') {
      final name = (json['conditionName'] as String?)?.trim() ?? '';
      if (_sectionHeaders.hasMatch(name)) return true;
      if (name.split(RegExp(r'\s+')).length > 10) return true;
    }

    return false;
  }

  static List<Map<String, dynamic>> _deduplicateResources(List<dynamic> jsonList) {
    final seen = <String>{};
    final result = <Map<String, dynamic>>[];
    for (final item in jsonList) {
      if (item is! Map<String, dynamic>) continue;
      final type = item['resourceType'] as String? ?? '';
      final nameKey = item['conditionName'] ?? item['observationName'] ??
          item['medicationName'] ?? item['procedureName'] ??
          item['practitionerName'] ?? item['organizationName'] ??
          item['substance'] ?? '';
      final key = '$type:${(nameKey as String).toLowerCase().trim()}';
      if (seen.contains(key)) continue;
      seen.add(key);
      result.add(item);
    }
    return result;
  }

  List<MappingResource> _parseResourcesFromResponse(
    String? response,
    String? confidenceText,
  ) {
    final cleaned = _stripMarkdownFences(response ?? '');
    final repaired = _repairTruncatedJsonArray(cleaned);
    List<dynamic> jsonList = jsonDecode(repaired);
    final deduplicated = _deduplicateResources(jsonList);

    List<MappingResource> resources = [];
    for (final json in deduplicated) {
      if (_shouldSkipResource(json)) {
        ScanLogBuffer.instance.log('[ScanAI] skipped ${json['resourceType']}: ${json['conditionName'] ?? json['observationName'] ?? json['value'] ?? ''}');
        continue;
      }

      MappingResource resource = MappingResource.fromJson(json);
      resource = resource.populateConfidence(
        confidenceText ??
            json.values
                .whereType<String>()
                .where((v) => v.isNotEmpty)
                .join(' '),
      );

      if (resource.isValid) {
        resources.add(resource);
      }
    }
    return resources;
  }
}
