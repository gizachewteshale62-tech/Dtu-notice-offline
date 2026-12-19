# Tesseract Language Data (`assets/tessdata/`)

Place these two official trained data files inside this folder before building the APK:

- `amh.traineddata` (Amharic)
- `eng.traineddata` (English)

Recommended source (`tessdata_fast` for smaller APK & faster mobile inference):
- https://github.com/tesseract-ocr/tessdata_fast/raw/main/amh.traineddata
- https://github.com/tesseract-ocr/tessdata_fast/raw/main/eng.traineddata

After placing both files here, `assets/tessdata_config.json` already registers both for `flutter_tesseract_ocr` (`amh+eng`, `amh`, and `eng`), and `pubspec.yaml` bundles `assets/tessdata/`.

Check live presence at runtime in the app's **Models** status screen.
