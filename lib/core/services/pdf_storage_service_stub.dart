class PdfStorageService {
  PdfStorageService(Object? pathResolver);

  Future<String?> savePdfToStorage({
    required String sourcePdfPath,
    String? customFileName,
  }) async {
    return null;
  }

  Future<List<String>> getSavedPdfs() async {
    return const [];
  }

  Future<bool> deletePdf(String pdfPath) async {
    return false;
  }

  Future<Map<String, dynamic>> getPdfInfo(String pdfPath) async {
    return const {};
  }
}
