import 'package:healthwithme/features/scan/domain/entity/document_bytes_input.dart';

class ByteSessionStore {
  ByteSessionStore._();

  static final Map<String, List<DocumentBytesInput>> _sessions = {};

  static void put(String sessionId, List<DocumentBytesInput> documents) {
    _sessions[sessionId] = List<DocumentBytesInput>.unmodifiable(documents);
  }

  static List<DocumentBytesInput>? get(String sessionId) => _sessions[sessionId];

  static bool hasBytes(String sessionId) =>
      _sessions[sessionId]?.isNotEmpty ?? false;

  static int count(String sessionId) => _sessions[sessionId]?.length ?? 0;

  static void remove(String sessionId) {
    _sessions.remove(sessionId);
  }

  static void clear() {
    _sessions.clear();
  }
}
