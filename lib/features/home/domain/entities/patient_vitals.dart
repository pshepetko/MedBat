import 'package:flutter/material.dart';
import 'package:medbat/core/config/constants/region_preset.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/core/utils/unit_converter.dart';
import 'package:medbat/features/records/domain/entity/observation/observation.dart';
import 'package:medbat/features/records/domain/utils/fhir_field_extractor.dart';

enum PatientVitalType {
  heartRate,
  bloodPressure,
  temperature,
  bloodOxygen,
  respiratoryRate,
  weight,
  height,
  bmi,
  bloodGlucose,
  systolicBloodPressure,
  diastolicBloodPressure,
}

extension PatientVitalTypeX on PatientVitalType {
  String get title {
    switch (this) {
      case PatientVitalType.heartRate:
        return 'Heart Rate';
      case PatientVitalType.bloodPressure:
        return 'Blood Pressure';
      case PatientVitalType.temperature:
        return 'Temperature';
      case PatientVitalType.bloodOxygen:
        return 'Blood Oxygen';
      case PatientVitalType.respiratoryRate:
        return 'Respiratory Rate';
      case PatientVitalType.weight:
        return 'Weight';
      case PatientVitalType.height:
        return 'Height';
      case PatientVitalType.bmi:
        return 'BMI';
      case PatientVitalType.bloodGlucose:
        return 'Blood Glucose';
      case PatientVitalType.systolicBloodPressure:
        return 'Systolic Blood Pressure';
      case PatientVitalType.diastolicBloodPressure:
        return 'Diastolic Blood Pressure';
    }
  }

  String get defaultUnit {
    switch (this) {
      case PatientVitalType.bloodPressure:
      case PatientVitalType.systolicBloodPressure:
      case PatientVitalType.diastolicBloodPressure:
        return 'mmHg';
      case PatientVitalType.heartRate:
        return 'BPM';
      case PatientVitalType.temperature:
        return '°F';
      case PatientVitalType.bloodOxygen:
        return '%';
      case PatientVitalType.respiratoryRate:
        return '/min';
      case PatientVitalType.weight:
        return 'kg';
      case PatientVitalType.height:
        return 'cm';
      case PatientVitalType.bmi:
        return 'kg/m²';
      case PatientVitalType.bloodGlucose:
        return 'mg/dL';
    }
  }

