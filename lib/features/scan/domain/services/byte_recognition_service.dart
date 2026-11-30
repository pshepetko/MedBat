export 'byte_recognition_service_contract.dart';
export 'byte_recognition_service_stub.dart'
    if (dart.library.io) 'byte_recognition_service_io.dart'
    if (dart.library.html) 'byte_recognition_service_web.dart'
    if (dart.library.js_interop) 'byte_recognition_service_web.dart';
export 'byte_recognition_service_registration_stub.dart'
    if (dart.library.io) 'byte_recognition_service_registration_io.dart'
    if (dart.library.html) 'byte_recognition_service_registration_web.dart'
    if (dart.library.js_interop) 'byte_recognition_service_registration_web.dart';
