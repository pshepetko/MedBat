import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fhir_r4/fhir_r4.dart' as fhir_r4;
import 'package:fhir_r4/fhir_r4.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/records/domain/entity/i_fhir_resource.dart';
import 'package:medbat/core/data/local/app_database.dart';
import 'package:medbat/features/records/domain/utils/fhir_field_extractor.dart';
import 'package:medbat/features/records/domain/utils/resource_field_mapper.dart';
import 'package:medbat/features/records/presentation/models/record_info_line.dart';
import 'package:medbat/features/sync/data/dto/fhir_resource_dto.dart';
import 'package:medbat/gen/assets.gen.dart';
import 'package:intl/intl.dart';

part 'patient.freezed.dart';

@freezed
class Patient with _$Patient implements IFhirResource {
  const Patient._();

  const factory Patient({
    @Default('') String id,
    @Default('') String sourceId,
    @Default('') String resourceId,
    @Default('') String title,
    DateTime? date,
    @Default({}) Map<String, dynamic> rawResource,
    @Default('') String encounterId,
    @Default('') String subjectId,
    Narrative? text,
    List<Identifier>? identifier,
    FhirBoolean? active,
    List<HumanName>? name,
    List<ContactPoint>? telecom,
    AdministrativeGender? gender,
    FhirDate? birthDate,
    DeceasedXPatient? deceasedX,
    List<Address>? address,
    CodeableConcept? maritalStatus,
    MultipleBirthXPatient? multipleBirthX,
    List<Attachment>? photo,
    List<PatientContact>? contact,
    List<PatientCommunication>? communication,
    List<Reference>? generalPractitioner,
    Reference? managingOrganization,
    List<PatientLink>? link,
  }) = _Patient;

  @override
  FhirType get fhirType => FhirType.Patient;

  factory Patient.fromLocalData(FhirResourceLocalDto data) {
    final resourceJson = jsonDecode(data.resourceRaw);

    // Clean up problematic Epic-specific fields that cause parsing errors
    _cleanEpicExtensions(resourceJson);

    final fhirPatient = fhir_r4.Patient.fromJson(resourceJson);

    return Patient(
      id: data.id,
      sourceId: data.sourceId ?? '',
      resourceId: data.resourceId ?? '',
      title: data.title ?? '',
      date: data.date,
      rawResource: resourceJson,
      encounterId: data.encounterId ?? '',
      subjectId: data.subjectId ?? '',
      text: fhirPatient.text,
      identifier: fhirPatient.identifier,
      active: fhirPatient.active,
      name: fhirPatient.name,
      telecom: fhirPatient.telecom,
      gender: fhirPatient.gender,
      birthDate: fhirPatient.birthDate,
      deceasedX: fhirPatient.deceasedX,
      address: fhirPatient.address,
      maritalStatus: fhirPatient.maritalStatus,
      multipleBirthX: fhirPatient.multipleBirthX,
      photo: fhirPatient.photo,
      contact: fhirPatient.contact,
      communication: fhirPatient.communication,
      generalPractitioner: fhirPatient.generalPractitioner,
      managingOrganization: fhirPatient.managingOrganization,
      link: fhirPatient.link,
    );
  }

  factory Patient.fromDto(FhirResourceDto dto) {
    final resourceJson = dto.resourceRaw ?? {};

    // Clean up problematic Epic-specific fields that cause parsing errors
    _cleanEpicExtensions(resourceJson);

    final fhirPatient = fhir_r4.Patient.fromJson(resourceJson);

    return Patient(
      id: dto.id ?? '',
      sourceId: dto.sourceId ?? '',
      resourceId: dto.resourceId ?? '',
      title: dto.title ?? '',
      date: dto.date,
      rawResource: resourceJson,
      encounterId: dto.encounterId ?? '',
      subjectId: dto.subjectId ?? '',
      text: fhirPatient.text,
      identifier: fhirPatient.identifier,
      active: fhirPatient.active,
      name: fhirPatient.name,
      telecom: fhirPatient.telecom,
      gender: fhirPatient.gender,
      birthDate: fhirPatient.birthDate,
      deceasedX: fhirPatient.deceasedX,
      address: fhirPatient.address,
      maritalStatus: fhirPatient.maritalStatus,
      multipleBirthX: fhirPatient.multipleBirthX,
      photo: fhirPatient.photo,
      contact: fhirPatient.contact,
      communication: fhirPatient.communication,
      generalPractitioner: fhirPatient.generalPractitioner,
      managingOrganization: fhirPatient.managingOrganization,
      link: fhirPatient.link,
    );
  }

