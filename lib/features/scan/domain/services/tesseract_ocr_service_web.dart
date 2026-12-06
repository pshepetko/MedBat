import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:medbat/features/scan/domain/services/tesseract_ocr_service_contract.dart';
import 'package:web/web.dart' as web;

const String _defaultLibraryUrl =
    'https://cdn.jsdelivr.net/npm/tesseract.js@5.1.1/dist/tesseract.min.js';
const String _defaultLangPath = 'https://tessdata.projectnaptha.com/4.0.0';
const int _lstmOnly = 1;

extension type _TesseractGlobal(JSObject _) implements JSObject {
  external JSPromise<_TesseractWorker> createWorker(
    JSString languages,
    JSNumber oem,
    JSObject options,
  );
}

extension type _TesseractWorker._(JSObject _) implements JSObject {
  external JSPromise<_TesseractResult> recognize(JSAny image);

  external JSPromise<JSAny?> terminate();
}

extension type _TesseractResult._(JSObject _) implements JSObject {
  external _TesseractData get data;
}

extension type _TesseractData._(JSObject _) implements JSObject {
  external JSString get text;
}

TesseractOcrServiceContract createTesseractOcrService() =>
    TesseractOcrService();

class TesseractOcrService implements TesseractOcrServiceContract {
  TesseractOcrService({
    this.libraryUrl = _defaultLibraryUrl,
    this.langPath = _defaultLangPath,
  });

  final String libraryUrl;
  final String langPath;

  Future<void>? _loading;
  bool _loaded = false;

  @override
  bool get isSupported => true;

  @override
  Future<bool> isAvailable() async => isSupported;

  @override
  Future<String?> recognizeText(
    Uint8List bytes, {
    String languages = 'ukr',
  }) async {
    if (bytes.isEmpty) return null;

    _TesseractWorker? worker;
    try {
      worker = await _createWorker(languages);
      final result = await worker.recognize(bytes.toJS).toDart;
      final text = result.data.text.toDart.trim();
      return text.isEmpty ? null : text;
    } on TesseractOcrException {
      rethrow;
    } catch (error) {
      throw TesseractOcrException('recognizeText failed: $error');
    } finally {
      if (worker != null) {
        await _terminateWorker(worker);
      }
    }
  }

  Future<_TesseractWorker> _createWorker(String languages) async {
    await _ensureLibraryLoaded();

    final normalizedLanguages = _normalizeLanguages(languages);
    final options = <String, Object?>{'langPath': langPath}.jsify()! as JSObject;

    try {
      return await _tesseract
          .createWorker(normalizedLanguages.toJS, _lstmOnly.toJS, options)
          .toDart;
    } catch (error) {
      throw TesseractOcrException('createWorker failed: $error');
    }
  }

  Future<void> _terminateWorker(_TesseractWorker worker) async {
    try {
      await worker.terminate().toDart;
    } catch (_) {}
  }

  String _normalizeLanguages(String languages) {
    final normalized = languages
        .split('+')
        .map((language) => language.trim().toLowerCase())
        .where((language) => language.isNotEmpty)
        .join('+');
    return normalized.isEmpty ? 'ukr' : normalized;
  }

  _TesseractGlobal get _tesseract {
    final value = globalContext.getProperty<JSAny?>('Tesseract'.toJS);
    if (value.isUndefinedOrNull) {
      throw const TesseractOcrException('Tesseract.js is not loaded');
    }
    return _TesseractGlobal(value as JSObject);
  }

  Future<void> _ensureLibraryLoaded() {
    if (_loaded) return Future<void>.value();
    return _loading ??= _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    final existing = globalContext.getProperty<JSAny?>('Tesseract'.toJS);
    if (!existing.isUndefinedOrNull) {
      _loaded = true;
      return;
    }

    final parent = web.document.head ?? web.document.body;
    if (parent == null) {
      _loading = null;
      throw const TesseractOcrException('Document head/body is unavailable');
    }

    final script = web.document.createElement('script') as web.HTMLScriptElement
      ..src = libraryUrl
      ..async = true;

    final completer = Completer<void>();
    script.onload = ((web.Event _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS;
    script.onerror = ((web.Event _) {
      if (!completer.isCompleted) {
        completer.completeError(
          const TesseractOcrException('Failed to load Tesseract.js'),
        );
      }
    }).toJS;

    parent.appendChild(script);

    try {
      await completer.future;
    } catch (_) {
      script.remove();
      _loading = null;
      rethrow;
    }

    _loaded = true;
  }
}
