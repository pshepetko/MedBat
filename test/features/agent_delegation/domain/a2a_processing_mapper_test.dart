import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_fhir_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_processing_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_observation.dart';

const _patientJson = {
  'resourceType': 'Patient',
  'id': 'patient-1',
  'name': [
    {
      'given': ['Jane'],
      'family': 'Doe',
    },
  ],
};

const _bloodPressureJson = {
  'resourceType': 'Observation',
  'id': 'obs-blood-pressure',
  'status': 'final',
  'code': {
    'coding': [
      {
        'system': 'http://loinc.org',
        'code': '85354-9',
        'display': 'Blood pressure panel',
      },
    ],
    'text': 'Blood pressure',
  },
  'component': [
    {
      'code': {
        'coding': [
          {
            'system': 'http://loinc.org',
            'code': '8480-6',
            'display': 'Systolic blood pressure',
          },
        ],
      },
      'valueQuantity': {'value': 126, 'unit': 'mmHg'},
    },
    {
      'code': {
        'coding': [
          {
            'system': 'http://loinc.org',
            'code': '8462-4',
            'display': 'Diastolic blood pressure',
          },
        ],
      },
      'valueQuantity': {'value': 80, 'unit': 'mmHg'},
    },
  ],
};

void main() {
  test('maps a component-based blood pressure panel into the standard card', () {
    final mapped = const A2AFhirMapper().map(
      [_patientJson, _bloodPressureJson],
      provenance: const A2AProvenance(),
      subjectId: 'patient-1',
    );
    expect(mapped.issues, isEmpty);
    expect(mapped.resources, hasLength(2));

    final staged = A2AStagedResult(
      provenance: const A2AProvenance(),
      subjectId: 'patient-1',
      resources: mapped.resources,
    );

    final result = const A2AProcessingMapper().map(
      staged,
      fallbackEncounterLabel: 'Document',
    );
    expect(result, isNotNull);

    final observation =
        result!.resources.whereType<MappingObservation>().single;
    expect(observation.observationName.value, 'Blood pressure');
    expect(observation.value.value, '126/80');
    expect(observation.unit.value, 'mmHg');
  });
}
