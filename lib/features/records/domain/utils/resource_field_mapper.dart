import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/records/presentation/models/record_info_line.dart';
import 'package:medbat/gen/assets.gen.dart';

/// Utility class for mapping FHIR resource fields to icons and creating RecordInfoLine objects.
/// Provides consistent icon usage and field formatting across all resource types.
class ResourceFieldMapper {
  ResourceFieldMapper._();

  // ============================================
  // Icon Getters for Common Field Types
  // ============================================

  /// Status/general information icon
  static SvgGenImage get statusIcon => Assets.icons.information;

  /// Date/calendar icon
  static SvgGenImage get dateIcon => Assets.icons.calendar;

  /// Time/clock icon
  static SvgGenImage get timeIcon => Assets.icons.timeClock;

  /// User/practitioner icon
  static SvgGenImage get userIcon => Assets.icons.user;

  /// Organization/hospital icon
  static SvgGenImage get organizationIcon => Assets.icons.hospital;

  /// Location icon (using hospital as fallback)
  static SvgGenImage get locationIcon => Assets.icons.hospital;

  /// Medication icon
  static SvgGenImage get medicationIcon => Assets.icons.medication;

  /// Notes/annotation icon
  static SvgGenImage get notesIcon => Assets.icons.catalogNotes;

  /// Procedure icon
  static SvgGenImage get procedureIcon => Assets.icons.briefcaseProcedures;

  /// Lab/test result icon
  static SvgGenImage get labIcon => Assets.icons.lab;

  /// Document icon
  static SvgGenImage get documentIcon => Assets.icons.document;

  /// Value/measurement icon
  static SvgGenImage get valueIcon => Assets.icons.drop;

  /// Category/classification icon
  static SvgGenImage get categoryIcon => Assets.icons.filter;

  /// Warning/alert icon
  static SvgGenImage get warningIcon => Assets.icons.warning;

  /// Shield/security icon
  static SvgGenImage get shieldIcon => Assets.icons.shield;

  /// Immunization/vaccine icon
  static SvgGenImage get immunizationIcon => Assets.icons.faceMask;

  /// Activity icon
  static SvgGenImage get activityIcon => Assets.icons.activity;

  /// Body site icon
  static SvgGenImage get bodySiteIcon => Assets.icons.stethoscope;

  /// Team/care team icon
  static SvgGenImage get teamIcon => Assets.icons.eventsTeam;

  /// Identification icon
  static SvgGenImage get identificationIcon => Assets.icons.identification;

  /// Timeline icon
  static SvgGenImage get timelineIcon => Assets.icons.timeline;

  /// Image/media icon
  static SvgGenImage get imageIcon => Assets.icons.image;

  /// Attachment icon
  static SvgGenImage get attachmentIcon => Assets.icons.attachment;

  // ============================================
  // Factory Methods for RecordInfoLine
  // ============================================

