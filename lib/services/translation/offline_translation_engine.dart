/// Translation direction between Amharic and English.
enum TranslationDirection {
  amhToEng('amh', 'eng', 'Amharic → English'),
  engToAmh('eng', 'amh', 'English → Amharic');

  const TranslationDirection(this.sourceCode, this.targetCode, this.label);

  final String sourceCode;
  final String targetCode;
  final String label;
}

/// Output produced by an [OfflineTranslationEngine].
class TranslationResult {
  const TranslationResult({
    required this.text,
    required this.engineName,
    required this.usedFallback,
    required this.matchedTerms,
    this.notes,
  });

  final String text;
  final String engineName;
  final bool usedFallback;
  final List<String> matchedTerms;
  final String? notes;
}

/// Contract for offline translation engines.
///
/// Phase 1 ships with [GlossaryTranslationEngine] so the app works fully
/// offline with zero heavy runtime dependencies. Phase 2 can drop in
/// [NllbPhase2Engine] backed by a local quantized `nllb-200-distilled-600M`
/// model (e.g., ONNX Runtime / CTranslate2 / llama-style local runner).
abstract interface class OfflineTranslationEngine {
  String get id;
  String get displayName;

  /// Whether the backing model/data is installed and ready to run offline.
  Future<bool> isAvailable();

  /// Translates [text] offline using the requested [direction].
  Future<TranslationResult> translate(
    String text, {
    required TranslationDirection direction,
    bool applyGlossary = true,
  });
}
