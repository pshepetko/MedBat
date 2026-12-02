import 'package:healthwithme/features/user/domain/services/id_card_extractor.dart';

/// Parses label/value text returned by the Web OCR service.
///
/// Web OCR goes through the cloud model, so it may return the same fields with
/// generic English labels regardless of the selected country. This parser
/// extracts those labels directly and can be merged with the country-specific
/// [IdCardExtractor] result.
class WebIdCardParser {
  const WebIdCardParser._();

  static const _labels = [
    'Given Names',
    'Given Name',
    'First Name',
    'Forenames',
    'Forename',
    'Family Name',
    'Last Name',
    'Surname',
    'Document Number',
    'Document ID',
    'ID Number',
    'Identifier',
    'Date of Birth',
    'Birth Date',
    'DOB',
    'Gender',
    'Sex',
    'Blood Type',
    'Emergency Phone Contact',
    'Emergency Phone',
    'Emergency Contact',
    'Phone',
  ];

  static IdCardExtractionResult parse(String text) {
    final given = _labelValue(text, const [
      'Given Names',
      'Given Name',
      'First Name',
      'Forenames',
      'Forename',
    ]);
    final family = _labelValue(text, const [
      'Family Name',
      'Last Name',
      'Surname',
    ]);
    final documentId = _labelValue(text, const [
      'Document Number',
      'Document ID',
      'ID Number',
      'Identifier',
      'ID',
    ]);
    final dob = _labelValue(text, const ['Date of Birth', 'Birth Date', 'DOB']);
    final gender = _labelValue(text, const ['Gender', 'Sex']);
    final bloodType = _labelValue(text, const ['Blood Type']);
    final emergencyPhone = _labelValue(text, const [
      'Emergency Phone Contact',
      'Emergency Phone',
      'Emergency Contact',
      'Phone',
    ]);

    return IdCardExtractionResult(
      givenName: given,
      familyName: family,
      identifierValue: documentId,
      identifierLabel: documentId == null ? null : 'ID',
      dateOfBirth: _parseDate(dob),
      gender: _parseGender(gender),
      bloodType: _parseBloodType(bloodType),
      emergencyPhone: emergencyPhone,
    );
  }

  static String? _labelValue(String text, List<String> labels) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      for (final label in labels) {
        final match = RegExp(
          '^${RegExp.escape(label)}\\s*[:\\-]?\\s*(.*)\$',
          caseSensitive: false,
        ).firstMatch(line);
        if (match == null) continue;

        final inlineValue = match.group(1)?.trim() ?? '';
        if (inlineValue.isNotEmpty) return inlineValue;

        if (i + 1 < lines.length && !_isLabelLine(lines[i + 1])) {
          return lines[i + 1];
        }
      }
    }

    return null;
  }

  static bool _isLabelLine(String line) {
    return _labels.any(
      (label) => RegExp(
        '^${RegExp.escape(label)}\\s*[:\\-]?',
        caseSensitive: false,
      ).hasMatch(line),
    );
  }

  static String? _parseDate(String? raw) {
    if (raw == null) return null;
    final value = raw.trim();
    if (value.isEmpty) return null;

    final iso = RegExp(
      r'^(\d{4})[.\-/](\d{1,2})[.\-/](\d{1,2})',
    ).firstMatch(value);
    if (iso != null) {
      return _formatDate(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    final dayFirst = RegExp(
      r'^(\d{1,2})[.\-/](\d{1,2})[.\-/](\d{4})',
    ).firstMatch(value);
    if (dayFirst != null) {
      return _formatDate(
        int.parse(dayFirst.group(3)!),
        int.parse(dayFirst.group(2)!),
        int.parse(dayFirst.group(1)!),
      );
    }

    final parsed = DateTime.tryParse(value);
    if (parsed == null) return null;
    return _formatDate(parsed.year, parsed.month, parsed.day);
  }

  static String? _formatDate(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  }

  static String? _parseGender(String? raw) {
    if (raw == null) return null;
    final value = raw.trim().toUpperCase();
    if (value.isEmpty) return null;
    if (value.startsWith('M')) return 'male';
    if (value.startsWith('F')) return 'female';
    return null;
  }

  static String? _parseBloodType(String? raw) {
    if (raw == null) return null;
    final value = raw
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('POSITIVE', '+')
        .replaceAll('NEGATIVE', '-');
    if (RegExp(r'^(A|B|AB|O)[+-]$').hasMatch(value)) return value;
    return null;
  }
}
