# DTU Notice Offline (Phase 1)

Standalone offline-first Flutter Android project for Debre Tabor University notices (`edu.dtu.notice_translator_offline` / `DTU Notice Offline`), designed to install **side by side** with your existing online Android app.

> **Do not touch `C:\Users\PC\Desktop\noticetranslatorAI`** — this project is completely isolated.

## Included in Phase 1
- **Material 3 UI**: `Scan OCR`, `Text`, and `History` tabs plus a `Models` status screen.
- **Offline OCR pipeline (`lib/services/ocr_service.dart`, `image_preprocessor.dart`)**:
  - `image_picker` (camera & gallery)
  - `image` preprocessing (`0°/90°/180°/270°` rotation, contrast slider, grayscale toggle)
  - `flutter_tesseract_ocr` configured for `amh+eng`, `amh`, and `eng`
  - `assets/tessdata_config.json` + `assets/tessdata/` ready for `amh.traineddata` and `eng.traineddata`
- **Offline pure-Dart utilities**:
  - Bidirectional **DTU Academic Glossary** toggle (`lib/services/dtu_glossary.dart`)
  - Exact JDN **Ethiopian ↔ Gregorian** date and **EAT ↔ Ethiopian local clock** converter (`lib/services/ethiopian_calendar.dart`)
  - **UTF-8 `.ics`** RFC 5545 calendar export (`lib/services/ics_exporter.dart`)
  - **`.txt` export/share** (`path_provider` + `share_plus`)
  - **Saved History** (`shared_preferences`)
- **Translation architecture (`lib/services/translation/`)**:
  - `OfflineTranslationEngine` interface
  - `GlossaryTranslationEngine` fallback (active in Phase 1)
  - `NllbPhase2Engine` hook for a local quantized `nllb-200-distilled-600M` model in Phase 2

## Finish setup once Flutter SDK is installed

1. Install Flutter `3.50.3` stable into `C:\src\flutter`:
   - Download `https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.3-stable.zip` (~1.87 GB, SHA256: `83e0f5179acbef95a2f01db609753820296834fb7b4e15907a425726fb9963b3`)
   - Extract so `C:\src\flutter\bin\flutter.bat` exists.
2. Add `C:\src\flutter\bin` to your User `PATH`:
   ```powershell
   $p = [Environment]::GetEnvironmentVariable("Path", "User")
   if ($p -notlike "*C:\src\flutter\bin*") {
       [Environment]::SetEnvironmentVariable("Path", "$p;C:\src\flutter\bin", "User")
   }
   ```
3. Generate the Android wrapper matching your Flutter version (this preserves existing `lib/`, `pubspec.yaml`, `assets/`, and `test/`):
   ```powershell
   cd C:\Users\PC\Desktop\dtu_notice_offline
   flutter --version
   flutter create --platforms=android --org edu.dtu --project-name dtu_notice_offline .
   ```
4. Set the side-by-side Android ID and app label (see `android_config/README.md`):
   - `applicationId` / `namespace`: `edu.dtu.notice_translator_offline`
   - `android:label`: `DTU Notice Offline`
5. Add `amh.traineddata` and `eng.traineddata` into `assets/tessdata/` (see `assets/tessdata/README.md`).
6. Run verification:
   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   ```

> **Note on `flutter_tesseract_ocr`:** On pub.dev, `flutter_tesseract_ocr` is discontinued and replaced by `tesseract_ocr`. The plugin call is isolated inside `lib/services/ocr_service.dart` so you can switch cleanly if modern AGP/Gradle flags any incompatibility on Flutter 3.50.3.
