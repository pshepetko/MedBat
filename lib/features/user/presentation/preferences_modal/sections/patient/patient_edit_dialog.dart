import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medbat/core/config/constants/country_identifier.dart';
import 'package:medbat/core/config/constants/shared_prefs_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/core/utils/logger.dart';
import 'package:medbat/features/sync/presentation/widgets/patient_dialog_card.dart';
import 'package:medbat/features/records/domain/entity/patient/patient.dart';
import 'package:medbat/features/records/domain/utils/fhir_field_extractor.dart';
import 'package:medbat/core/constants/blood_types.dart';
import 'package:medbat/features/scan/domain/entity/mapping_resources/mapping_patient.dart';
import 'package:medbat/features/scan/domain/entity/recognition_mode.dart';
import 'package:medbat/features/scan/domain/services/tesseract_ocr_service.dart';
import 'package:medbat/features/scan/presentation/helpers/web_camera_capture.dart';
import 'package:medbat/features/home/presentation/bloc/home_bloc.dart';
import 'package:medbat/features/user/presentation/bloc/user_bloc.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/bloc/patient_bloc.dart';
import 'package:medbat/core/di/injection.dart';
import 'package:medbat/features/user/domain/services/id_card_extractor.dart';
import 'utils/dialog_content.dart';
import 'package:medbat/core/l10n/arb/app_localizations.dart';
import 'package:medbat/features/user/domain/services/patient_edit_service.dart';
import 'package:medbat/features/user/domain/services/patient_a2a_extraction_service.dart';
import 'package:medbat/features/user/domain/utils/gender_mapper.dart';
import 'package:medbat/features/user/domain/utils/web_local_ocr_support.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/mixins/id_card_scan_mixin.dart';

class PatientEditDialog extends StatefulWidget {
  final Patient patient;
  final VoidCallback? onBloodTypeUpdated;
  final VoidCallback? onDismiss;

  const PatientEditDialog({
    super.key,
    required this.patient,
    this.onBloodTypeUpdated,
    this.onDismiss,
  });

  static void show(
    BuildContext context,
    Patient patient, {
    VoidCallback? onBloodTypeUpdated,
    VoidCallback? onDismiss,
  }) {
    final patientBloc = BlocProvider.of<PatientBloc>(context);
    final homeBloc = BlocProvider.of<HomeBloc>(context);
    final userBloc = BlocProvider.of<UserBloc>(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: userBloc),
            BlocProvider.value(value: patientBloc),
            BlocProvider.value(value: homeBloc),
          ],
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: PatientEditDialog(
              patient: patient,
              onBloodTypeUpdated: onBloodTypeUpdated,
              onDismiss: onDismiss,
            ),
          ),
        );
      },
    );
  }

  @override
  State<PatientEditDialog> createState() => _PatientEditDialogState();
}

