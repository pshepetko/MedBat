import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:healthwithme/core/di/injection.dart';
import 'package:healthwithme/features/scan/domain/entity/document_bytes_input.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service.dart';
import 'package:image_picker/image_picker.dart';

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

Future<DocumentBytesInput?> captureWebCameraBytes() async {
  try {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 85,
    );
    if (photo == null) return null;

    final bytes = await photo.readAsBytes();
    if (bytes.isEmpty) return null;

    final mimeType = _resolveWebPhotoMimeType(photo);
    return DocumentBytesInput(
      name: _resolveWebPhotoName(photo, mimeType),
      mimeType: mimeType,
      bytes: bytes,
    );
  } catch (_) {
    return null;
  }
}

String _resolveWebPhotoMimeType(XFile photo) {
  final reported = photo.mimeType?.trim();
  if (reported != null && reported.isNotEmpty) return reported;

  final name = photo.name.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  if (name.endsWith('.gif')) return 'image/gif';
  if (name.endsWith('.heic') || name.endsWith('.heif')) return 'image/heic';
  return 'image/jpeg';
}

String _resolveWebPhotoName(XFile photo, String mimeType) {
  final name = photo.name.trim();
  if (name.isNotEmpty) return name;

  final extension = switch (mimeType) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    'image/gif' => 'gif',
    'image/heic' || 'image/heif' => 'heic',
    _ => 'jpg',
  };
  return 'camera_${DateTime.now().millisecondsSinceEpoch}.$extension';
}
