import '../dtu_glossary.dart';
import 'offline_translation_engine.dart';

/// Phase 1 pure-Dart fallback translation engine using the DTU Academic Glossary.
class GlossaryTranslationEngine implements OfflineTranslationEngine {
  const GlossaryTranslationEngine();

  @override
  String get id => 'dtu_glossary_v1';

  @override
  String get displayName => 'DTU Glossary Fallback';

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<TranslationResult> translate(
    String text, {
    required TranslationDirection direction,
    bool applyGlossary = true,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return TranslationResult(
        text: '',
        engineName: displayName,
        usedFallback: true,
        matchedTerms: const <String>[],
        notes: 'Enter or scan notice text first.',
      );
    }

    if (!applyGlossary) {
      return TranslationResult(
        text: trimmed,
        engineName: displayName,
        usedFallback: true,
        matchedTerms: const <String>[],
        notes:
            'Glossary toggle is off. Full sentence translation activates in Phase 2 when local NLLB-200 is installed.',
      );
    }

    final result = DtuGlossary.apply(trimmed, direction: direction);
    final notes = result.matchedTerms.isEmpty
        ? 'No DTU glossary terms matched. Source text preserved verbatim until Phase 2 NLLB-200 is installed.'
        : 'Replaced ${result.matchedTerms.length} DTU academic term(s) offline. Remaining text is preserved until Phase 2 NLLB-200 is installed.';

    return TranslationResult(
      text: result.text,
      engineName: displayName,
      usedFallback: true,
      matchedTerms: result.matchedPairs,
      notes: notes,
    );
  }
}
