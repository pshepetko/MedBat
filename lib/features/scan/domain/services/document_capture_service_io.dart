import 'package:flutter_doc_scanner/flutter_doc_scanner.dart';
import 'package:healthwithme/features/scan/domain/services/document_capture_service_contract.dart';

class DocumentCaptureServiceIo implements DocumentCaptureService {
  const DocumentCaptureServiceIo();

  @override
  bool get isSupported => true;

  @override
  Future<String?> capturePdf({int maxPages = 4}) async {
    final result = await FlutterDocScanner().getScannedDocumentAsPdf(
      page: maxPages,
    );
    return result?.pdfUri;
  }

  @override
  Future<List<String>> captureImages({int maxPages = 4}) async {
    final result = await FlutterDocScanner().getScannedDocumentAsImages(
      page: maxPages,
    );
    return result?.images ?? const [];
  }

  @override
  Future<List<String>> captureDefault({int maxPages = 4}) async {
    final scannedResult = await FlutterDocScanner().getScanDocuments(
      page: maxPages,
    );

    if (scannedResult == null) {
      return const [];
    }

    List<String> documentPaths;

    if (scannedResult is List) {
      documentPaths = scannedResult.cast<String>();
    } else if (scannedResult is String) {
      if (scannedResult.contains('Failed') ||
          scannedResult.contains('Unknown')) {
        throw Exception('Default scanner error: $scannedResult');
      }
      documentPaths = [scannedResult];
    } else {
      documentPaths = [scannedResult.toString()];
    }

    return documentPaths
        .where((path) =>
            path.isNotEmpty &&
            !path.contains('Failed') &&
            !path.contains('Unknown'))
        .toList();
  }
}

DocumentCaptureService createDocumentCaptureService() =>
    const DocumentCaptureServiceIo();
