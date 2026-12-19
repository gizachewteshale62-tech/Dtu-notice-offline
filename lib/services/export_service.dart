import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'ics_exporter.dart';

/// Handles offline `.txt` and UTF-8 `.ics` file creation and OS share sheets.
class ExportService {
  const ExportService();

  String _safeFileStem(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (cleaned.isEmpty) {
      return 'dtu_notice_${DateTime.now().millisecondsSinceEpoch}';
    }
    return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
  }

  /// Writes a UTF-8 `.txt` file containing notice text and opens the share sheet.
  Future<File> exportAndShareTxt({
    required String fileStem,
    required String content,
    String? subject,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, '${_safeFileStem(fileStem)}.txt'));
    await file.writeAsBytes(utf8.encode(content), flush: true);

    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'text/plain')],
      subject: subject ?? 'DTU Notice (TXT)',
    );
    return file;
  }

  /// Writes a UTF-8 `.ics` calendar file and opens the share sheet.
  Future<File> exportAndShareIcs({
    required String summary,
    required String description,
    required DateTime startLocal,
    DateTime? endLocal,
    String location = 'Debre Tabor University',
  }) async {
    final ics = IcsExporter.buildEventIcs(
      summary: summary,
      description: description,
      startLocal: startLocal,
      endLocal: endLocal,
      location: location,
    );

    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, '${_safeFileStem(summary)}.ics'));
    await file.writeAsBytes(IcsExporter.encodeUtf8(ics), flush: true);

    await Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'text/calendar')],
      subject: summary,
    );
    return file;
  }
}
