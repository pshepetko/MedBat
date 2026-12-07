import 'package:medbat/core/a2a/a2a_delegation_error.dart';
import 'package:medbat/core/a2a/a2a_delegation_state.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/core/utils/date_format_utils.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_data_source.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegation_settings_repository.dart';
import 'package:medbat/features/agent_delegation/data/a2a_delegator_factory.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_delegation_settings.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_provenance.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_review_repository.dart';
import 'package:medbat/features/agent_delegation/domain/a2a_staged_result.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/features/records/domain/utils/fhir_field_extractor.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapped_property.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:uuid/uuid.dart';

/// Delegates patient-profile formation to an external A2A agent.
///
/// The document recognition itself stays on the existing Web/native path; this
/// service only asks the configured agent to structure the already recognised
/// profile text into a FHIR R4 `Patient` and maps the result back to
/// [MappingPatient]. When delegation is disabled, not configured, fails or
/// times out, it returns `null` so the caller keeps the existing parser output.
///
/// Nothing PHI-related is logged: only `[ScanA2A]` diagnostics with counts,
/// booleans and error runtime types are emitted.
class PatientA2AExtractionService {
  const PatientA2AExtractionService();

  static const String _instruction =
      'Витягни демографічні дані пацієнта у структурований JSON із масивом '
      'resources у форматі FHIR R4, що містить ресурс Patient (name, birthDate, '
      'gender, identifier). Не додавай коментарів.';

  static const Uuid _uuid = Uuid();

  /// Returns the mapped patient profile, or `null` when A2A cannot be used.
  ///
  /// [onDelegationStarting] is invoked only when delegation is actually about
  /// to be sent to the agent, so the caller can show progress without a spinner
  /// flicker on the disabled/fallback path.
  Future<MappingPatient?> extractPatientProfile({
    required String documentText,
    void Function()? onDelegationStarting,
  }) async {
    final text = documentText.trim();
    if (text.isEmpty) return null;

    if (!getIt.isRegistered<A2ADelegationSettingsRepository>() ||
        !getIt.isRegistered<A2ADelegatorFactory>() ||
        !getIt.isRegistered<A2AReviewRepository>()) {
      logger.d('[ScanA2A] patient dialog: A2A services are not registered');
      return null;
    }

    final A2ADelegationSettings settings;
    try {
      settings = await getIt<A2ADelegationSettingsRepository>().load();
    } catch (error) {
      logger.w(
        '[ScanA2A] patient dialog: settings load failed '
        '(${error.runtimeType})',
      );
      return null;
    }

    if (!settings.canDelegate || settings.validateForDelegation() != null) {
      logger.d('[ScanA2A] patient dialog: delegation disabled or invalid');
      return null;
    }

    try {
      final delegator = getIt<A2ADelegatorFactory>().create(
        configuration: settings.toAgentConfiguration(),
        polling: getIt<A2APollingPolicy>(),
      );
      onDelegationStarting?.call();
      final result = await delegator
          .delegate(prompt: '$_instruction\n\n$text')
          .timeout(settings.timeout);

      final succeeded = result.state == A2ADelegationState.completed ||
          result.state == A2ADelegationState.unknown;
      if (!succeeded) {
        logger.w(
          '[ScanA2A] patient dialog: non-terminal state ${result.state.name}',
        );
        return null;
      }

      final staged = getIt<A2AReviewRepository>().stage(
        structuredData: result.structuredData,
        text: result.text,
        provenance: const A2AProvenance(),
        subjectId: _uuid.v4(),
      );
      logger.d(
        '[ScanA2A] patient dialog staged: '
        'resources=${staged.resources.length}, issues=${staged.issues.length}',
      );

      final patient = _patientFromStaged(staged);
      if (patient == null) {
        logger.w('[ScanA2A] patient dialog: no Patient resource in response');
        return null;
      }
      return patient;
    } on A2ADelegationError catch (error) {
      logger.w(
        '[ScanA2A] patient dialog: delegation error (${error.runtimeType})',
      );
      return null;
    } catch (error) {
      logger.w(
        '[ScanA2A] patient dialog: delegation failed (${error.runtimeType})',
      );
      return null;
    }
  }

  MappingPatient? _patientFromStaged(A2AStagedResult staged) {
    for (final mapped in staged.resources) {
      final mapping = mapped.mappingResource;
      if (mapping is MappingPatient) return mapping;
    }

    for (final mapped in staged.resources) {
      final resource = mapped.resource;
      if (resource is Patient) {
        final birthDate = FhirFieldExtractor.extractPatientBirthDate(resource);
        return MappingPatient(
          familyName: MappedProperty(
            value: FhirFieldExtractor.extractPatientFamily(resource),
            confidenceLevel: 1,
          ),
          givenName: MappedProperty(
            value: FhirFieldExtractor.extractPatientGiven(resource),
            confidenceLevel: 1,
          ),
          dateOfBirth: MappedProperty(
            value: birthDate == null ? '' : DateFormatUtils.isoCompact(birthDate),
            confidenceLevel: birthDate == null ? 0 : 1,
          ),
          gender: MappedProperty(
            value: FhirFieldExtractor.extractPatientGender(resource),
            confidenceLevel: 1,
          ),
          patientIdentifier: MappedProperty(
            value: FhirFieldExtractor.extractPatientIdentifierValue(resource),
            confidenceLevel: 1,
          ),
          identifierLabel:
              FhirFieldExtractor.extractPatientIdentifierLabel(resource),
        );
      }
    }

    return null;
  }
}