  static const Map<String, String> _diacriticFolding = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'ā': 'a',
    'ă': 'a',
    'ą': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'ē': 'e',
    'ė': 'e',
    'ę': 'e',
    'ě': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ī': 'i',
    'į': 'i',
    'ı': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ø': 'o',
    'ō': 'o',
    'ő': 'o',
    'œ': 'oe',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ū': 'u',
    'ů': 'u',
    'ű': 'u',
    'ç': 'c',
    'ć': 'c',
    'č': 'c',
    'ď': 'd',
    'đ': 'd',
    'ğ': 'g',
    'ñ': 'n',
    'ń': 'n',
    'ň': 'n',
    'ř': 'r',
    'ś': 's',
    'š': 's',
    'ş': 's',
    'ť': 't',
    'ý': 'y',
    'ÿ': 'y',
    'ž': 'z',
    'ź': 'z',
    'ż': 'z',
    'ß': 'ss',
  };

  static String _normalizeTitle(String title) {
    var normalized = title
        .toLowerCase()
        .replaceAll(RegExp('[\u2018\u2019\u02BC`\u00B4]'), "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    for (final entry in _diacriticFolding.entries) {
      normalized = normalized.replaceAll(entry.key, entry.value);
    }
    return normalized;
  }

  static const Map<String, PatientVitalType> _titleAliases = {
    'pulse': PatientVitalType.heartRate,
    'pulse rate': PatientVitalType.heartRate,
    'heart beat': PatientVitalType.heartRate,
    'frecventa cardiaca': PatientVitalType.heartRate,
    'puls': PatientVitalType.heartRate,
    'herzfrequenz': PatientVitalType.heartRate,
    'frecuencia cardiaca': PatientVitalType.heartRate,
    'пульс': PatientVitalType.heartRate,
    'частота серцевих скорочень': PatientVitalType.heartRate,
    'чсс': PatientVitalType.heartRate,
    'серцевий ритм': PatientVitalType.heartRate,
    'blood pressure': PatientVitalType.bloodPressure,
    'arterial pressure': PatientVitalType.bloodPressure,
    'tensiune arteriala': PatientVitalType.bloodPressure,
    'presiune arteriala': PatientVitalType.bloodPressure,
    'blutdruck': PatientVitalType.bloodPressure,
    'presion arterial': PatientVitalType.bloodPressure,
    'артеріальний тиск': PatientVitalType.bloodPressure,
    "кров'яний тиск": PatientVitalType.bloodPressure,
    'тиск': PatientVitalType.bloodPressure,
    'body temperature': PatientVitalType.temperature,
    'temperatura': PatientVitalType.temperature,
    'temperatur': PatientVitalType.temperature,
    'температура': PatientVitalType.temperature,
    'oxygen saturation': PatientVitalType.bloodOxygen,
    'oxygen saturation in arterial blood': PatientVitalType.bloodOxygen,
    'blood oxygen saturation': PatientVitalType.bloodOxygen,
    'spo2': PatientVitalType.bloodOxygen,
    'pulse oximetry': PatientVitalType.bloodOxygen,
    'oximetry': PatientVitalType.bloodOxygen,
    'saturatie': PatientVitalType.bloodOxygen,
    'saturacion': PatientVitalType.bloodOxygen,
    'sauerstoff': PatientVitalType.bloodOxygen,
    'blutsauerstoff': PatientVitalType.bloodOxygen,
    'oxigen in sange': PatientVitalType.bloodOxygen,
    'oxigeno en sangre': PatientVitalType.bloodOxygen,
    'кисень у крові': PatientVitalType.bloodOxygen,
    'кисень': PatientVitalType.bloodOxygen,
    'сатурація': PatientVitalType.bloodOxygen,
    'насичення киснем': PatientVitalType.bloodOxygen,
    'respiratory rate': PatientVitalType.respiratoryRate,
    'frecventa respiratorie': PatientVitalType.respiratoryRate,
    'atemfrequenz': PatientVitalType.respiratoryRate,
    'frecuencia respiratoria': PatientVitalType.respiratoryRate,
    'частота дихання': PatientVitalType.respiratoryRate,
    'чд': PatientVitalType.respiratoryRate,
    'body weight': PatientVitalType.weight,
    'greutate': PatientVitalType.weight,
    'gewicht': PatientVitalType.weight,
    'peso': PatientVitalType.weight,
    'вага': PatientVitalType.weight,
    'маса тіла': PatientVitalType.weight,
    'body height': PatientVitalType.height,
    'inaltime': PatientVitalType.height,
    'groesse': PatientVitalType.height,
    'grosse': PatientVitalType.height,
    'altura': PatientVitalType.height,
    'зріст': PatientVitalType.height,
    'ріст': PatientVitalType.height,
    'body mass index': PatientVitalType.bmi,
    'body mass index (bmi)': PatientVitalType.bmi,
    'imc': PatientVitalType.bmi,
    'індекс маси тіла': PatientVitalType.bmi,
    'імт': PatientVitalType.bmi,
    'glucose': PatientVitalType.bloodGlucose,
    'glicemie': PatientVitalType.bloodGlucose,
    'glucosa': PatientVitalType.bloodGlucose,
    'glucosa en sangre': PatientVitalType.bloodGlucose,
    'glucoza in sange': PatientVitalType.bloodGlucose,
    'blutzucker': PatientVitalType.bloodGlucose,
    'глюкоза крові': PatientVitalType.bloodGlucose,
    'глюкоза': PatientVitalType.bloodGlucose,
    'цукор крові': PatientVitalType.bloodGlucose,
    'systolic': PatientVitalType.systolicBloodPressure,
    'sistolica': PatientVitalType.systolicBloodPressure,
    'systolisch': PatientVitalType.systolicBloodPressure,
    'presion arterial sistolica': PatientVitalType.systolicBloodPressure,
    'tensiune arteriala sistolica': PatientVitalType.systolicBloodPressure,
    'systolischer blutdruck': PatientVitalType.systolicBloodPressure,
    'систолічний тиск': PatientVitalType.systolicBloodPressure,
    'систолічний': PatientVitalType.systolicBloodPressure,
    'diastolic': PatientVitalType.diastolicBloodPressure,
    'diastolica': PatientVitalType.diastolicBloodPressure,
    'diastolisch': PatientVitalType.diastolicBloodPressure,
    'presion arterial diastolica': PatientVitalType.diastolicBloodPressure,
    'tensiune arteriala diastolica': PatientVitalType.diastolicBloodPressure,
    'diastolischer blutdruck': PatientVitalType.diastolicBloodPressure,
    'діастолічний тиск': PatientVitalType.diastolicBloodPressure,
    'діастолічний': PatientVitalType.diastolicBloodPressure,
  };

  static PatientVitalType? fromTitle(String title) {
    final normalized = _normalizeTitle(title);
    for (final type in PatientVitalType.values) {
      if (_normalizeTitle(type.title) == normalized) return type;
    }
    return _titleAliases[normalized];
  }

  String localizedTitle(AppLocalizations l10n) {
    switch (this) {
      case PatientVitalType.heartRate:
        return l10n.heartRate;
      case PatientVitalType.bloodPressure:
        return l10n.bloodPressure;
      case PatientVitalType.temperature:
        return l10n.temperature;
      case PatientVitalType.bloodOxygen:
        return l10n.bloodOxygen;
      case PatientVitalType.respiratoryRate:
        return l10n.respiratoryRate;
      case PatientVitalType.weight:
        return l10n.weight;
      case PatientVitalType.height:
        return l10n.height;
      case PatientVitalType.bmi:
        return l10n.bmi;
      case PatientVitalType.bloodGlucose:
        return l10n.bloodGlucose;
      case PatientVitalType.systolicBloodPressure:
        return l10n.systolicBloodPressure;
      case PatientVitalType.diastolicBloodPressure:
        return l10n.diastolicBloodPressure;
    }
  }

  String unitForRegion(RegionPreset region) {
    switch (this) {
      case PatientVitalType.weight:
        return region.weightUnit;
      case PatientVitalType.height:
        return region.heightUnit;
      case PatientVitalType.temperature:
        return region.temperatureUnit;
      case PatientVitalType.bloodGlucose:
        return region.glucoseUnit;
      default:
        return defaultUnit;
    }
  }
}

