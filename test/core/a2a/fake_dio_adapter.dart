import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeAdapterHandler = Future<ResponseBody> Function(
  RequestOptions options,
);

/// Minimal [HttpClientAdapter] used to exercise Dio transports without sockets.
class FakeDioAdapter implements HttpClientAdapter {
  FakeDioAdapter(this.handler);

  final FakeAdapterHandler handler;

  int callCount = 0;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    callCount++;
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(String body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}
