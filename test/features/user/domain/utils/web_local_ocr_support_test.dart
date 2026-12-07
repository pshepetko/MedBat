import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/user/domain/utils/web_local_ocr_support.dart';

void main() {
  group('shouldUseLocalWebOcr', () {
    test('is true only for Web with the local Tesseract mode', () {
      expect(
        WebLocalOcrSupport.shouldUseLocalWebOcr(
          isWeb: true,
          mode: RecognitionMode.ocrOnly,
        ),
        isTrue,
      );
    });

    test('is false for Gemini vision mode on Web', () {
      expect(
        WebLocalOcrSupport.shouldUseLocalWebOcr(
          isWeb: true,
          mode: RecognitionMode.visionOnly,
        ),
        isFalse,
      );
    });

    test('is false for auto mode on Web', () {
      expect(
        WebLocalOcrSupport.shouldUseLocalWebOcr(
          isWeb: true,
          mode: RecognitionMode.auto,
        ),
        isFalse,
      );
    });

    test('is false outside Web even when local mode is selected', () {
      expect(
        WebLocalOcrSupport.shouldUseLocalWebOcr(
          isWeb: false,
          mode: RecognitionMode.ocrOnly,
        ),
        isFalse,
      );
    });
  });

  group('parseFallback', () {
    test('returns no data for empty text', () {
      final result = WebLocalOcrSupport.parseFallback('   ');
      expect(result.hasData, isFalse);
    });

    test('parses label/value OCR text into patient fields', () {
      final result = WebLocalOcrSupport.parseFallback(
        'Given Name: Sample\n'
        'Family Name: Person\n'
        'Date of Birth: 1990-01-02\n'
        'Gender: F\n'
        'Document ID: ABC123456\n',
      );

      expect(result.givenName, 'Sample');
      expect(result.familyName, 'Person');
      expect(result.dateOfBirth, '1990-01-02');
      expect(result.gender, 'female');
      expect(result.identifierValue, 'ABC123456');
      expect(result.hasData, isTrue);
    });
  });
}
