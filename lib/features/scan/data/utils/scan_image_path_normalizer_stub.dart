Future<T> withNormalizedScanImages<T>(
  List<String> imagePaths,
  Future<T> Function(List<String> normalizedPaths) run,
) {
  return run(imagePaths);
}