  @override
  FhirResourceDto toDto() => FhirResourceDto(
        id: id,
        sourceId: sourceId,
        resourceType: 'Patient',
        resourceId: resourceId,
        title: title,
        date: date,
        resourceRaw: rawResource,
        encounterId: encounterId,
        subjectId: subjectId,
      );

  @override
  String get displayTitle {
    if (title.isNotEmpty) {
      return title;
    }

    if (name?.isNotEmpty == true) {
      final patientName = name!.first;
      final humanName = FhirFieldExtractor.extractHumanName(patientName);
      if (humanName != null) return humanName;
    }

    return fhirType.display;
  }

  @override
  List<RecordInfoLine> get additionalInfo =>
      _buildAdditionalInfo(_PatientLabels.english, null);

  List<RecordInfoLine> localizedAdditionalInfo(AppLocalizations l10n) =>
      _buildAdditionalInfo(_PatientLabels.from(l10n), l10n);

  List<RecordInfoLine> _buildAdditionalInfo(
    _PatientLabels labels,
    AppLocalizations? l10n,
  ) {
    List<RecordInfoLine> infoLines = [];

    // ============================================
    // BASIC INFORMATION SECTION
    // ============================================
    infoLines.add(
        ResourceFieldMapper.createSectionHeader(labels.basicInformation));

    // Date of Birth
    final parsedBirthDate = FhirFieldExtractor.extractPatientBirthDate(this);
    if (parsedBirthDate != null) {
      infoLines.add(RecordInfoLine(
        icon: Assets.icons.calendar,
        info:
            '${labels.dateOfBirth}: ${DateFormat.yMMMd().format(parsedBirthDate)}',
      ));
    }

    // Age (calculated from birth date)
    final age = FhirFieldExtractor.calculateAge(parsedBirthDate);
    if (age != null) {
      infoLines.add(RecordInfoLine(
        icon: Assets.icons.information,
        info: '${labels.age}: $age',
      ));
    }

    // Gender
    final genderDisplay = FhirFieldExtractor.extractPatientGender(this);
    if (genderDisplay != 'Unknown') {
      infoLines.add(RecordInfoLine(
        icon: genderDisplay.toLowerCase() == 'male'
            ? Assets.icons.genderMale
            : genderDisplay.toLowerCase() == 'female'
                ? Assets.icons.genderFemale
                : Assets.icons.user,
        info: '${labels.gender}: $genderDisplay',
      ));
    }

    // Birth Sex (from US Core extension)
    final birthSex = FhirFieldExtractor.extractExtensionValue(rawResource,
        'http://hl7.org/fhir/us/core/StructureDefinition/us-core-birthsex');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(birthSex,
          prefix: labels.birthSex),
    );

