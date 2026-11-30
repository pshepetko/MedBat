export 'local_file_access_stub.dart'
    if (dart.library.io) 'local_file_access_io.dart'
    if (dart.library.html) 'local_file_access_web.dart';
