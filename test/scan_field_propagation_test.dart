import 'package:flutter_test/flutter_test.dart';
import 'package:healthwithme/features/records/domain/entity/encounter/encounter.dart';
import 'package:healthwithme/features/scan/domain/entity/mapping_resources/mapping_diagnostic_report.dart';
import 'package:healthwithme/features/scan/domain/entity/mapping_resources/mapping_encounter.dart';
import 'package:healthwithme/features/scan/domain/entity/text_field_descriptor.dart';

void main() {
  test('DiagnosticReport issuedDate is rendered as a date field', () {
    final descriptors = const MappingDiagnosticReport().getFieldDescriptors();

    expect(descriptors['issuedDate']!.fieldType, FieldType.date);
    expect(descriptors['issuedDate']!.validators, isNotNull);
  });

  test('Encounter edits seeded from an existing resource preserve other fields',
      () {
    final existing = Encounter(
      id: 'enc-1',
      resourceId: 'enc-1',
      title: 'Cardiology visit',
      date: DateTime(2025, 1, 2),
    );

    final seeded = MappingEncounter.fromFhirResource(existing);
    final updated =
        seeded.copyWithMap({'periodStart': '2025-02-03'}) as MappingEncounter;

    expect(updated.id, 'enc-1');
    expect(updated.encounterType.value, 'Cardiology visit');
    expect(updated.periodStart.value, '2025-02-03');
  });
}