    // Marital Status
    final maritalStatusDisplay =
        FhirFieldExtractor.extractCodeableConceptText(maritalStatus);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(maritalStatusDisplay,
          prefix: labels.maritalStatus),
    );

    // Race (from US Core extension)
    final race = FhirFieldExtractor.extractRaceOrEthnicity(rawResource,
        'http://hl7.org/fhir/us/core/StructureDefinition/us-core-race');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(race, prefix: labels.race),
    );

    // Ethnicity (from US Core extension)
    final ethnicity = FhirFieldExtractor.extractRaceOrEthnicity(rawResource,
        'http://hl7.org/fhir/us/core/StructureDefinition/us-core-ethnicity');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(ethnicity,
          prefix: labels.ethnicity),
    );

    // ============================================
    // CONTACT INFORMATION SECTION
    // ============================================
    infoLines.add(
        ResourceFieldMapper.createSectionHeader(labels.contactInformation));

    // Full Address
    final fullAddress =
        FhirFieldExtractor.formatFullAddress(address?.firstOrNull);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createLocationLine(fullAddress,
          prefix: labels.address),
    );

    // Phone numbers (with use type)
    final phones =
        FhirFieldExtractor.extractAllTelecomBySystem(telecom, 'phone');
    for (final phone in phones) {
      final useLabel = phone['use']!.isNotEmpty ? ' (${phone['use']})' : '';
      infoLines.add(RecordInfoLine(
        icon: Assets.icons.information,
        info: '${labels.phone}: ${phone['value']}$useLabel',
      ));
    }

    // Email
    final email = FhirFieldExtractor.extractTelecomBySystem(telecom, 'email');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(email, prefix: labels.email),
    );

    // Communication/Languages
    final languages =
        FhirFieldExtractor.extractCommunicationLanguages(communication);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(languages,
          prefix: labels.language),
    );

    // ============================================
    // ADDITIONAL INFORMATION SECTION
    // ============================================
    infoLines.add(
        ResourceFieldMapper.createSectionHeader(labels.additionalInformation));

    // Mother's Maiden Name (from extension)
    final mothersMaidenName = FhirFieldExtractor.extractExtensionValue(
        rawResource,
        'http://hl7.org/fhir/StructureDefinition/patient-mothersMaidenName');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(mothersMaidenName,
          prefix: labels.mothersMaidenName),
    );

    // Birth Place (from extension)
    final birthPlace = FhirFieldExtractor.extractBirthPlace(rawResource);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createLocationLine(birthPlace,
          prefix: labels.birthPlace),
    );

    // Multiple Birth
    final multipleBirthDisplay =
        FhirFieldExtractor.extractMultipleBirth(multipleBirthX, l10n: l10n);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createStatusLine(multipleBirthDisplay,
          prefix: labels.multipleBirth),
    );

    // ============================================
    // IDENTIFIERS SECTION
    // ============================================
    infoLines.add(ResourceFieldMapper.createSectionHeader(labels.identifiers));

    // Medical Record Number (MR)
    final mrn = FhirFieldExtractor.extractIdentifierByType(identifier, 'MR');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createIdentificationLine(mrn,
          prefix: labels.medicalRecordNumber),
    );

    final nationalId = FhirFieldExtractor.extractIdentifierByType(identifier, 'SS');
    if (nationalId != null) {
      final label = FhirFieldExtractor.extractPatientIdentifierLabel(this);
      ResourceFieldMapper.addIfNotNull(
        infoLines,
        ResourceFieldMapper.createIdentificationLine(nationalId, prefix: label),
      );
    }

    // Driver's License
    final driversLicense =
        FhirFieldExtractor.extractIdentifierByType(identifier, 'DL');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createIdentificationLine(driversLicense,
          prefix: labels.driversLicenseNumber),
    );

    // Passport Number
    final passport =
        FhirFieldExtractor.extractIdentifierByType(identifier, 'PPN');
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createIdentificationLine(passport,
          prefix: labels.passportNumber),
    );

    // Other Identifiers (show remaining ones)
    if (identifier != null) {
      final displayedTypes = {'MR', 'SS', 'DL', 'PPN'};
      for (final id in identifier!) {
        final typeCode = id.type?.coding?.firstOrNull?.code?.valueString;
        if (typeCode != null && !displayedTypes.contains(typeCode)) {
          final typeDisplay = id.type?.text?.valueString ??
              id.type?.coding?.firstOrNull?.display?.valueString ??
              typeCode;
          final value = id.value?.valueString;
          if (value != null) {
            infoLines.add(RecordInfoLine(
              icon: Assets.icons.identification,
              info: '$typeDisplay: $value',
            ));
          }
        }
      }
    }

    // ============================================
    // CARE TEAM SECTION
    // ============================================
    // General Practitioner
    if (generalPractitioner != null && generalPractitioner!.isNotEmpty) {
      final gpDisplay = FhirFieldExtractor.extractMultipleReferenceDisplays(
          generalPractitioner);
      ResourceFieldMapper.addIfNotNull(
        infoLines,
        ResourceFieldMapper.createUserLine(gpDisplay,
            prefix: labels.generalPractitioner),
      );
    }

    // Managing Organization
    final managingOrgDisplay =
        FhirFieldExtractor.extractReferenceDisplay(managingOrganization);
    ResourceFieldMapper.addIfNotNull(
      infoLines,
      ResourceFieldMapper.createOrganizationLine(managingOrgDisplay,
          prefix: labels.managingOrganization),
    );

    return infoLines;
  }

  @override
  List<String?> get resourceReferences {
    return {
      managingOrganization?.reference?.valueString,
      ...?generalPractitioner
          ?.map((reference) => reference.reference?.valueString),
    }.where((reference) => reference != null).toList();
  }

  @override
  String get statusDisplay =>
      active?.valueBoolean == true ? 'Active' : 'Inactive';

  /// Clean up Epic-specific extensions that cause FHIR parsing errors
  static void _cleanEpicExtensions(Map<String, dynamic> resourceJson) {
    // Remove problematic _given fields from name entries
    if (resourceJson['name'] is List) {
      final nameList = resourceJson['name'] as List;
      for (final name in nameList) {
        if (name is Map<String, dynamic>) {
          name.remove('_given');
        }
      }
    }
  }
}

