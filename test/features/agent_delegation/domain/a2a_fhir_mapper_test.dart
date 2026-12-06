import 'package:flutter_test/flutter_test.dart';
import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_fhir_mapper.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_condition.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_observation.dart';

const _mapper = A2AFhirMapper();
const _provenance = A2AProvenance();

const _observationJson = {
  'resourceType': 'Observation',
  'observationName': 'Hemoglobin',
  'value': '14.2',
  'unit': 'g/dL',
  'referenceRange': '13-17',
};

const _conditionJson = {
  'resourceType': 'Condition',
  'conditionName': 'Asthma',
};

A2AMappingResult _map(
  Object? data, {
  String subjectId = 'patient-1',
  String? encounterId = 'enc-1',
  A2AProvenance provenance = _provenance,
  String? text,
}) {
  return _mapper.map(
    data,
    text: text,
    provenance: provenance,
    subjectId: subjectId,
    encounterId: encounterId,
  );
}

void main() {
  group('mapping-schema JSON', () {
    test('maps a valid observation and binds provenance/patient/encounter', () {
      final result = _map(_observationJson);

      expect(result.issues, isEmpty);
      expect(result.resources, hasLength(1));

      final mapped = result.resources.single;
      expect(mapped.isValid, isTrue);
      expect(mapped.mappingResource, isA<MappingObservation>());
      expect(mapped.resource, isA<Observation>());
      expect(mapped.resource.id, isNotEmpty);
      expect(
        mapped.resource.sourceId,
        A2AProvenance.defaultSourceId,
      );
      expect(mapped.resource.subjectId, 'patient-1');
      expect(mapped.resource.encounterId, 'enc-1');

      final subject = mapped.resource.rawResource['subject'];
      final encounter = mapped.resource.rawResource['encounter'];
      expect(subject is Map, isTrue);
      expect(encounter is Map, isTrue);
      if (subject is Map) {
        expect(subject['reference'], 'Patient/patient-1');
      }
      if (encounter is Map) {
        expect(encounter['reference'], 'Encounter/enc-1');
      }
    });

    test('generates a UUID when id is missing', () {
      final mapped = _map(_conditionJson).resources.single;

      expect(mapped.resource.id, isNotEmpty);
      expect(
        mapped.resource.id,
        matches(
          RegExp(
            r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
            r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
          ),
        ),
      );
    });

    test('preserves an explicit id', () {
      final mapped = _map({
        'resourceType': 'Condition',
        'id': 'condition-fixed',
        'conditionName': 'Asthma',
      }).resources.single;

      expect(mapped.resource.id, 'condition-fixed');
    });

    test('rejects a mapping resource with only empty fields', () {
      final result = _map({
        'resourceType': 'Observation',
        'observationName': '   ',
      });

      expect(result.resources, isEmpty);
      expect(result.issues, hasLength(1));
      expect(result.issues.single.code, 'invalid_resource');
    });

    test('maps a resources wrapper and a top-level list', () {
      final wrapped = _map({
        'resources': [_conditionJson, _observationJson],
      });
      expect(wrapped.resources, hasLength(2));

      final list = _map([_conditionJson, _observationJson]);
      expect(list.resources, hasLength(2));
      expect(
        list.resources.first.mappingResource,
        isA<MappingCondition>(),
      );
    });

    test('uses provided text when structuredData is null', () {
      final result = _mapper.map(
        null,
        text: '```json\n{"resourceType":"Condition","conditionName":"Asthma"}\n```',
        provenance: _provenance,
        subjectId: 'patient-1',
      );

      expect(result.resources, hasLength(1));
      expect(
        result.resources.single.mappingResource,
        isA<MappingCondition>(),
      );
    });
  });

  group('raw FHIR JSON', () {
    const rawObservation = {
      'resourceType': 'Observation',
      'id': 'raw-observation-1',
      'status': 'final',
      'code': {'text': 'Hemoglobin'},
      'valueQuantity': {'value': 14.2, 'unit': 'g/dL'},
      'subject': {'reference': 'Patient/patient-1'},
    };

    test('maps a raw FHIR resource without a mapping detector', () {
      final result = _map(rawObservation);

      expect(result.issues, isEmpty);
      expect(result.resources, hasLength(1));

      final mapped = result.resources.single;
      expect(mapped.mappingResource, isNull);
      expect(mapped.resource, isA<Observation>());
      expect(mapped.resource.id, 'raw-observation-1');
      expect(
        mapped.resource.sourceId,
        A2AProvenance.defaultSourceId,
      );
      expect(mapped.resource.subjectId, 'patient-1');
      expect(mapped.resource.encounterId, 'enc-1');
    });

    test('injects a generated UUID into raw FHIR without an id', () {
      final raw = Map<String, dynamic>.from(rawObservation)..remove('id');
      final mapped = _map(raw).resources.single;

      expect(mapped.resource.id, isNotEmpty);
      expect(mapped.resource.rawResource['id'], mapped.resource.id);
    });

    test('rejects an empty raw FHIR resource', () {
      final result = _map({
        'resourceType': 'Observation',
        'id': 'empty',
        'status': 'final',
      });

      expect(result.resources, isEmpty);
      expect(result.issues.single.code, 'invalid_resource');
    });

    test('rejects an unsupported resource type', () {
      final result = _map({
        'resourceType': 'NotARealResource',
        'id': 'x',
        'data': 'value',
      });

      expect(result.resources, isEmpty);
      expect(result.issues.single.code, 'invalid_resource');
    });
  });

  test('reports a missing resourceType', () {
    final result = _map({'foo': 'bar'});

    expect(result.resources, isEmpty);
    expect(result.issues.single.code, 'missing_resource_type');
  });

  test('reports an empty structured payload', () {
    final result = _map(null);

    expect(result.resources, isEmpty);
    expect(result.issues.single.code, 'no_resources');
  });

  test('requires a non-empty subject id', () {
    expect(
      () => _map(_conditionJson, subjectId: '  '),
      throwsA(isA<A2AConfigurationError>()),
    );
  });

  test('rejects a wallet provenance source', () {
    expect(
      () => _map(
        _conditionJson,
        provenance: const A2AProvenance(
          sourceId: 'wallet-patient-1',
          platformType: 'wallet',
        ),
      ),
      throwsA(isA<A2AConfigurationError>()),
    );
  });
}
