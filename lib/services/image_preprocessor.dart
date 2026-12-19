import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pure-Dart image preprocessing powered by `package:image` before OCR.
class ImagePreprocessor {
  const ImagePreprocessor();

  static const List<int> supportedRotations = <int>[0, 90, 180, 270];

  /// Rotates by [rotationDegrees] (`0/90/180/270`), adjusts contrast,
  /// optionally converts to grayscale, and returns encoded PNG bytes.
  Uint8List processBytes(
    Uint8List sourceBytes, {
    int rotationDegrees = 0,
    double contrast = 1.0,
    bool grayscale = false,
  }) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode selected image file.');
    }

    var working = img.bakeOrientation(decoded);

    final normalizedRotation = ((rotationDegrees % 360) + 360) % 360;
    if (normalizedRotation != 0) {
      working = img.copyRotate(working, angle: normalizedRotation);
    }

    if (grayscale) {
      working = img.grayscale(working);
    }

    if ((contrast - 1.0).abs() > 0.01) {
      working = img.adjustColor(working, contrast: contrast);
    }

    return Uint8List.fromList(img.encodePng(working));
  }

  /// Writes preprocessed bytes to a temporary PNG file for Tesseract OCR.
  Future<File> writeTempPng(Uint8List pngBytes, {String tag = 'ocr'}) async {
    final tempDir = await getTemporaryDirectory();
    final outFile = File(
      p.join(
        tempDir.path,
        'dtu_${tag}_${DateTime.now().millisecondsSinceEpoch}.png',
      ),
    );
    await outFile.writeAsBytes(pngBytes, flush: true);
    return outFile;
  }
}
