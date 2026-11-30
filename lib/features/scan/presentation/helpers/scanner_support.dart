import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:healthwithme/core/di/injection.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service.dart';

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
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text(_scannerUnsupportedMessage)),
  );
}