  /// Creates a status info line
  static RecordInfoLine? createStatusLine(String? status, {String? prefix}) {
    if (status == null || status.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $status' : status;
    return RecordInfoLine(icon: statusIcon, info: displayText);
  }

  /// Creates a date info line
  static RecordInfoLine? createDateLine(String? date, {String? prefix}) {
    if (date == null || date.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $date' : date;
    return RecordInfoLine(icon: dateIcon, info: displayText);
  }

  /// Creates a time info line
  static RecordInfoLine? createTimeLine(String? time, {String? prefix}) {
    if (time == null || time.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $time' : time;
    return RecordInfoLine(icon: timeIcon, info: displayText);
  }

  /// Creates a user/practitioner info line
  static RecordInfoLine? createUserLine(String? user, {String? prefix}) {
    if (user == null || user.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $user' : user;
    return RecordInfoLine(icon: userIcon, info: displayText);
  }

  /// Creates an organization info line
  static RecordInfoLine? createOrganizationLine(
    String? organization, {
    String? prefix,
  }) {
    if (organization == null || organization.isEmpty) return null;
    final displayText = prefix != null
        ? '$prefix: $organization'
        : organization;
    return RecordInfoLine(icon: organizationIcon, info: displayText);
  }

  /// Creates a location info line
  static RecordInfoLine? createLocationLine(
    String? location, {
    String? prefix,
  }) {
    if (location == null || location.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $location' : location;
    return RecordInfoLine(icon: locationIcon, info: displayText);
  }

  /// Creates a medication info line
  static RecordInfoLine? createMedicationLine(
    String? medication, {
    String? prefix,
  }) {
    if (medication == null || medication.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $medication' : medication;
    return RecordInfoLine(icon: medicationIcon, info: displayText);
  }

  /// Creates a notes/annotation info line
  static RecordInfoLine? createNotesLine(String? notes, {String? prefix}) {
    if (notes == null || notes.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $notes' : notes;
    return RecordInfoLine(icon: notesIcon, info: displayText);
  }

  /// Creates a procedure info line
  static RecordInfoLine? createProcedureLine(
    String? procedure, {
    String? prefix,
  }) {
    if (procedure == null || procedure.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $procedure' : procedure;
    return RecordInfoLine(icon: procedureIcon, info: displayText);
  }

  /// Creates a lab/result info line
  static RecordInfoLine? createLabLine(String? labResult, {String? prefix}) {
    if (labResult == null || labResult.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $labResult' : labResult;
    return RecordInfoLine(icon: labIcon, info: displayText);
  }

  /// Creates a value/measurement info line
  static RecordInfoLine? createValueLine(String? value, {String? prefix}) {
    if (value == null || value.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $value' : value;
    return RecordInfoLine(icon: valueIcon, info: displayText);
  }

  /// Creates a category info line
  static RecordInfoLine? createCategoryLine(
    String? category, {
    String? prefix,
  }) {
    if (category == null || category.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $category' : category;
    return RecordInfoLine(icon: categoryIcon, info: displayText);
  }

  /// Creates a warning/severity info line
  static RecordInfoLine? createWarningLine(String? warning, {String? prefix}) {
    if (warning == null || warning.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $warning' : warning;
    return RecordInfoLine(icon: warningIcon, info: displayText);
  }

  /// Creates a body site info line
  static RecordInfoLine? createBodySiteLine(
    String? bodySite, {
    String? prefix,
  }) {
    if (bodySite == null || bodySite.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $bodySite' : bodySite;
    return RecordInfoLine(icon: bodySiteIcon, info: displayText);
  }

  /// Creates a team/care team info line
  static RecordInfoLine? createTeamLine(String? team, {String? prefix}) {
    if (team == null || team.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $team' : team;
    return RecordInfoLine(icon: teamIcon, info: displayText);
  }

  /// Creates an immunization info line
  static RecordInfoLine? createImmunizationLine(
    String? immunization, {
    String? prefix,
  }) {
    if (immunization == null || immunization.isEmpty) return null;
    final displayText = prefix != null
        ? '$prefix: $immunization'
        : immunization;
    return RecordInfoLine(icon: immunizationIcon, info: displayText);
  }

  /// Creates a document info line
  static RecordInfoLine? createDocumentLine(
    String? document, {
    String? prefix,
  }) {
    if (document == null || document.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $document' : document;
    return RecordInfoLine(icon: documentIcon, info: displayText);
  }

  /// Creates an identification info line
  static RecordInfoLine? createIdentificationLine(
    String? identification, {
    String? prefix,
  }) {
    if (identification == null || identification.isEmpty) return null;
    final displayText = prefix != null
        ? '$prefix: $identification'
        : identification;
    return RecordInfoLine(icon: identificationIcon, info: displayText);
  }

  /// Creates a timeline/period info line
  static RecordInfoLine? createTimelineLine(
    String? timeline, {
    String? prefix,
  }) {
    if (timeline == null || timeline.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $timeline' : timeline;
    return RecordInfoLine(icon: timelineIcon, info: displayText);
  }

  /// Creates an activity info line
  static RecordInfoLine? createActivityLine(
    String? activity, {
    String? prefix,
  }) {
    if (activity == null || activity.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $activity' : activity;
    return RecordInfoLine(icon: activityIcon, info: displayText);
  }

  /// Creates an image/media info line
  static RecordInfoLine? createImageLine(String? image, {String? prefix}) {
    if (image == null || image.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $image' : image;
    return RecordInfoLine(icon: imageIcon, info: displayText);
  }

  /// Creates an attachment info line
  static RecordInfoLine? createAttachmentLine(
    String? attachment, {
    String? prefix,
  }) {
    if (attachment == null || attachment.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $attachment' : attachment;
    return RecordInfoLine(icon: attachmentIcon, info: displayText);
  }

  /// Creates a custom info line with a specified icon
  static RecordInfoLine? createCustomLine(
    SvgGenImage icon,
    String? value, {
    String? prefix,
  }) {
    if (value == null || value.isEmpty) return null;
    final displayText = prefix != null ? '$prefix: $value' : value;
    return RecordInfoLine(icon: icon, info: displayText);
  }

  // ============================================
  // Helper to add non-null lines to a list
  // ============================================

  /// Adds a line to the list if it's not null
  static void addIfNotNull(List<RecordInfoLine> list, RecordInfoLine? line) {
    if (line != null) {
      list.add(line);
    }
  }

  /// Creates a section header line (bold text with spacing)
  static RecordInfoLine createSectionHeader(String sectionTitle) {
    return RecordInfoLine(
      icon: Assets.icons.timeline,
      info: sectionTitle,
      isSection: true,
    );
  }

  // ============================================
  // Localization of already built info lines
  // ============================================

  /// Localizes known English labels, section titles and derived status values
  /// in [lines] without touching the underlying FHIR/DB values stored after
  /// the `:` separator.
  static List<RecordInfoLine> localizeInfoLines(
    List<RecordInfoLine> lines,
    AppLocalizations l10n,
  ) {
    return lines
        .map((line) {
          if (line.isSection) {
            final localized = _localizedSection(line.info, l10n);
            if (localized == null) return line;
            return RecordInfoLine(
              icon: line.icon,
              info: localized,
              isSection: true,
            );
          }

          final separatorIndex = line.info.indexOf(': ');
          if (separatorIndex > 0) {
            final label = line.info.substring(0, separatorIndex);
            final value = line.info.substring(separatorIndex + 2);
            final localizedLabel = _localizedFieldLabel(label, l10n) ?? label;
            final localizedValue = _localizedValue(value, l10n) ?? value;
            if (localizedLabel == label && localizedValue == value) return line;
            return RecordInfoLine(
              icon: line.icon,
              info: '$localizedLabel: $localizedValue',
            );
          }

          final localizedValue = _localizedValue(line.info, l10n);
          if (localizedValue == null) return line;
          return RecordInfoLine(icon: line.icon, info: localizedValue);
        })
        .toList(growable: false);
  }

  static String? _localizedSection(String section, AppLocalizations l10n) {
    switch (section) {
      case 'Basic Information':
        return l10n.basicInformation;
      case 'Contact Information':
        return l10n.contactInformation;
      case 'Additional Information':
        return l10n.additionalInformation;
      case "Allergy Details":
        return l10n.sectionAllergyDetails;
      case "Collection Information":
        return l10n.sectionCollectionInformation;
      case "Coverage Details":
        return l10n.sectionCoverageDetails;
      case "Document Details":
        return l10n.sectionDocumentDetails;
      case "Facility Details":
        return l10n.sectionFacilityDetails;
      case "Goal Details":
        return l10n.sectionGoalDetails;
      case "How to Take":
        return l10n.sectionHowToTake;
      case "Location & Provider":
        return l10n.sectionLocationAndProvider;
      case "Medication Details":
        return l10n.sectionMedicationDetails;
      case "Organization Details":
        return l10n.sectionOrganizationDetails;
      case "Procedure Details":
        return l10n.sectionProcedureDetails;
      case "Processing & Storage":
        return l10n.sectionProcessingAndStorage;
      case "Professional Information":
        return l10n.sectionProfessionalInformation;
      case "Result":
        return l10n.sectionResult;
      case "Specimen Details":
        return l10n.sectionSpecimenDetails;
      case "Vaccination Details":
        return l10n.sectionVaccinationDetails;
      case "Visit Details":
        return l10n.sectionVisitDetails;
      default:
        return null;
    }
  }

  static String? _localizedFieldLabel(String label, AppLocalizations l10n) {
    final leadingSpaces = label.length - label.trimLeft().length;
    final localized = _localizedFieldLabelText(label.trim(), l10n);
    if (localized == null) return null;
    return leadingSpaces == 0 ? localized : '${' ' * leadingSpaces}$localized';
  }

  static String? _localizedFieldLabelText(String label, AppLocalizations l10n) {
    final processingMatch = RegExp(r'^Processing (\d+)$').firstMatch(label);
    if (processingMatch != null) {
      final index = int.tryParse(processingMatch.group(1)!);
      if (index != null) return l10n.fieldProcessing(index);
    }

    switch (label) {
      case "Accession Number":
        return l10n.fieldAccessionNumber;
      case "Achievement Status":
        return l10n.fieldAchievementStatus;
      case "Actuality":
        return l10n.fieldActuality;
      case "Address":
        return l10n.address;
      case "Addresses":
        return l10n.fieldAddresses;
      case "Administered By":
        return l10n.fieldAdministeredBy;
      case "Admission Source":
        return l10n.fieldAdmissionSource;
      case "Also Known As":
        return l10n.fieldAlsoKnownAs;
      case "Asserter":
        return l10n.fieldAsserter;
      case "Attachment Title":
        return l10n.fieldAttachmentTitle;
      case "Authenticated By":
        return l10n.fieldAuthenticatedBy;
      case "Author":
        return l10n.fieldAuthor;
      case "Availability Exceptions":
        return l10n.fieldAvailabilityExceptions;
      case "Availability Notes":
        return l10n.fieldAvailabilityNotes;
      case "Based On":
        return l10n.fieldBasedOn;
      case "Beneficiary":
        return l10n.fieldBeneficiary;
      case "Billable Period":
        return l10n.fieldBillablePeriod;
      case "Birth Date":
        return l10n.birthDate;
      case "Body Site":
        return l10n.fieldBodySite;
      case "Care Team":
        return l10n.careTeam;
      case "Category":
        return l10n.category;
      case "Clinical Notes":
        return l10n.clinicalNotes;
      case "Clinical Status":
        return l10n.mappingClinicalStatus;
      case "Collected By":
        return l10n.fieldCollectedBy;
      case "Collection Date":
        return l10n.fieldCollectionDate;
      case "Collection Duration":
        return l10n.fieldCollectionDuration;
      case "Collection Method":
        return l10n.fieldCollectionMethod;
      case "Collection Period":
        return l10n.fieldCollectionPeriod;
      case "Complication Details":
        return l10n.fieldComplicationDetails;
      case "Complications":
        return l10n.fieldComplications;
      case "Conclusion":
        return l10n.mappingConclusion;
      case "Conclusion Code":
        return l10n.fieldConclusionCode;
      case "Condition":
        return l10n.condition;
      case "Contact Email":
        return l10n.fieldContactEmail;
      case "Contact Person":
        return l10n.fieldContactPerson;
      case "Contact Phone":
        return l10n.fieldContactPhone;
      case "Container Additive":
        return l10n.fieldContainerAdditive;
      case "Container Capacity":
        return l10n.fieldContainerCapacity;
      case "Container Type":
        return l10n.fieldContainerType;
      case "Containers":
        return l10n.fieldContainers;
      case "Content Type":
        return l10n.fieldContentType;
      case "Context":
        return l10n.fieldContext;
      case "Contract":
        return l10n.fieldContract;
      case "Cost Sharing":
        return l10n.fieldCostSharing;
      case "Course of Therapy":
        return l10n.fieldCourseOfTherapy;
      case "Coverage":
        return l10n.coverage;
      case "Coverage Class":
        return l10n.fieldCoverageClass;
      case "Created":
        return l10n.fieldCreated;
      case "Criticality":
        return l10n.fieldCriticality;
      case "Custodian":
        return l10n.fieldCustodian;
      case "Data Absent Reason":
        return l10n.fieldDataAbsentReason;
      case "Date Given":
        return l10n.fieldDateGiven;
      case "Date Performed":
        return l10n.fieldDatePerformed;
      case "Days Supply":
        return l10n.fieldDaysSupply;
      case "Dependent":
        return l10n.fieldDependent;
      case "Derived From":
        return l10n.fieldDerivedFrom;
      case "Description":
        return l10n.fieldDescription;
      case "Detected":
        return l10n.fieldDetected;
      case "Device":
        return l10n.fieldDevice;
      case "Diagnoses":
        return l10n.fieldDiagnoses;
      case "Diet Preference":
        return l10n.fieldDietPreference;
      case "Dimensions":
        return l10n.fieldDimensions;
      case "Discharge Disposition":
        return l10n.fieldDischargeDisposition;
      case "Discharge To":
        return l10n.fieldDischargeTo;
      case "Disposition":
        return l10n.fieldDisposition;
      case "Document ID":
        return l10n.fieldDocumentID;
      case "Document Status":
        return l10n.fieldDocumentStatus;
      case "Dosage":
        return l10n.mappingDosage;
      case "Dose":
        return l10n.fieldDose;
      case "Dose Quantity":
        return l10n.fieldDoseQuantity;
      case "Duration":
        return l10n.fieldDuration;
      case "Education Provided":
        return l10n.fieldEducationProvided;
      case "Effective":
        return l10n.fieldEffective;
      case "Effective Dates":
        return l10n.fieldEffectiveDates;
      case "Email":
        return l10n.email;
      case "Emergency":
        return l10n.fieldEmergency;
      case "Encounter Type":
        return l10n.fieldEncounterType;
      case "Endpoints":
        return l10n.fieldEndpoints;
      case "Episode of Care":
        return l10n.fieldEpisodeOfCare;
      case "Expiration":
        return l10n.fieldExpiration;
      case "Expiration Date":
        return l10n.fieldExpirationDate;
      case "Facility":
        return l10n.fieldFacility;
      case "Facility Type":
        return l10n.fieldFacilityType;
      case "Fasting Status":
        return l10n.fieldFastingStatus;
      case "Fax":
        return l10n.fax;
      case "Focal Device":
        return l10n.fieldFocalDevice;
      case "Follow-up":
        return l10n.fieldFollowUp;
      case "Form":
        return l10n.fieldForm;
      case "Format":
        return l10n.fieldFormat;
      case "Funding Source":
        return l10n.fieldFundingSource;
      case "Gender":
        return l10n.gender;
      case "Goal":
        return l10n.goal;
      case "GPS Coordinates":
        return l10n.fieldGPSCoordinates;
      case "Group Number":
        return l10n.fieldGroupNumber;
      case "Handed Over":
        return l10n.fieldHandedOver;
      case "Healthcare Facility":
        return l10n.fieldHealthcareFacility;
      case "Healthcare Service":
        return l10n.fieldHealthcareService;
      case "Hours":
        return l10n.shareHoursLabel;
      case "Information Source":
        return l10n.fieldInformationSource;
      case "Ingredients":
        return l10n.fieldIngredients;
      case "Instructions":
        return l10n.fieldInstructions;
      case "Insurance Company":
        return l10n.fieldInsuranceCompany;
      case "Insurer":
        return l10n.fieldInsurer;
      case "Intent":
        return l10n.fieldIntent;
      case "Interpreter":
        return l10n.fieldInterpreter;
      case "Items Used":
        return l10n.fieldItemsUsed;
      case "Language":
        return l10n.language;
      case "Languages":
        return l10n.languages;
      case "Last Occurrence":
        return l10n.fieldLastOccurrence;
      case "Lifecycle Status":
        return l10n.fieldLifecycleStatus;
      case "Location":
        return l10n.location;
      case "Lot Number":
        return l10n.fieldLotNumber;
      case "Managing Organization":
        return l10n.managingOrganization;
      case "Manufacturer":
        return l10n.fieldManufacturer;
      case "Media":
        return l10n.media;
      case "Medication":
        return l10n.medication;
      case "Member ID":
        return l10n.fieldMemberID;
      case "Members":
        return l10n.members;
      case "Method":
        return l10n.fieldMethod;
      case "Modality":
        return l10n.fieldModality;
      case "Mode":
        return l10n.fieldMode;
      case "Network":
        return l10n.fieldNetwork;
      case "Next Dose":
        return l10n.fieldNextDose;
      case "Notes":
        return l10n.notes;
      case "Occurrence":
        return l10n.fieldOccurrence;
      case "Onset":
        return l10n.fieldOnset;
      case "Operational Status":
        return l10n.fieldOperationalStatus;
      case "Operator":
        return l10n.fieldOperator;
      case "Order":
        return l10n.fieldOrder;
      case "Ordered By":
        return l10n.fieldOrderedBy;
      case "Organization":
        return l10n.organization;
      case "Outcome":
        return l10n.fieldOutcome;
      case "Outcome Measurements":
        return l10n.fieldOutcomeMeasurements;
      case "Panel Components":
        return l10n.fieldPanelComponents;
      case "Parent Specimen":
        return l10n.fieldParentSpecimen;
      case "Part Of":
        return l10n.fieldPartOf;
      case "Patient":
        return l10n.patient;
      case "Performed By":
        return l10n.fieldPerformedBy;
      case "Performer":
        return l10n.fieldPerformer;
      case "Performer Type":
        return l10n.fieldPerformerType;
      case "Period":
        return l10n.period;
      case "Phone":
        return l10n.phone;
      case "Physical Type":
        return l10n.fieldPhysicalType;
      case "Plan Name":
        return l10n.fieldPlanName;
      case "Plan Type":
        return l10n.fieldPlanType;
      case "Policy Holder":
        return l10n.fieldPolicyHolder;
      case "Practice Setting":
        return l10n.fieldPracticeSetting;
      case "Practitioner":
        return l10n.practitioner;
      case "Prepared":
        return l10n.fieldPrepared;
      case "Prescribed":
        return l10n.fieldPrescribed;
      case "Prescribed By":
        return l10n.fieldPrescribedBy;
      case "Primary Source":
        return l10n.fieldPrimarySource;
      case "Priority":
        return l10n.fieldPriority;
      case "Procedure Code":
        return l10n.fieldProcedureCode;
      case "Program Eligibility":
        return l10n.fieldProgramEligibility;
      case "Progress Notes":
        return l10n.fieldProgressNotes;
      case "Provider":
        return l10n.fieldProvider;
      case "Qualification":
        return l10n.qualification;
      case "Quantity":
        return l10n.fieldQuantity;
      case "Quantity Collected":
        return l10n.fieldQuantityCollected;
      case "Range Applies To":
        return l10n.fieldRangeAppliesTo;
      case "Range Notes":
        return l10n.fieldRangeNotes;
      case "Re-admission":
        return l10n.fieldReAdmission;
      case "Reaction":
        return l10n.fieldReaction;
      case "Reactions":
        return l10n.fieldReactions;
      case "Reason":
        return l10n.reason;
      case "Reason for Visit":
        return l10n.fieldReasonForVisit;
      case "Received at Lab":
        return l10n.fieldReceivedAtLab;
      case "Recorded":
        return l10n.fieldRecorded;
      case "Recorder":
        return l10n.fieldRecorder;
      case "Reference Range":
        return l10n.mappingReferenceRange;
      case "Refills":
        return l10n.fieldRefills;
      case "Related Appointment":
        return l10n.fieldRelatedAppointment;
      case "Related Condition":
        return l10n.fieldRelatedCondition;
      case "Related Document":
        return l10n.fieldRelatedDocument;
      case "Relationship":
        return l10n.relationship;
      case "Relationship to Subscriber":
        return l10n.fieldRelationshipToSubscriber;
      case "Report":
        return l10n.fieldReport;
      case "Reported By":
        return l10n.fieldReportedBy;
      case "Requested By":
        return l10n.fieldRequestedBy;
      case "Requester":
        return l10n.fieldRequester;
      case "Resolved":
        return l10n.fieldResolved;
      case "Result Date":
        return l10n.fieldResultDate;
      case "Results":
        return l10n.fieldResults;
      case "Role":
        return l10n.fieldRole;
      case "Route":
        return l10n.fieldRoute;
      case "Security Classification":
        return l10n.fieldSecurityClassification;
      case "Series":
        return l10n.fieldSeries;
      case "Seriousness":
        return l10n.fieldSeriousness;
      case "Service Period":
        return l10n.fieldServicePeriod;
      case "Service Type":
        return l10n.fieldServiceType;
      case "Set By":
        return l10n.fieldSetBy;
      case "Severity":
        return l10n.fieldSeverity;
      case "Site":
        return l10n.fieldSite;
      case "Size":
        return l10n.fieldSize;
      case "Special Arrangements":
        return l10n.fieldSpecialArrangements;
      case "Specialty":
        return l10n.mappingSpecialty;
      case "Specimen Quantity":
        return l10n.fieldSpecimenQuantity;
      case "Specimen Type":
        return l10n.fieldSpecimenType;
      case "Specimens":
        return l10n.fieldSpecimens;
      case "Stage":
        return l10n.fieldStage;
      case "Start Date":
        return l10n.mappingStartDate;
      case "Status":
        return l10n.status;
      case "Status Date":
        return l10n.fieldStatusDate;
      case "Status History":
        return l10n.fieldStatusHistory;
      case "Status Reason":
        return l10n.fieldStatusReason;
      case "Strength":
        return l10n.fieldStrength;
      case "Subpotent":
        return l10n.fieldSubpotent;
      case "Subrogation":
        return l10n.fieldSubrogation;
      case "Subscriber":
        return l10n.fieldSubscriber;
      case "Substitution":
        return l10n.fieldSubstitution;
      case "Supplies":
        return l10n.fieldSupplies;
      case "Target":
        return l10n.fieldTarget;
      case "Test Date":
        return l10n.fieldTestDate;
      case "Time Period":
        return l10n.fieldTimePeriod;
      case "Total":
        return l10n.fieldTotal;
      case "Type":
        return l10n.fieldType;
      case "Use":
        return l10n.fieldUse;
      case "Vaccine":
        return l10n.fieldVaccine;
      case "Value":
        return l10n.mappingValue;
      case "Verification":
        return l10n.fieldVerification;
      case "Verified By":
        return l10n.fieldVerifiedBy;
      case "View":
        return l10n.fieldView;
      case "Visit Type":
        return l10n.fieldVisitType;
      case "Website":
        return l10n.fieldWebsite;
      case "⚠️ Alert":
        return l10n.fieldAlert;
      default:
        return null;
    }
  }

  static final RegExp _birthOrderPattern = RegExp(
    r'^Yes \(Birth order: (\d+)\)$',
  );

  /// Localizes standard FHIR status and interpretation codes for display.
  ///
  /// Unknown or free-text clinical values are returned unchanged.
  static String localizeStatusDisplay(String? status, AppLocalizations l10n) {
    if (status == null || status.isEmpty) return '';
    return _localizedValue(status, l10n) ?? status;
  }

  static String? _localizedValue(String value, AppLocalizations l10n) {
    final trimmed = value.trim();

    final birthOrderMatch = _birthOrderPattern.firstMatch(trimmed);
    if (birthOrderMatch != null) {
      final index = int.tryParse(birthOrderMatch.group(1)!);
      if (index != null) return l10n.birthOrder(index);
    }

    final fromMatch = RegExp(r'^From (.+)$').firstMatch(trimmed);
    if (fromMatch != null) return l10n.fromValue(fromMatch.group(1)!);

    final untilMatch = RegExp(r'^Until (.+)$').firstMatch(trimmed);
    if (untilMatch != null) return l10n.untilValue(untilMatch.group(1)!);

    final yearsMatch = RegExp(r'^(-?\d+(?:\.\d+)?) years$').firstMatch(trimmed);
    if (yearsMatch != null) {
      return '${yearsMatch.group(1)} ${l10n.years}';
    }

    final normalized = trimmed
        .toLowerCase()
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');

    switch (normalized) {
      case 'active':
        return l10n.active;
      case 'inactive':
        return l10n.inactive;
      case 'unknown':
        return l10n.unknown;
      case 'yes':
        return l10n.yes;
      case 'no':
        return l10n.no;
      case 'male':
        return l10n.male;
      case 'female':
        return l10n.female;
      case 'prefer not to say':
        return l10n.preferNotToSay;
      case 'n/a':
        return l10n.homeNA;
      case 'not available':
        return l10n.notAvailable;
      case 'years':
        return l10n.years;
      case 'completed':
        return l10n.statusCompleted;
      case 'final':
        return l10n.statusFinal;
      case 'cancelled':
        return l10n.statusCancelled;
      case 'canceled':
        return l10n.statusCancelled;
      case 'pending':
        return l10n.statusPending;
      case 'draft':
        return l10n.statusDraft;
      case 'entered in progress':
        return l10n.statusEnteredInProgress;
      case 'entered in error':
        return l10n.statusEnteredInError;
      case 'preliminary':
        return l10n.statusPreliminary;
      case 'registered':
        return l10n.statusRegistered;
      case 'partial':
        return l10n.statusPartial;
      case 'amended':
        return l10n.statusAmended;
      case 'corrected':
        return l10n.statusCorrected;
      case 'appended':
        return l10n.statusAppended;
      case 'stopped':
        return l10n.statusStopped;
      case 'on hold':
        return l10n.statusOnHold;
      case 'finished':
        return l10n.statusFinished;
      case 'normal':
        return l10n.interpretationNormal;
      case 'high':
        return l10n.interpretationHigh;
      case 'low':
        return l10n.interpretationLow;
      case 'abnormal':
        return l10n.interpretationAbnormal;
      case 'elevated':
        return l10n.interpretationElevated;
      case 'optimal':
        return l10n.interpretationOptimal;
      case 'critically high':
        return l10n.interpretationCriticallyHigh;
      case 'critically low':
        return l10n.interpretationCriticallyLow;
      case 'critically abnormal':
        return l10n.interpretationCriticallyAbnormal;
      case 'uncertain':
        return l10n.interpretationUncertain;
      case 'intermediate':
        return l10n.interpretationIntermediate;
      case 'resistant':
        return l10n.interpretationResistant;
      case 'susceptible':
        return l10n.interpretationSusceptible;
      case 'moderately susceptible':
        return l10n.interpretationModeratelySusceptible;
      case 'very susceptible':
        return l10n.interpretationVerySusceptible;
    }

    return null;
  }
}
