import 'package:flutter/foundation.dart';

class ScanLogBuffer extends ChangeNotifier {
  ScanLogBuffer._();

  static final ScanLogBuffer instance = ScanLogBuffer._();

  static const int _maxEntries = 500;

  final List<String> _entries = [];

  List<String> getAll() => List.unmodifiable(_entries);

  int get length => _entries.length;

  void log(String message) {
    debugPrint(message);
    _entries.add(message);
    if (_entries.length > _maxEntries) {
      _entries.removeAt(0);
    }
    notifyListeners();
  }

  Future<String> readPersistedLogs() async {
    return '';
  }

  Future<void> clearPersistedLogs() async {}

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}