class _PatientEditDialogState extends State<PatientEditDialog>
    with IdCardScanMixin {
  String _selectedGiven = '';
  String _selectedFamily = '';
  DateTime? _selectedBirthDate;
  String _selectedGender = 'Prefer not to say';
  String _selectedBloodType = 'N/A';
  String _selectedIdentifier = '';
  String _selectedContactPhone = '';
  late PatientEditService _patientEditService;
  bool _isLoading = false;
  bool _isScanning = false;
  bool _scanCompleted = false;
  String? _scanMessage;
  String? _lastScannedImagePath;
  String? _countryCode;
  String? _initialCountryCode;
  Patient? _currentPatient;
  int _a2aRequestId = 0;
  bool _scanActionInFlight = false;

  late TextEditingController _givenController;
  late TextEditingController _familyController;
  late TextEditingController _identifierController;

  @override
  TextEditingController get givenController => _givenController;
  @override
  TextEditingController get familyController => _familyController;
  @override
  TextEditingController get identifierController => _identifierController;

  @override
  bool get isScanning => _isScanning;
  @override
  set isScanning(bool value) => _isScanning = value;
  @override
  bool get scanCompleted => _scanCompleted;
  @override
  set scanCompleted(bool value) => _scanCompleted = value;
  @override
  String? get scanMessage => _scanMessage;
  @override
  set scanMessage(String? value) => _scanMessage = value;
  @override
  String? get lastScannedImagePath => _lastScannedImagePath;
  @override
  set lastScannedImagePath(String? value) => _lastScannedImagePath = value;
  @override
  String? get scanCountryCode => _countryCode;

  @override
  void onScanResultApplied(IdCardExtractionResult result) {
    _applyExtractionResultFields(result);

    // Recognition stays on the existing path. Patient-profile formation is
    // delegated to A2A when it is enabled and configured; otherwise the values
    // applied above remain the fallback.
    final requestId = ++_a2aRequestId;
    unawaited(_enrichWithA2A(result, requestId));
  }

  void _applyExtractionResultFields(IdCardExtractionResult result) {
    if (result.familyName != null && result.familyName!.isNotEmpty) {
      _selectedFamily = result.familyName!;
      _familyController.text = result.familyName!;
    }
    if (result.givenName != null && result.givenName!.isNotEmpty) {
      _selectedGiven = result.givenName!;
      _givenController.text = result.givenName!;
    }
    if (result.identifierValue != null &&
        result.identifierValue!.isNotEmpty) {
      _selectedIdentifier = result.identifierValue!;
      _identifierController.text = result.identifierValue!;
    }
    if (result.dateOfBirth != null) {
      final parsed = DateTime.tryParse(result.dateOfBirth!);
      if (parsed != null) _selectedBirthDate = parsed;
    }
    if (result.gender != null) {
      _selectedGender = GenderMapper.mapFhirGenderToDisplay(
          result.gender!, context.l10n);
    }
    if (result.bloodType != null && result.bloodType!.isNotEmpty) {
      _selectedBloodType = result.bloodType!;
    }
    if (result.emergencyPhone != null && result.emergencyPhone!.isNotEmpty) {
      _selectedContactPhone = result.emergencyPhone!;
    }
  }

  Future<void> _enrichWithA2A(
    IdCardExtractionResult baseResult,
    int requestId,
  ) async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted || requestId != _a2aRequestId) return;

    final documentText = _buildA2ADocumentText(baseResult);
    if (documentText.isEmpty) return;

    final profile = await const PatientA2AExtractionService()
        .extractPatientProfile(
      documentText: documentText,
      onDelegationStarting: () {
        if (mounted && requestId == _a2aRequestId) {
          setState(() => _isScanning = true);
        }
      },
    );

    if (!mounted || requestId != _a2aRequestId) return;

    setState(() {
      if (profile != null) {
        _applyA2APatientProfile(profile);
        _scanCompleted = true;
        _scanMessage = context.l10n.verifyScanDetails;
      }
      _isScanning = false;
    });
  }

  Future<void> _handleScanIdCardAction() async {
    if (_scanActionInFlight || _isScanning || !mounted) return;
    _scanActionInFlight = true;
    try {
      if (await _isWebLocalOcrSelected()) {
        await _captureLocalWebScan();
        return;
      }
      if (!mounted) return;
      await handleScanIdCard();
    } finally {
      _scanActionInFlight = false;
    }
  }

  Future<void> _handlePickFromGalleryAction() async {
    if (_scanActionInFlight || _isScanning || !mounted) return;
    _scanActionInFlight = true;
    try {
      if (await _isWebLocalOcrSelected()) {
        await _pickLocalWebGallery();
        return;
      }
      if (!mounted) return;
      await handlePickFromGallery();
    } finally {
      _scanActionInFlight = false;
    }
  }

  Future<bool> _isWebLocalOcrSelected() async {
    if (!kIsWeb) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final mode = RecognitionMode.fromStorage(
        prefs.getString(SharedPrefsConstants.recognitionMode),
      );
      return WebLocalOcrSupport.shouldUseLocalWebOcr(
        isWeb: kIsWeb,
        mode: mode,
      );
    } catch (error) {
      logger.w(
        '[ScanA2A] local web OCR mode read failed (${error.runtimeType})',
      );
      return false;
    }
  }

  Future<void> _captureLocalWebScan() async {
    setState(() => _isScanning = true);
    try {
      final bytes = await captureWebCameraJpeg(context);
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        setState(() => _isScanning = false);
        return;
      }
      await _runLocalWebOcr(bytes);
    } catch (error) {
      logger.w('[ScanA2A] local web camera failed (${error.runtimeType})');
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _pickLocalWebGallery() async {
    setState(() => _isScanning = true);
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (!mounted) return;
      if (image == null) {
        setState(() => _isScanning = false);
        return;
      }
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() => _isScanning = false);
        return;
      }
      await _runLocalWebOcr(bytes);
    } catch (error) {
      logger.w('[ScanA2A] local web gallery failed (${error.runtimeType})');
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _runLocalWebOcr(Uint8List bytes) async {
    String? text;
    try {
      final tesseract = createTesseractOcrService();
      if (!tesseract.isSupported || !await tesseract.isAvailable()) {
        logger.w('[ScanA2A] local web OCR unavailable');
        if (mounted) {
          setState(() => _isScanning = false);
          showScanQualityMessage(false);
        }
        return;
      }
      text = await tesseract
          .recognizeText(bytes, languages: 'ukr+eng')
          .timeout(const Duration(seconds: 120));
    } catch (error) {
      logger.w('[ScanA2A] local web OCR failed (${error.runtimeType})');
      text = null;
    }

    if (!mounted) return;
    final trimmed = text?.trim() ?? '';
    if (trimmed.isEmpty) {
      setState(() => _isScanning = false);
      showScanQualityMessage(false);
      return;
    }

    logger.d('[ScanA2A] local web OCR chars=${trimmed.length}');
    await _processLocalWebText(trimmed);
  }

  Future<void> _processLocalWebText(String text) async {
    final requestId = ++_a2aRequestId;

    final profile = await const PatientA2AExtractionService()
        .extractPatientProfile(
      documentText: text,
      onDelegationStarting: () {
        if (mounted && requestId == _a2aRequestId) {
          setState(() => _isScanning = true);
        }
      },
    );

    if (!mounted || requestId != _a2aRequestId) return;

    if (profile != null) {
      setState(() {
        _applyA2APatientProfile(profile);
        _isScanning = false;
        _scanCompleted = true;
        _scanMessage = context.l10n.verifyScanDetails;
      });
      return;
    }

    final fallback = WebLocalOcrSupport.parseFallback(
      text,
      countryCode: _countryCode,
    );
    logger.d(
      '[ScanA2A] local web fallback parser hasData=${fallback.hasData}',
    );

    setState(() {
      _applyExtractionResultFields(fallback);
      _isScanning = false;
      _scanCompleted = fallback.hasData;
      _scanMessage = fallback.hasData
          ? context.l10n.verifyScanDetails
          : context.l10n.scanDocumentUnreadable;
    });
  }

  String _buildA2ADocumentText(IdCardExtractionResult result) {
    final lines = <String>[
      if (result.familyName?.isNotEmpty == true)
        'Family Name: ${result.familyName}',
      if (result.dateOfBirth?.isNotEmpty == true)
        'Date of Birth: ${result.dateOfBirth}',
      if (result.gender?.isNotEmpty == true) 'Gender: ${result.gender}',
      if (result.identifierValue?.isNotEmpty == true)
        'Document ID: ${result.identifierValue}',
      if (result.identifierLabel?.isNotEmpty == true)
        'Identifier Label: ${result.identifierLabel}',
      if (result.bloodType?.isNotEmpty == true)
        'Blood Type: ${result.bloodType}',
      if (result.emergencyPhone?.isNotEmpty == true)
        'Emergency Phone: ${result.emergencyPhone}',
    ];
    return lines.join('\n');
  }

  void _applyA2APatientProfile(MappingPatient profile) {
    final given = profile.givenName.value.trim();
    if (given.isNotEmpty) {
      _selectedGiven = given;
      _givenController.text = given;
    }

    final family = profile.familyName.value.trim();
    if (family.isNotEmpty) {
      _selectedFamily = family;
      _familyController.text = family;
    }

    final identifier = profile.patientIdentifier.value.trim();
    if (identifier.isNotEmpty) {
      _selectedIdentifier = identifier;
      _identifierController.text = identifier;
    }

    final dateOfBirth = profile.dateOfBirth.value.trim();
    if (dateOfBirth.isNotEmpty) {
      final parsed = DateTime.tryParse(dateOfBirth);
      if (parsed != null) _selectedBirthDate = parsed;
    }

    final gender = profile.gender.value.trim();
    if (gender.isNotEmpty) {
      _selectedGender =
          GenderMapper.mapFhirGenderToDisplay(gender, context.l10n);
    }
  }

  List<String> _getGenderOptions(AppLocalizations l10n) =>
      [l10n.male, l10n.female, l10n.preferNotToSay];
  final List<String> _bloodTypeOptions = [
    'N/A',
    ...BloodTypes.getAllBloodTypes()
  ];

  @override
  void initState() {
    super.initState();
    _patientEditService = getIt<PatientEditService>();
    _loadCountryCode();

    _givenController =
        TextEditingController(text: _extractGiven(widget.patient));
    _familyController =
        TextEditingController(text: _extractFamily(widget.patient));
    _identifierController = TextEditingController(
        text: FhirFieldExtractor.extractPatientIdentifierValue(widget.patient));
    _initializeControllers();
    _initializeCurrentPatient();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extractedGender =
        FhirFieldExtractor.extractPatientGender(widget.patient);
    _selectedGender =
        GenderMapper.mapFhirGenderToDisplay(extractedGender, context.l10n);
  }

  Future<void> _loadCountryCode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(SharedPrefsConstants.countryCode);
    if (mounted && saved != null) {
      setState(() {
        _countryCode = saved;
        _initialCountryCode = saved;
      });
    }
  }

  void _initializeControllers() {
    final extractedGender =
        FhirFieldExtractor.extractPatientGender(widget.patient);
    _selectedGender =
        GenderMapper.mapFhirGenderToDisplayFallback(extractedGender);
    _selectedGiven = _extractGiven(widget.patient);
    _selectedFamily = _extractFamily(widget.patient);

    _selectedBirthDate =
        FhirFieldExtractor.extractPatientBirthDate(widget.patient);
  }

  void _initializeCurrentPatient() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final blocState = context.read<PatientBloc>().state;
      final patientGroup = blocState.patientGroups[widget.patient.id];

      final walletPatient = patientGroup?.allPatientInstances
          .where((p) => p.sourceId.startsWith('wallet'))
          .firstOrNull;

      if (walletPatient != null) {
        _currentPatient = walletPatient;
      } else {
        _currentPatient = patientGroup?.representativePatient ?? widget.patient;
      }

      _selectedGiven = _extractGiven(_currentPatient!);
      _selectedFamily = _extractFamily(_currentPatient!);
      _selectedBirthDate =
          FhirFieldExtractor.extractPatientBirthDate(_currentPatient!);

      final extractedGender =
          FhirFieldExtractor.extractPatientGender(_currentPatient!);
      _selectedGender =
          GenderMapper.mapFhirGenderToDisplay(extractedGender, context.l10n);

      _selectedIdentifier = FhirFieldExtractor.extractPatientIdentifierValue(_currentPatient!);
      _selectedContactPhone = _extractContactPhone(_currentPatient!);

      _givenController.text = _selectedGiven;
      _familyController.text = _selectedFamily;
      _identifierController.text = _selectedIdentifier;

      _initializeBloodType();
    });
  }

  String _extractGiven(Patient patient) {
    if (patient.name?.isNotEmpty == true) {
      final given = patient.name!.first.given;
      if (given != null && given.isNotEmpty) {
        return given.map((g) => g.toString()).join(' ');
      }
    }
    return '';
  }

  String _extractFamily(Patient patient) {
    if (patient.name?.isNotEmpty == true) {
      final family = patient.name!.first.family;
      if (family != null) {
        return family.toString();
      }
    }
    return '';
  }

  String _extractContactPhone(Patient patient) {
    final contact = patient.contact?.firstOrNull;
    if (contact == null) return '';
    return FhirFieldExtractor.extractTelecomBySystem(
            contact.telecom, 'phone') ??
        '';
  }

  Future<void> _initializeBloodType() async {
    if (_currentPatient == null) return;

    try {
      final extractedBloodType =
          await _patientEditService.getCurrentBloodType(_currentPatient!);

      if (mounted) {
        setState(() {
          if (extractedBloodType != null && extractedBloodType.isNotEmpty) {
            _selectedBloodType = _bloodTypeOptions.contains(extractedBloodType)
                ? extractedBloodType
                : 'N/A';
          } else {
            _selectedBloodType = 'N/A';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _selectedBloodType = 'N/A');
      }
    }
  }

  @override
  void dispose() {
    _givenController.dispose();
    _familyController.dispose();
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isLoading || _currentPatient == null) return;

    setState(() => _isLoading = true);

    try {
      if (_countryCode != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(SharedPrefsConstants.countryCode, _countryCode!);
      }
      final hasServiceChanges = await _patientEditService.hasPatientChanges(
        currentPatient: _currentPatient!,
        newBirthDate: _selectedBirthDate,
        newGender: _selectedGender,
        newBloodType: _selectedBloodType,
        newIdentifierValue: _selectedIdentifier,
        l10n: context.l10n,
      );
      final hasNameChanges =
          _extractGiven(_currentPatient!) != _givenController.text ||
              _extractFamily(_currentPatient!) != _familyController.text;
      final hasContactPhoneChanges =
          _extractContactPhone(_currentPatient!) != _selectedContactPhone;
      final hasCountryChanged = _countryCode != null &&
          _countryCode != _initialCountryCode;
      final hasChanges =
          hasServiceChanges || hasNameChanges || hasContactPhoneChanges || hasCountryChanged;

      if (!hasChanges) {
        if (mounted) {
          context.popDialog();
          widget.onDismiss?.call();
        }
        return;
      }

      final currentBloodType =
          await _patientEditService.getCurrentBloodType(_currentPatient!);
      final currentBirthDate =
          FhirFieldExtractor.extractPatientBirthDate(_currentPatient!);
      final currentGender =
          FhirFieldExtractor.extractPatientGender(_currentPatient!);
      final currentGivenValue = _givenController.text;
      final currentFamilyValue = _familyController.text;
      final currentIdentifierValue = _identifierController.text;

      final currentGiven = _extractGiven(_currentPatient!);
      final currentFamily = _extractFamily(_currentPatient!);
      final currentIdentifier = FhirFieldExtractor.extractPatientIdentifierValue(_currentPatient!);
      final currentContactPhone = _extractContactPhone(_currentPatient!);
      final currentContactPhoneValue = _selectedContactPhone;

      final givenChanged = currentGiven != currentGivenValue;
      final familyChanged = currentFamily != currentFamilyValue;
      final nameChanged = givenChanged || familyChanged;
      final birthDateChanged = currentBirthDate != _selectedBirthDate;
      final genderChanged =
          GenderMapper.mapFhirGenderToDisplay(currentGender, context.l10n) !=
              _selectedGender;
      final bloodTypeChanged = currentBloodType != _selectedBloodType;
      final identifierChanged = currentIdentifier != currentIdentifierValue;
      final contactPhoneChanged = currentContactPhone != currentContactPhoneValue;

      final onlyBloodTypeChanged = bloodTypeChanged &&
          !nameChanged &&
          !birthDateChanged &&
          !genderChanged &&
          !identifierChanged &&
          !contactPhoneChanged;

      if (onlyBloodTypeChanged) {
        await _patientEditService.updateBloodTypeObservation(
          _currentPatient!,
          _selectedBloodType,
        );

        await _initializeBloodType();

        if (widget.onBloodTypeUpdated != null) {
          widget.onBloodTypeUpdated!();
        }

        if (mounted) {
          context.popDialog();
          widget.onDismiss?.call();
        }
        return;
      }

      if (mounted) {
        final patientFieldsChanged = nameChanged ||
            birthDateChanged ||
            genderChanged ||
            identifierChanged ||
            contactPhoneChanged ||
            bloodTypeChanged;

        if (patientFieldsChanged || hasCountryChanged) {
          final homeState = context.read<HomeBloc>().state;

          final givenList = currentGivenValue.isNotEmpty
              ? currentGivenValue.split(' ').where((s) => s.isNotEmpty).toList()
              : null;

          context.read<PatientBloc>().add(
                PatientEditSaved(
                  patientId: _currentPatient!.id,
                  sourceId: _currentPatient!.sourceId,
                  given: givenChanged ? givenList : null,
                  family: familyChanged
                      ? (currentFamilyValue.isNotEmpty
                          ? currentFamilyValue
                          : null)
                      : null,
                  birthDate: birthDateChanged ? _selectedBirthDate : null,
                  gender: genderChanged ? _selectedGender : null,
                  bloodType: bloodTypeChanged
                      ? _selectedBloodType
                      : currentBloodType ?? 'N/A',
                  identifierValue: (identifierChanged || hasCountryChanged) ? currentIdentifierValue : null,
                  contactPhone: contactPhoneChanged
                      ? currentContactPhoneValue
                      : null,
                  availableSources: homeState.sources,
                ),
              );
        }

        if (bloodTypeChanged && widget.onBloodTypeUpdated != null && mounted) {
          widget.onBloodTypeUpdated!();
        }

        context.popDialog();
        widget.onDismiss?.call();
      }
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleCancel() {
    context.read<PatientBloc>().add(const PatientEditCancelled());
    context.popDialog();
    widget.onDismiss?.call();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = context.isDarkMode
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(Insets.medium),
      child: PatientDialogCard(
        title: context.l10n.editDetails,
        content: _buildPatientForm(iconColor),
        isLoading: _isLoading,
        cancelLabel: context.l10n.cancel,
        saveLabel: context.l10n.save,
        onCancel: _handleCancel,
        onSave: _handleSave,
      ),
    );
  }

  Widget _buildPatientForm(Color iconColor) {
    if (_currentPatient == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DialogContent(
            patient: _currentPatient!,
            showNameField: true,
            isSetupMode: false,
            isScanning: _isScanning,
            scanCompleted: _scanCompleted,
            scanMessage: _scanMessage,
            onScanIdCard: () {
              setState(() => _scanMessage = null);
              unawaited(_handleScanIdCardAction());
            },
            onPickFromGallery: () {
              unawaited(_handlePickFromGalleryAction());
            },
            onRetryOcr: _scanCompleted ? handleRetryOcr : null,
            identifierLabel: _countryCode != null
                ? CountryIdentifier.forCountry(_countryCode).identifierLabel
                : FhirFieldExtractor.extractPatientIdentifierLabel(_currentPatient!),
            selectedCountryCode: _countryCode,
            onCountryChanged: (code) {
              setState(() {
                _countryCode = code;
                _selectedContactPhone = '';
              });
            },
            selectedGiven: _selectedGiven,
            selectedFamily: _selectedFamily,
            selectedIdentifier: _selectedIdentifier,
            selectedContactPhone: _selectedContactPhone,
            selectedBirthDate: _selectedBirthDate,
            selectedGender: _selectedGender,
            selectedBloodType: _selectedBloodType,
            genderOptions: _getGenderOptions(context.l10n),
            bloodTypeOptions: _bloodTypeOptions,
            iconColor: iconColor,
            onGivenChanged: (String value) {
              _selectedGiven = value;
            },
            onFamilyChanged: (String value) {
              _selectedFamily = value;
            },
            onIdentifierChanged: (String value) {
              _selectedIdentifier = value;
            },
            onContactPhoneChanged: (String value) {
              _selectedContactPhone = value;
            },
            givenController: _givenController,
            familyController: _familyController,
            identifierController: _identifierController,
            onBirthDateChanged: (DateTime? date) =>
                setState(() => _selectedBirthDate = date),
            onGenderChanged: (String value) =>
                setState(() => _selectedGender = value),
            onBloodTypeChanged: (String value) =>
                setState(() => _selectedBloodType = value),
          ),
          const SizedBox(height: Insets.medium),
        ],
      ),
    );
  }
}
