enum RecognitionMode {
  auto('auto'),
  visionOnly('vision_only'),
  ocrOnly('ocr_only');

  const RecognitionMode(this.storageValue);

  final String storageValue;

  static RecognitionMode fromStorage(String? value) {
    switch (value) {
      case 'vision_only':
        return visionOnly;
      case 'ocr_only':
        return ocrOnly;
      default:
        return auto;
    }
  }
}
