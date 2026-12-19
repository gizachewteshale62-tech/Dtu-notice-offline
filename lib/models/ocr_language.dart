/// Supported Tesseract OCR language packs for DTU notices.
enum OcrLanguage {
  amhEng('amh+eng', 'Amharic + English'),
  amh('amh', 'Amharic only'),
  eng('eng', 'English only');

  const OcrLanguage(this.code, this.label);

  final String code;
  final String label;
}
