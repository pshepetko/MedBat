import 'package:healthwithme/features/scan/domain/services/document_capture_service_contract.dart';

class DocumentCaptureServiceStub implements DocumentCaptureService {
  const DocumentCaptureServiceStub();

  @override
  bool get isSupported => false;

  @override
  Future<String?> capturePdf({int maxPages = 4}) async {
    return null;
  }

  @override
  Future<List<String>> captureImages({int maxPages = 4}) async {
    return const [];
  }

  @override
  Future<List<String>> captureDefault({int maxPages = 4}) async {
    return const [];
  }
}

DocumentCaptureService createDocumentCaptureService() =>
    const DocumentCaptureServiceStub();
