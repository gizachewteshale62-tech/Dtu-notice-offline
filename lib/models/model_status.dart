/// Availability metadata for an offline OCR or translation model artifact.
class ModelStatus {
  const ModelStatus({
    required this.name,
    required this.category,
    required this.location,
    required this.isReady,
    required this.detail,
    this.sizeBytes,
  });

  final String name;
  final String category;
  final String location;
  final bool isReady;
  final String detail;
  final int? sizeBytes;

  String get formattedSize {
    final bytes = sizeBytes;
    if (bytes == null) return 'Not installed';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
