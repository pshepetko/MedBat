export 'scan_log_buffer_stub.dart'
    if (dart.library.io) 'scan_log_buffer_io.dart'
    if (dart.library.html) 'scan_log_buffer_web.dart';
