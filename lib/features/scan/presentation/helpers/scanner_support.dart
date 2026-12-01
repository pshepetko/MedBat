import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:healthwithme/core/di/injection.dart';
import 'package:healthwithme/features/scan/domain/entity/document_bytes_input.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service.dart';
import 'package:healthwithme/features/scan/presentation/helpers/web_camera_capture.dart';

const String _scannerUnsupportedMessage =
    'Document scanning is not supported on this platform. '
    'Use Import Document or Pick Image instead.';

bool get isDocumentScannerSupported {
  if (kIsWeb) return false;

  final service = getIt.isRegistered<DocumentCaptureService>()
      ? getIt<DocumentCaptureService>()
      : createDocumentCaptureService();
  return service.isSupported;
}

void showScannerUnsupportedMessage(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text(_scannerUnsupportedMessage)));
}

Future<DocumentBytesInput?> captureWebCameraBytes(BuildContext context) async {
  try {
    final bytes = await captureWebCameraJpeg(context);
    if (bytes == null || bytes.isEmpty) return null;

    return DocumentBytesInput(
      name: 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg',
      mimeType: 'image/jpeg',
      bytes: bytes,
    );
  } catch (_) {
    return null;
  }
}
