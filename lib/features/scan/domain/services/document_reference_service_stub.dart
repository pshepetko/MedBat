import 'package:healthwithme/core/data/local/app_database.dart';
import 'package:healthwithme/features/records/domain/entity/encounter/encounter.dart';

class DocumentReferenceService {
  DocumentReferenceService(
    Object? database,
    Object? pdfGenerationService,
    Object? pathResolver,
  );

  Future<void> deleteDocumentReferences({
    required String sourceId,
    required String encounterId,
  }) async {}

  Future<List<String>> saveGroupedDocumentsAsFhirRecords({
    required List<String> filePaths,
    required String patientId,
    Encounter? encounter,
    required String sourceId,
    String? title,
  }) async {
    return const [];
  }

  Future<List<FhirResourceLocalDto>> getAllDocumentReferences({
    String? sourceId,
  }) async {
    return const [];
  }

  Future<List<FhirResourceLocalDto>> getDocumentReferencesForEncounter({
    required String encounterId,
    String? sourceId,
  }) async {
    return const [];
  }

  Future<void> linkDocumentReferenceToEncounter({
    required String documentReferenceResourceId,
    required String encounterId,
    String? sourceId,
  }) async {}
}
