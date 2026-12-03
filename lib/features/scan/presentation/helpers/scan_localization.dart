import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapped_property.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_resource.dart';
import 'package:medbat/features/scan/domain/entity/processing_session.dart';
import 'package:medbat/features/scan/domain/entity/text_field_descriptor.dart';

extension MappingResourceLocalization on MappingResource {
  String localizedLabel(AppLocalizations l10n) {
    switch (label) {
      case 'Allergy Intolerance':
        return l10n.allergyIntolerance;
      case 'Condition':
        return l10n.condition;
      case 'Diagnostic Report':
        return l10n.diagnosticReport;
      case 'Encounter':
        return l10n.encounter;
      case 'Medication Statement':
        return l10n.medicationStatement;
      case 'Observation':
        return l10n.observation;
      case 'Organization':
        return l10n.organization;
      case 'Patient':
        return l10n.patient;
      case 'Practitioner':
        return l10n.practitioner;
      case 'Procedure':
        return l10n.procedure;
      default:
        return label;
    }
  }
}

extension TextFieldDescriptorLocalization on TextFieldDescriptor {
  String localizedLabel(AppLocalizations l10n) {
    switch (label) {
      case 'First name':
        return l10n.givenName;
      case 'Family name':
        return l10n.familyName;
      case 'Date of birth':
        return l10n.dateOfBirth;
      case 'Gender':
        return l10n.gender;
      case 'Organization Name':
        return l10n.mappingOrganizationName;
      case 'Address':
        return l10n.address;
      case 'Phone':
        return l10n.phone;
      case 'Encounter Name':
        return l10n.encounterName;
      case 'Start Date':
        return l10n.mappingStartDate;
      case 'Condition Name':
        return l10n.mappingConditionName;
      case 'Onset Date':
        return l10n.mappingOnsetDate;
      case 'Clinical Status':
        return l10n.mappingClinicalStatus;
      case 'Medication Name':
        return l10n.mappingMedicationName;
      case 'Dosage':
        return l10n.mappingDosage;
      case 'Reason':
        return l10n.reason;
      case 'Observation name':
        return l10n.mappingObservationName;
      case 'Value':
        return l10n.mappingValue;
      case 'Unit':
        return l10n.mappingUnit;
      case 'Reference Range':
        return l10n.mappingReferenceRange;
      case 'Report Name':
        return l10n.mappingReportName;
      case 'Conclusion':
        return l10n.mappingConclusion;
      case 'Issued Date':
        return l10n.mappingIssuedDate;
      case 'Substance':
        return l10n.mappingSubstance;
      case 'Manifestation':
        return l10n.mappingManifestation;
      case 'Category':
        return l10n.category;
      case 'Practitioner Name':
        return l10n.mappingPractitionerName;
      case 'Specialty':
        return l10n.mappingSpecialty;
      case 'Identifier':
        return l10n.mappingIdentifier;
      case 'Procedure Name':
        return l10n.mappingProcedureName;
      case 'Performed Date':
        return l10n.mappingPerformedDate;
      default:
        return label;
    }
  }
}

extension ConfidenceLevelLocalization on ConfidenceLevel {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case ConfidenceLevel.high:
        return '';
      case ConfidenceLevel.medium:
        return l10n.mediumConfidence;
      case ConfidenceLevel.low:
        return l10n.lowConfidence;
    }
  }
}

extension ProcessingStatusLocalization on ProcessingStatus {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case ProcessingStatus.pending:
        return l10n.statusPending;
      case ProcessingStatus.processingPatient:
        return l10n.statusProcessingPatient;
      case ProcessingStatus.patientExtracted:
        return l10n.statusPatientExtracted;
      case ProcessingStatus.processing:
        return l10n.processing;
      case ProcessingStatus.draft:
        return l10n.statusDraft;
      case ProcessingStatus.cancelled:
        return l10n.statusCancelled;
    }
  }
}
