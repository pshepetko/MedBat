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
    final observation = _cards([_patientJson, _bloodPressureJson]).single;
    expect(observation.observationName.value, 'Blood pressure');
    expect(observation.value.value, '126/80');
    expect(observation.unit.value, 'mmHg');
  });

  test('expands a component-based panel into one card per component', () {
    const thyroidPanel = {
      'resourceType': 'Observation',
      'id': 'obs-thyroid-panel',
      'status': 'final',
      'code': {
        'coding': [
          {
            'system': 'http://loinc.org',
            'code': '24357-6',
            'display': 'Thyroid panel',
          },
        ],
        'text': 'Thyroid panel',
      },
      'component': [
        {
          'code': {
            'coding': [
              {'system': 'http://loinc.org', 'code': '3016-3'},
            ],
            'text': 'TSH',
          },
          'valueQuantity': {'value': 2.5, 'unit': 'мМО/л'},
        },
        {
          'code': {
            'coding': [
              {'system': 'http://loinc.org', 'code': '3024-7'},
            ],
            'text': 'Free T4',
          },
          'valueQuantity': {'value': 1.2, 'unit': 'нг/дл'},
        },
        {
          'code': {
            'coding': [
              {'system': 'http://loinc.org', 'code': '3051-0'},
            ],
            'text': 'Free T3',
          },
          'valueString': '4.5',
        },
        {
          'code': {
            'coding': [
              {'system': 'http://loinc.org', 'code': '3033-0'},
            ],
            'text': 'ATPO',
          },
          'valueQuantity': {'value': 15, 'comparator': '<', 'unit': 'МО/мл'},
        },
      ],
    };

    final cards = _cards([_patientJson, thyroidPanel]);
    expect(cards, hasLength(4));
    expect(
      cards.map((card) => card.observationName.value),
      containsAll(['TSH', 'Free T4', 'Free T3', 'ATPO']),
    );

    final t4 = cards.firstWhere(
      (card) => card.observationName.value == 'Free T4',
    );
    expect(t4.value.value, '1.2');
    expect(t4.unit.value, 'нг/дл');

    final atpo =
        cards.firstWhere((card) => card.observationName.value == 'ATPO');
    expect(atpo.value.value, '< 15');
    expect(atpo.unit.value, 'МО/мл');
  });

  test('preserves qualitative string/codeable values', () {
    const pcrObservation = {
      'resourceType': 'Observation',
      'id': 'obs-pcr',
      'status': 'final',
      'code': {
        'coding': [
          {'system': 'http://loinc.org', 'code': '94500-6'},
        ],
        'text': 'SARS-CoV-2 RNA',
      },
      'valueCodeableConcept': {
        'text': 'не виявлено',
      },
    };

    final card = _cards([_patientJson, pcrObservation]).single;
    expect(card.observationName.value, 'SARS-CoV-2 RNA');
    expect(card.value.value, 'не виявлено');
  });
}

List<MappingObservation> _cards(List<Map<String, dynamic>> data) {
  final mapped = const A2AFhirMapper().map(
    data,
    provenance: const A2AProvenance(),
    subjectId: 'patient-1',
  );
  expect(mapped.issues, isEmpty);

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
  return result!.resources.whereType<MappingObservation>().toList();
}
