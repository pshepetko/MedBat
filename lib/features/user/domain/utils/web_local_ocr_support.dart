import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/user/domain/services/id_card_extractor.dart';
import 'package:medbat/features/user/domain/utils/web_id_card_parser.dart';

/// Pure helpers for the Web local-OCR patient flow.
///
/// When the user selects the in-browser Tesseract engine (`ocrOnly`), the
/// patient dialog recognises text locally and sends it to the A2A agent for
/// profile formation. The cloud-consent gate of `ByteRecognitionServiceWeb` is
/// intentionally not involved on this path.
class WebLocalOcrSupport {
  const WebLocalOcrSupport._();

  /// True only when the current platform is Web and the local Tesseract mode is
  /// explicitly selected.
  static bool shouldUseLocalWebOcr({
    required bool isWeb,
    required RecognitionMode mode,
  }) {
    return isWeb && mode == RecognitionMode.ocrOnly;
  }

  /// Fallback parser used when A2A is disabled, fails or times out.
  ///
  /// Mirrors the merge order used by the existing ID-card scan flow so the
  /// dialog can still populate the form from locally recognised text.
  static IdCardExtractionResult parseFallback(
    String ocrText, {
    String? countryCode,
  }) {
    final text = ocrText.trim();
    if (text.isEmpty) return const IdCardExtractionResult();

    return WebIdCardParser.parse(text)
        .merge(IdCardExtractor.extract(text, countryCode))
        .merge(IdCardExtractor.extract(text, null));
  }
}