class _PatientLabels {
  const _PatientLabels({
    required this.basicInformation,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    required this.birthSex,
    required this.maritalStatus,
    required this.race,
    required this.ethnicity,
    required this.contactInformation,
    required this.address,
    required this.phone,
    required this.email,
    required this.language,
    required this.additionalInformation,
    required this.mothersMaidenName,
    required this.birthPlace,
    required this.multipleBirth,
    required this.identifiers,
    required this.medicalRecordNumber,
    required this.driversLicenseNumber,
    required this.passportNumber,
    required this.generalPractitioner,
    required this.managingOrganization,
  });

  final String basicInformation;
  final String dateOfBirth;
  final String age;
  final String gender;
  final String birthSex;
  final String maritalStatus;
  final String race;
  final String ethnicity;
  final String contactInformation;
  final String address;
  final String phone;
  final String email;
  final String language;
  final String additionalInformation;
  final String mothersMaidenName;
  final String birthPlace;
  final String multipleBirth;
  final String identifiers;
  final String medicalRecordNumber;
  final String driversLicenseNumber;
  final String passportNumber;
  final String generalPractitioner;
  final String managingOrganization;

  static const english = _PatientLabels(
    basicInformation: 'Basic Information',
    dateOfBirth: 'Date of Birth',
    age: 'Age',
    gender: 'Gender',
    birthSex: 'Birth Sex',
    maritalStatus: 'Marital Status',
    race: 'Race',
    ethnicity: 'Ethnicity',
    contactInformation: 'Contact Information',
    address: 'Address',
    phone: 'Phone',
    email: 'Email',
    language: 'Language',
    additionalInformation: 'Additional Information',
    mothersMaidenName: "Mother's Maiden Name",
    birthPlace: 'Birth Place',
    multipleBirth: 'Multiple Birth',
    identifiers: 'Identifiers',
    medicalRecordNumber: 'Medical Record Number',
    driversLicenseNumber: "Driver's License Number",
    passportNumber: 'Passport Number',
    generalPractitioner: 'General Practitioner',
    managingOrganization: 'Managing Organization',
  );

  factory _PatientLabels.from(AppLocalizations l10n) => _PatientLabels(
        basicInformation: l10n.basicInformation,
        dateOfBirth: l10n.dateOfBirth,
        age: l10n.age,
        gender: l10n.gender,
        birthSex: l10n.birthSex,
        maritalStatus: l10n.maritalStatus,
        race: l10n.race,
        ethnicity: l10n.ethnicity,
        contactInformation: l10n.contactInformation,
        address: l10n.address,
        phone: l10n.phone,
        email: l10n.email,
        language: l10n.language,
        additionalInformation: l10n.additionalInformation,
        mothersMaidenName: l10n.mothersMaidenName,
        birthPlace: l10n.birthPlace,
        multipleBirth: l10n.multipleBirth,
        identifiers: l10n.identifiers,
        medicalRecordNumber: l10n.medicalRecordNumber,
        driversLicenseNumber: l10n.driversLicenseNumber,
        passportNumber: l10n.passportNumber,
        generalPractitioner: l10n.generalPractitioner,
        managingOrganization: l10n.managingOrganization,
      );
}
