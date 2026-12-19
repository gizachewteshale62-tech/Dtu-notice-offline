import 'dart:convert';

/// Generates RFC 5545 compliant UTF-8 `.ics` calendar files offline.
class IcsExporter {
  IcsExporter._();

  /// Builds a UTF-8 `.ics` payload for a single DTU notice event.
  static String buildEventIcs({
    required String summary,
    required String description,
    required DateTime startLocal,
    DateTime? endLocal,
    String location = 'Debre Tabor University',
    String? uid,
  }) {
    final effectiveEnd = endLocal ?? startLocal.add(const Duration(hours: 1));
    final effectiveUid =
        uid ?? 'dtu-notice-${startLocal.millisecondsSinceEpoch}@edu.dtu.offline';
    final nowUtc = DateTime.now().toUtc();

    final lines = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//DTU Notice Offline//edu.dtu.notice_translator_offline//EN',
      'CALSCALE:GREGORIAN',
      'METHOD:PUBLISH',
      'BEGIN:VEVENT',
      'UID:${_escapeText(effectiveUid)}',
      'DTSTAMP:${_formatUtc(nowUtc)}',
      'DTSTART:${_formatLocal(startLocal)}',
      'DTEND:${_formatLocal(effectiveEnd)}',
      'SUMMARY:${_escapeText(summary)}',
      'DESCRIPTION:${_escapeText(description)}',
      'LOCATION:${_escapeText(location)}',
      'END:VEVENT',
      'END:VCALENDAR',
    ];

    final folded = lines.expand(_foldUtf8Line).join('\r\n');
    return '$folded\r\n';
  }

  /// Encodes the generated `.ics` string strictly as UTF-8 bytes.
  static List<int> encodeUtf8(String icsContent) => utf8.encode(icsContent);

  static String _escapeText(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll('\r\n', '\\n')
      .replaceAll('\n', '\\n')
      .replaceAll('\r', '\\n')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,');

  static String _formatUtc(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}'
      '${dt.month.toString().padLeft(2, '0')}'
      '${dt.day.toString().padLeft(2, '0')}T'
      '${dt.hour.toString().padLeft(2, '0')}'
      '${dt.minute.toString().padLeft(2, '0')}'
      '${dt.second.toString().padLeft(2, '0')}Z';

  static String _formatLocal(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}'
      '${dt.month.toString().padLeft(2, '0')}'
      '${dt.day.toString().padLeft(2, '0')}T'
      '${dt.hour.toString().padLeft(2, '0')}'
      '${dt.minute.toString().padLeft(2, '0')}'
      '${dt.second.toString().padLeft(2, '0')}';

  /// Folds lines at 75 UTF-8 octets per RFC 5545 Section 3.1.
  static List<String> _foldUtf8Line(String line) {
    final runes = line.runes.toList(growable: false);
    if (utf8.encode(line).length <= 75) return <String>[line];

    final chunks = <String>[];
    final buffer = StringBuffer();
    var byteCount = 0;

    for (final rune in runes) {
      final char = String.fromCharCode(rune);
      final charBytes = utf8.encode(char).length;
      final limit = chunks.isEmpty ? 75 : 74;

      if (byteCount + charBytes > limit && buffer.isNotEmpty) {
        chunks.add(chunks.isEmpty ? buffer.toString() : ' ${buffer.toString()}');
        buffer.clear();
        byteCount = 0;
      }

      buffer.write(char);
      byteCount += charBytes;
    }

    if (buffer.isNotEmpty) {
      chunks.add(chunks.isEmpty ? buffer.toString() : ' ${buffer.toString()}');
    }

    return chunks;
  }
}
