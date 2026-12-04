import 'dart:convert';

import 'package:medbat/core/data/local/app_database.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/home/domain/entities/overview_card.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/features/records/domain/utils/resource_field_mapper.dart';
import 'package:medbat/features/records/presentation/models/record_info_line.dart';
import 'package:medbat/features/sync/data/dto/fhir_resource_dto.dart';
import 'package:medbat/gen/assets.gen.dart';

abstract class IFhirResource {
  String get id;
  String get sourceId;
  FhirType get fhirType;
  String get resourceId;
  String get title;
  DateTime? get date;
  Map<String, dynamic> get rawResource;
  String get encounterId;
  String get subjectId;

  factory IFhirResource.fromLocalDto(FhirResourceLocalDto dto) {
    switch (dto.resourceType) {
      case 'Patient':
        return Patient.fromLocalData(dto);
      case 'Observation':
        return Observation.fromLocalData(dto);
      case 'Encounter':
        return Encounter.fromLocalData(dto);
      case 'Condition':
        return Condition.fromLocalData(dto);
      case 'AllergyIntolerance':
        return AllergyIntolerance.fromLocalData(dto);
      case 'Medication':
        return Medication.fromLocalData(dto);
      case 'MedicationRequest':
        return MedicationRequest.fromLocalData(dto);
      case 'MedicationStatement':
        return MedicationStatement.fromLocalData(dto);
      case 'MedicationAdministration':
        return MedicationAdministration.fromLocalData(dto);
      case 'MedicationDispense':
        return MedicationDispense.fromLocalData(dto);
      case 'Procedure':
        return Procedure.fromLocalData(dto);
      case 'DiagnosticReport':
        return DiagnosticReport.fromLocalData(dto);
      case 'DocumentReference':
        return DocumentReference.fromLocalData(dto);
      case 'Immunization':
        return Immunization.fromLocalData(dto);
      case 'CareTeam':
        return CareTeam.fromLocalData(dto);
      case 'Goal':
        return Goal.fromLocalData(dto);
      case 'Location':
        return Location.fromLocalData(dto);
      case 'Organization':
        return Organization.fromLocalData(dto);
      case 'Practitioner':
        return Practitioner.fromLocalData(dto);
      case 'PractitionerRole':
        return PractitionerRole.fromLocalData(dto);
      case 'RelatedPerson':
        return RelatedPerson.fromLocalData(dto);
      case 'ServiceRequest':
        return ServiceRequest.fromLocalData(dto);
      case 'Specimen':
        return Specimen.fromLocalData(dto);
      case 'Binary':
        return Binary.fromLocalData(dto);
      case 'Media':
        return Media.fromLocalData(dto);
      case 'AdverseEvent':
        return AdverseEvent.fromLocalData(dto);
      case 'Claim':
        return Claim.fromLocalData(dto);
      case 'ExplanationOfBenefit':
        return ExplanationOfBenefit.fromLocalData(dto);
      case 'Coverage':
        return Coverage.fromLocalData(dto);
      default:
        return GeneralResource(
          id: dto.id,
          sourceId: dto.sourceId ?? '',
          resourceId: dto.resourceId ?? '',
          title: dto.title ?? '',
          date: dto.date,
          rawResource: jsonDecode(dto.resourceRaw),
        );
    }
  }

  FhirResourceDto toDto();

  String get displayTitle;
  List<RecordInfoLine> get additionalInfo;
  List<String?> get resourceReferences;
  String get statusDisplay;
}

/// Adds a localization-aware view over [IFhirResource.additionalInfo].
///
/// The underlying FHIR values are left untouched; only known English labels,
/// section titles and derived status values are translated.
extension FhirResourceLocalization on IFhirResource {
  String localizedDisplayTitle(AppLocalizations l10n) {
    final resource = this;
    if (resource is Observation) {
      final localizedTitle = resource.localizedLoincTitle(l10n);
      if (localizedTitle != null) return localizedTitle;
    }
    if (fhirType == FhirType.GeneralResource) {
      return l10n.generalResource;
    }
    return displayTitle;
  }

