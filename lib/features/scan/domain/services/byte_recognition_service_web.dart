import 'dart:convert';

import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service_contract.dart';

const String _defaultRecognitionPrompt =
    'Extract all visible text from the provided document image(s). '
    'Return only the extracted text, preserving line breaks. '
    'Do not add commentary or markdown fences.';

const Set<String> _rawTextKeys = {
  'text',
  'rawtext',
  'rawocrtext',
  'ocrtext',
  'extractedtext',
  'content',
};

class ByteRecognitionServiceWeb implements ByteRecognitionService {
  ByteRecognitionServiceWeb(this._aiGenerationService);

  final AiGenerationService _aiGenerationService;

  @override
  bool get isSupported => true;

  @override
  Future<bool> isAvailable() => _aiGenerationService.isAvailable();

  @override
  Future<String?> recognizeText({
    required List<AiImageBytes> images,
    String? prompt,
    int? maxTokens,
  }) async {
    if (images.isEmpty) return null;

    final requestedPrompt = prompt?.trim();
    final effectivePrompt = requestedPrompt == null || requestedPrompt.isEmpty
        ? _defaultRecognitionPrompt
        : requestedPrompt;

    final response = await _aiGenerationService.generateVisionFromBytes(
      prompt: effectivePrompt,
      images: images,
      maxTokens: maxTokens,
    );

    return _toReadableText(response);
  }

  /// The cloud model is configured with a JSON system instruction, so the OCR
  /// response may be wrapped in JSON even when plain text is requested. Convert
  /// it back to label/value lines so text-based extractors keep working.
  String? _toReadableText(String? raw) {
    if (raw == null) return null;

    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final unfenced = trimmed
        .replaceAll(RegExp(r'```(?:json)?', caseSensitive: false), '')
        .replaceAll('```', '')
        .trim();
    if (unfenced.isEmpty) return null;

    dynamic decoded;
    try {
      decoded = jsonDecode(unfenced);
    } catch (_) {
      return unfenced;
    }

    final lines = <String>[];
    if (_collectText(decoded, lines) && lines.isNotEmpty) {
      return lines.join('\n');
    }

    return unfenced;
  }

  bool _collectText(dynamic value, List<String> lines, [String? key]) {
    if (value is Map) {
      for (final entry in value.entries) {
        final normalizedKey = _normalizeKey(entry.key.toString());
        final entryValue = entry.value;
        if (entryValue is String &&
            _rawTextKeys.contains(normalizedKey) &&
            entryValue.trim().isNotEmpty) {
          lines.add(entryValue.trim());
          return true;
        }
      }

      for (final entry in value.entries) {
        _collectText(entry.value, lines, entry.key.toString());
      }
      return lines.isNotEmpty;
    }

    if (value is List) {
      for (final item in value) {
        _collectText(item, lines, key);
      }
      return lines.isNotEmpty;
    }

    if (value == null) return lines.isNotEmpty;

    final stringValue = value.toString().trim();
    if (stringValue.isEmpty) return lines.isNotEmpty;

    final label = key == null ? '' : _humanizeKey(key);
    lines.add(label.isEmpty ? stringValue : '$label: $stringValue');
    return true;
  }

  String _normalizeKey(String key) =>
      key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  String _humanizeKey(String key) {
    switch (_normalizeKey(key)) {
      case 'givenname':
      case 'givennames':
      case 'firstname':
      case 'firstnames':
      case 'forename':
      case 'forenames':
      case 'given':
        return 'Given Name';
      case 'familyname':
      case 'familynames':
      case 'surname':
      case 'lastname':
      case 'lastnames':
      case 'family':
        return 'Family Name';
      case 'documentid':
      case 'documentnumber':
      case 'documentno':
      case 'id':
      case 'idnumber':
      case 'idno':
      case 'identifier':
      case 'identifiervalue':
      case 'mrn':
        return 'Document ID';
      case 'dateofbirth':
      case 'birthdate':
      case 'dob':
        return 'Date of Birth';
      case 'gender':
      case 'sex':
        return 'Gender';
      case 'bloodtype':
        return 'Blood Type';
      case 'emergencyphone':
      case 'emergencyphonecontact':
      case 'emergencycontact':
      case 'contactphone':
      case 'phone':
        return 'Emergency Phone';
      default:
        return key;
    }
  }

  @override
  Future<String?> generateFromBytes({
    required String prompt,
    required List<AiImageBytes> images,
    int? maxTokens,
  }) {
    if (images.isEmpty) return Future.value(null);
    return _aiGenerationService.generateVisionFromBytes(
      prompt: prompt,
      images: images,
      maxTokens: maxTokens,
    );
  }
}
