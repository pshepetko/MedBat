import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/records/domain/entity/entity.dart';
import 'package:medbat/gen/assets.gen.dart';

class OverviewCard {
  final HomeRecordsCategory category;
  final String count;

  OverviewCard({
    required this.category,
    required this.count,
  });
}

enum HomeRecordsCategory {
  allergies(
    display: "Allergies",
    resourceTypes: [FhirType.AllergyIntolerance, FhirType.AdverseEvent],
  ),
  careTeam(
    display: "Care Team",
    resourceTypes: [
      FhirType.CareTeam,
      FhirType.Practitioner,
      FhirType.Patient,
      FhirType.RelatedPerson,
      FhirType.PractitionerRole,
    ],
  ),
  clinicalNotes(
    display: "Clinical Notes",
    resourceTypes: [FhirType.DocumentReference, FhirType.DiagnosticReport],
  ),
  files(
    display: "Files",
    resourceTypes: [FhirType.Binary, FhirType.DocumentReference],
  ),
  labResults(
    display: "Lab Results",
    resourceTypes: [FhirType.Observation, FhirType.Specimen],
  ),
  healthIssues(
    display: "Health Issues",
    resourceTypes: [FhirType.Condition, FhirType.Encounter],
  ),
  facilities(
    display: "Facilities",
    resourceTypes: [FhirType.Organization, FhirType.Location],
  ),
  healthGoals(
    display: "Health Goals",
    resourceTypes: [FhirType.Goal],
  ),
  immunizations(
    display: "Immunizations",
    resourceTypes: [FhirType.Immunization],
  ),
  medications(
    display: "Medications",
    resourceTypes: [
      FhirType.Medication,
      FhirType.MedicationRequest,
      FhirType.MedicationStatement,
      FhirType.MedicationAdministration,
      FhirType.MedicationDispense,
    ],
  ),
  demographics(
    display: "Demographics",
    resourceTypes: [FhirType.Patient],
  ),
  procedures(
    display: "Procedures",
    resourceTypes: [FhirType.Procedure, FhirType.ServiceRequest],
  ),
  healthInsurance(
    display: "Health Insurance",
    resourceTypes: [
      FhirType.Claim,
      FhirType.ExplanationOfBenefit,
      FhirType.Coverage
    ],
  );

  const HomeRecordsCategory(
      {required this.display, required this.resourceTypes});

  final String display;
  final List<FhirType> resourceTypes;

  String localizedDisplay(AppLocalizations l10n) {
    switch (this) {
      case HomeRecordsCategory.allergies:
        return l10n.allergies;
      case HomeRecordsCategory.careTeam:
        return l10n.careTeam;
      case HomeRecordsCategory.clinicalNotes:
        return l10n.clinicalNotes;
      case HomeRecordsCategory.files:
        return l10n.files;
      case HomeRecordsCategory.labResults:
        return l10n.labResults;
      case HomeRecordsCategory.healthIssues:
        return l10n.healthIssues;
      case HomeRecordsCategory.facilities:
        return l10n.facilities;
      case HomeRecordsCategory.healthGoals:
        return l10n.healthGoals;
      case HomeRecordsCategory.immunizations:
        return l10n.immunizations;
      case HomeRecordsCategory.medications:
        return l10n.medications;
      case HomeRecordsCategory.demographics:
        return l10n.demographics;
      case HomeRecordsCategory.procedures:
        return l10n.procedures;
      case HomeRecordsCategory.healthInsurance:
        return l10n.healthInsurance;
    }
  }

  SvgGenImage get icon {
    switch (this) {
      case HomeRecordsCategory.allergies:
        return Assets.icons.faceMask;
      case HomeRecordsCategory.medications:
        return Assets.icons.medication;
      case HomeRecordsCategory.healthIssues:
        return Assets.icons.stethoscope;
      case HomeRecordsCategory.immunizations:
        return Assets.icons.shield;
      case HomeRecordsCategory.labResults:
        return Assets.icons.lab;
      case HomeRecordsCategory.procedures:
        return Assets.icons.briefcaseProcedures;
      case HomeRecordsCategory.healthGoals:
        return Assets.icons.improveRelevance;
      case HomeRecordsCategory.careTeam:
        return Assets.icons.eventsTeam;
      case HomeRecordsCategory.clinicalNotes:
        return Assets.icons.catalogNotes;
      case HomeRecordsCategory.files:
        return Assets.icons.documentFile;
      case HomeRecordsCategory.facilities:
        return Assets.icons.hospital;
      case HomeRecordsCategory.demographics:
        return Assets.icons.identification;
      case HomeRecordsCategory.healthInsurance:
        return Assets.icons.hospital;
    }
  }
}