  List<RecordInfoLine> localizedAdditionalInfo(AppLocalizations l10n) {
    final resource = this;
    if (resource is Patient) {
      return resource.localizedAdditionalInfo(l10n);
    }
    return ResourceFieldMapper.localizeInfoLines(resource.additionalInfo, l10n);
  }

  String localizedStatusDisplay(AppLocalizations l10n) =>
      ResourceFieldMapper.localizeStatusDisplay(statusDisplay, l10n);
}

enum FhirType {
  AdverseEvent("Adverse Event"),
  AllergyIntolerance("Allergy"),
  Binary("Binary"),
  CareTeam("Care Team"),
  Claim("Claim"),
  Condition("Condition"),
  Coverage("Coverage"),
  DiagnosticReport("Diagnostic Report"),
  DocumentReference("Document"),
  Encounter("Encounter"),
  ExplanationOfBenefit("Explanation of Benefit"),
  Goal("Goal"),
  Immunization("Immunization"),
  Location("Location"),
  Media("Media"),
  Medication("Medication"),
  MedicationAdministration("Medication Administration"),
  MedicationDispense("Medication Dispense"),
  MedicationRequest("Medication Request"),
  MedicationStatement("MedicationStatement"),
  Observation("Observation"),
  Organization("Organization"),
  Patient("Patient"),
  Practitioner("Practitioner"),
  PractitionerRole("Practitioner Role"),
  Procedure("Procedure"),
  RelatedPerson("Related Person"),
  ServiceRequest("Service Request"),
  Specimen("Specimen"),
  GeneralResource("Resource");

  const FhirType(this.display);

  final String display;

  String localizedDisplay(AppLocalizations l10n) {
    switch (this) {
      case FhirType.AdverseEvent:
        return l10n.adverseEvent;
      case FhirType.AllergyIntolerance:
        return l10n.allergyIntolerance;
      case FhirType.Binary:
        return l10n.binary;
      case FhirType.CareTeam:
        return l10n.careTeam;
      case FhirType.Claim:
        return l10n.claim;
      case FhirType.Condition:
        return l10n.condition;
      case FhirType.Coverage:
        return l10n.coverage;
      case FhirType.DiagnosticReport:
        return l10n.diagnosticReport;
      case FhirType.DocumentReference:
        return l10n.documentReference;
      case FhirType.Encounter:
        return l10n.encounter;
      case FhirType.ExplanationOfBenefit:
        return l10n.explanationOfBenefit;
      case FhirType.Goal:
        return l10n.goal;
      case FhirType.Immunization:
        return l10n.immunization;
      case FhirType.Location:
        return l10n.location;
      case FhirType.Media:
        return l10n.media;
      case FhirType.Medication:
        return l10n.medication;
      case FhirType.MedicationAdministration:
        return l10n.medicationAdministration;
      case FhirType.MedicationDispense:
        return l10n.medicationDispense;
      case FhirType.MedicationRequest:
        return l10n.medicationRequest;
      case FhirType.MedicationStatement:
        return l10n.medicationStatement;
      case FhirType.Observation:
        return l10n.observation;
      case FhirType.Organization:
        return l10n.organization;
      case FhirType.Patient:
        return l10n.patient;
      case FhirType.Practitioner:
        return l10n.practitioner;
      case FhirType.PractitionerRole:
        return l10n.practitionerRole;
      case FhirType.Procedure:
        return l10n.procedure;
      case FhirType.RelatedPerson:
        return l10n.relatedPerson;
      case FhirType.ServiceRequest:
        return l10n.serviceRequest;
      case FhirType.Specimen:
        return l10n.specimen;
      case FhirType.GeneralResource:
        return l10n.generalResource;
    }
  }

  SvgGenImage get icon {
    if (this == FhirType.GeneralResource) return Assets.icons.stethoscope;

    return HomeRecordsCategory.values
        .firstWhere((category) => category.resourceTypes.contains(this))
        .icon;
  }
}

extension FhirResourceListExtension on List<IFhirResource> {
  Map<FhirType, int> countByType() {
    final counts = <FhirType, int>{};
    for (final resource in this) {
      counts[resource.fhirType] = (counts[resource.fhirType] ?? 0) + 1;
    }
    return counts;
  }
}
