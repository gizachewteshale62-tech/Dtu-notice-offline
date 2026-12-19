/// Represents a saved OCR or translated notice stored locally in preferences.
class NoticeEntry {
  const NoticeEntry({
    required this.id,
    required this.title,
    required this.sourceText,
    required this.translatedText,
    required this.directionLabel,
    required this.ocrLanguageCode,
    required this.engineName,
    required this.createdAtIso,
  });

  final String id;
  final String title;
  final String sourceText;
  final String translatedText;
  final String directionLabel;
  final String ocrLanguageCode;
  final String engineName;
  final String createdAtIso;

  DateTime get createdAt =>
      DateTime.tryParse(createdAtIso) ?? DateTime.fromMillisecondsSinceEpoch(0);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'sourceText': sourceText,
        'translatedText': translatedText,
        'directionLabel': directionLabel,
        'ocrLanguageCode': ocrLanguageCode,
        'engineName': engineName,
        'createdAtIso': createdAtIso,
      };

  factory NoticeEntry.fromJson(Map<String, dynamic> json) => NoticeEntry(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? 'Untitled Notice',
        sourceText: (json['sourceText'] as String?) ?? '',
        translatedText: (json['translatedText'] as String?) ?? '',
        directionLabel: (json['directionLabel'] as String?) ?? 'amh -> eng',
        ocrLanguageCode: (json['ocrLanguageCode'] as String?) ?? 'amh+eng',
        engineName: (json['engineName'] as String?) ?? 'DTU Glossary Fallback',
        createdAtIso: (json['createdAtIso'] as String?) ??
            DateTime.now().toIso8601String(),
      );
}
