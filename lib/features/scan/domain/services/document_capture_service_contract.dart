abstract interface class DocumentCaptureService {
  bool get isSupported;

  Future<String?> capturePdf({int maxPages = 4});

  Future<List<String>> captureImages({int maxPages = 4});

  Future<List<String>> captureDefault({int maxPages = 4});
}
