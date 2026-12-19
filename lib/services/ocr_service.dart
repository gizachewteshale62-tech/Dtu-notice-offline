import 'package:flutter/services.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

import '../models/model_status.dart';
import '../models/ocr_language.dart';

/// Offline OCR wrapper around `flutter_tesseract_ocr`.
///
/// Note: `flutter_tesseract_ocr` is isolated here so that if a newer Android
/// Gradle plugin ever requires switching to its maintained successor
/// `tesseract_ocr`, only this file needs updating.
class OcrService {
  const OcrService();

  static const String _tessdataDir = 'assets/tessdata';

  /// Extracts text from an image file using `amh+eng`, `amh`, or `eng`.
  Future<String> extractText({
    required String imagePath,
    required OcrLanguage language,
    String pageSegMode = '6',
  }) async {
    final text = await FlutterTesseractOcr.extractText(
      imagePath,
      language: language.code,
      args: <String, String>{
        'psm': pageSegMode,
        'preserve_interword_spaces': '1',
      },
    );
    return text.trim();
  }

  /// Checks whether `amh.traineddata` and `eng.traineddata` are bundled inside
  /// `assets/tessdata/` and reports their size for the Models status screen.
  Future<List<ModelStatus>> inspectTessdataAssets() async {
    final checks = <({String fileName, String label})>[
      (fileName: 'amh.traineddata', label: 'Tesseract Amharic (amh)'),
      (fileName: 'eng.traineddata', label: 'Tesseract English (eng)'),
    ];

    final results = <ModelStatus>[];
    for (final item in checks) {
      final assetPath = '$_tessdataDir/${item.fileName}';
      try {
        final data = await rootBundle.load(assetPath);
        results.add(
          ModelStatus(
            name: item.label,
            category: 'Offline OCR',
            location: assetPath,
            isReady: data.lengthInBytes > 0,
            sizeBytes: data.lengthInBytes,
            detail: 'Bundled and ready for on-device OCR.',
          ),
        );
      } catch (_) {
        results.add(
          ModelStatus(
            name: item.label,
            category: 'Offline OCR',
            location: assetPath,
            isReady: false,
            detail:
                'Missing from assets/tessdata/. Add ${item.fileName} and rebuild.',
          ),
        );
      }
    }

    return results;
  }
}
