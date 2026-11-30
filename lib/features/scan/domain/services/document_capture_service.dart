export 'document_capture_service_contract.dart';
export 'document_capture_service_stub.dart'
    if (dart.library.io) 'document_capture_service_io.dart'
    if (dart.library.html) 'document_capture_service_web.dart';
