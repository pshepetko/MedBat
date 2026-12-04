import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageBytesNormalizer {
  const ImageBytesNormalizer._();

  static const int maxLongSide = 1600;
  static const int maxSkipBytes = 1024 * 1024;
  static const int jpegQuality = 80;

  static Future<Uint8List> normalize(Uint8List bytes) {
    if (bytes.isEmpty) return Future<Uint8List>.value(bytes);
    return compute(_normalizeSync, bytes);
  }

  static Uint8List _normalizeSync(Uint8List bytes) {
    img.Image? decoded;
    try {
      decoded = img.decodeImage(bytes);
    } catch (_) {
      return bytes;
    }

    if (decoded == null) return bytes;

    final longSide = decoded.width >= decoded.height
        ? decoded.width
        : decoded.height;

    if (bytes.length <= maxSkipBytes && longSide <= maxLongSide) {
      return bytes;
    }

    final output = longSide <= maxLongSide
        ? decoded
        : img.copyResize(
            decoded,
            width: decoded.width >= decoded.height
                ? maxLongSide
                : (decoded.width * maxLongSide / longSide).round(),
            height: decoded.width >= decoded.height
                ? (decoded.height * maxLongSide / longSide).round()
                : maxLongSide,
          );

    try {
      return Uint8List.fromList(img.encodeJpg(output, quality: jpegQuality));
    } catch (_) {
      return bytes;
    }
  }
}