class PatientVital {
  final Widget? icon;
  final String title;
  final String value;
  final String unit;
  final String? status;
  final String? observationId;
  final DateTime? effectiveDate;

  const PatientVital({
    this.icon,
    required this.title,
    required this.value,
    required this.unit,
    this.status,
    this.observationId,
    this.effectiveDate,
  });

  String localizedTitle(AppLocalizations l10n) {
    final type = PatientVitalTypeX.fromTitle(title);
    return type?.localizedTitle(l10n) ?? title;
  }

  factory PatientVital.fromObservation(
    Observation observation, {
    RegionPreset? region,
  }) {
    final title = FhirFieldExtractor.extractVitalSignTitle(observation);
    var value = FhirFieldExtractor.extractVitalSignValue(observation);
    var unit = FhirFieldExtractor.extractVitalSignUnit(observation);
    final status = FhirFieldExtractor.extractVitalSignStatus(observation);
    final effectiveDate = observation.date;

    if (region != null) {
      final vitalType = PatientVitalTypeX.fromTitle(title);
      if (vitalType != null) {
        final numericValue = double.tryParse(value.trim());
        if (numericValue != null) {
          if (vitalType == PatientVitalType.height &&
              region.heightUnit == 'ft/in') {
            final normalizedFrom = unit.trim().toLowerCase();
            if (normalizedFrom == 'cm' || normalizedFrom == 'centimeters') {
              value = UnitConverter.cmToFeetInchesString(numericValue);
              unit = '';
              return PatientVital(
                title: title,
                value: value,
                unit: unit,
                status: status,
                observationId: observation.id,
                effectiveDate: effectiveDate,
              );
            }
          }
          final converted = UnitConverter.convertForDisplay(
            value: numericValue,
            fromUnit: unit,
            type: vitalType,
            region: region,
          );
          value = UnitConverter.formatValue(converted.value, vitalType);
          unit = converted.unit;
        }
      }
    }

    return PatientVital(
      title: title,
      value: value,
      unit: unit,
      status: status,
      observationId: observation.id,
      effectiveDate: effectiveDate,
    );
  }
}
