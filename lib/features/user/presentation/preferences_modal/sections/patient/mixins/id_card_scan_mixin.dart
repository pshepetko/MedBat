import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:healthwithme/core/di/injection.dart';
import 'package:healthwithme/core/utils/build_context_extension.dart';
import 'package:healthwithme/features/scan/domain/services/ai_generation_service.dart';
import 'package:healthwithme/features/scan/domain/services/byte_recognition_service.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service.dart';
import 'package:healthwithme/features/scan/domain/services/text_recognition_service.dart';
import 'package:healthwithme/features/scan/presentation/helpers/scan_path_helper.dart';
import 'package:healthwithme/features/scan/presentation/helpers/web_camera_capture.dart';
import 'package:healthwithme/features/user/domain/services/id_card_extractor.dart';
import 'package:healthwithme/features/user/domain/utils/web_id_card_parser.dart';
import 'package:healthwithme/features/user/presentation/bloc/user_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

mixin IdCardScanMixin<T extends StatefulWidget> on State<T> {
  TextEditingController get givenController;
  TextEditingController get familyController;
  TextEditingController get identifierController;

  bool get isScanning;
  set isScanning(bool value);
  bool get scanCompleted;
  set scanCompleted(bool value);
  String? get scanMessage;
  set scanMessage(String? value);
  String? get lastScannedImagePath;
  set lastScannedImagePath(String? value);

  String? get scanCountryCode;

  void onScanResultApplied(IdCardExtractionResult result);

  Uint8List? _webImageBytes;
  String _webImageMimeType = 'image/jpeg';

  Future<void> handleScanIdCard() async {
    if (isScanning) return;

    if (kIsWeb) {
      await _handleWebScan();
      return;
    }

    final status = await Permission.camera.request();
    if (!status.isGranted) return;

    setState(() => isScanning = true);

    try {
      final imagePaths = await getIt<DocumentCaptureService>().captureImages(
        maxPages: 1,
      );

      if (imagePaths.isEmpty) {
        if (mounted) setState(() => isScanning = false);
        return;
      }

      final rawPaths = imagePaths.where((p) => p.isNotEmpty).toList();
      final sanitizedPaths = ScanPathHelper.normalizePaths(rawPaths);
      if (sanitizedPaths.isEmpty) {
        if (mounted) setState(() => isScanning = false);
        return;
      }

      final imagePath = sanitizedPaths.first;
      lastScannedImagePath = imagePath;
      await extractFromImage(imagePath);
    } catch (_) {
      if (mounted) setState(() => isScanning = false);
    }
  }

  Future<void> handleRetryOcr() async {
    if (isScanning) return;

    if (kIsWeb) {
      final bytes = _webImageBytes;
      if (bytes == null) return;
      setState(() => isScanning = true);
      try {
        await _extractFromBytes(bytes, mimeType: _webImageMimeType);
      } catch (_) {
        if (mounted) setState(() => isScanning = false);
      }
      return;
    }

    if (lastScannedImagePath == null) return;
    setState(() => isScanning = true);
    try {
      await extractFromImage(lastScannedImagePath!);
    } catch (_) {
      if (mounted) setState(() => isScanning = false);
    }
  }

  Future<void> handlePickFromGallery() async {
    if (isScanning) return;

    if (kIsWeb) {
      await _handleWebPickFromGallery();
      return;
    }

    setState(() => isScanning = true);

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) {
        if (mounted) setState(() => isScanning = false);
        return;
      }

      lastScannedImagePath = image.path;
      await extractFromImage(image.path);
    } catch (_) {
      if (mounted) setState(() => isScanning = false);
    }
  }

  Future<void> _handleWebScan() async {
    setState(() => isScanning = true);

    try {
      final bytes = await captureWebCameraJpeg(context);
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        setState(() => isScanning = false);
        return;
      }

      _webImageBytes = bytes;
      _webImageMimeType = 'image/jpeg';
      await _extractFromBytes(bytes, mimeType: _webImageMimeType);
    } catch (_) {
      if (mounted) setState(() => isScanning = false);
    }
  }

  Future<void> _handleWebPickFromGallery() async {
    setState(() => isScanning = true);

    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) {
        if (mounted) setState(() => isScanning = false);
        return;
      }

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() => isScanning = false);
        return;
      }

      _webImageBytes = bytes;
      _webImageMimeType = image.mimeType ?? 'image/jpeg';
      await _extractFromBytes(bytes, mimeType: _webImageMimeType);
    } catch (_) {
      if (mounted) setState(() => isScanning = false);
    }
  }

  Future<void> _extractFromBytes(
    Uint8List bytes, {
    required String mimeType,
  }) async {
    final recognitionService = getIt<ByteRecognitionService>();

    bool cloudAvailable = false;
    try {
      cloudAvailable = await recognitionService.isAvailable();
    } catch (_) {
      cloudAvailable = false;
    }

    if (!mounted) return;
    if (!cloudAvailable) {
      setState(() {
        isScanning = false;
        scanCompleted = true;
        scanMessage = context.l10n.aiCloudConsentRequired;
      });
      return;
    }

    String? ocrText;
    try {
      ocrText = await recognitionService.recognizeText(
        images: [AiImageBytes(bytes: bytes, mimeType: mimeType)],
      );
    } catch (_) {
      ocrText = null;
    }

    final text = ocrText?.trim() ?? '';
    if (text.isEmpty) {
      if (mounted) {
        setState(() => isScanning = false);
        showScanQualityMessage(false);
      }
      return;
    }
    if (!mounted) return;

    final countryCode =
        scanCountryCode ?? context.read<UserBloc>().state.countryCode;
    final webResult = WebIdCardParser.parse(text);
    final result = webResult
        .merge(IdCardExtractor.extract(text, countryCode))
        .merge(IdCardExtractor.extract(text, null));
    _applyExtractionResult(result);
  }

  Future<void> extractFromImage(String imagePath) async {
    final textRecognition = getIt<TextRecognitionService>();
    final ocrText = await textRecognition.recognizeTextFromImage(imagePath);

    if (ocrText.isEmpty) {
      if (mounted) {
        setState(() => isScanning = false);
        showScanQualityMessage(false);
      }
      return;
    }
    if (!mounted) return;

    final countryCode =
        scanCountryCode ?? context.read<UserBloc>().state.countryCode;
    final result = IdCardExtractor.extract(ocrText, countryCode);
    _applyExtractionResult(result);
  }

  void _applyExtractionResult(IdCardExtractionResult result) {
    if (!mounted) return;

    if (!result.hasData) {
      setState(() => isScanning = false);
      showScanQualityMessage(false);
      return;
    }

    setState(() {
      if (result.familyName != null && result.familyName!.isNotEmpty) {
        familyController.text = result.familyName!;
      }
      if (result.givenName != null && result.givenName!.isNotEmpty) {
        givenController.text = result.givenName!;
      }
      if (result.identifierValue != null &&
          result.identifierValue!.isNotEmpty) {
        identifierController.text = result.identifierValue!;
      }
      isScanning = false;
      scanCompleted = true;
      onScanResultApplied(result);
    });
    final fieldsFound = [
      if (result.familyName != null) 'name',
      if (result.dateOfBirth != null) 'DOB',
      if (result.identifierValue != null) 'ID',
    ].length;
    if (fieldsFound < 2) {
      showScanQualityMessage(true);
    } else {
      setState(() {
        scanMessage =
            'Verify the details are correct. Retry scanning if needed.';
      });
    }
  }

  void showScanQualityMessage(bool partial) {
    if (!mounted) return;
    setState(() {
      scanMessage = partial
          ? 'Some fields could not be read. Try a clearer photo.'
          : 'Could not read the document. Retake with better lighting.';
      scanCompleted = true;
    });
  }
}
