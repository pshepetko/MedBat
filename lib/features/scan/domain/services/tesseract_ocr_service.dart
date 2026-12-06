export 'tesseract_ocr_service_contract.dart';
export 'tesseract_ocr_service_stub.dart'
    if (dart.library.html) 'tesseract_ocr_service_web.dart'
    if (dart.library.js_interop) 'tesseract_ocr_service_web.dart';
