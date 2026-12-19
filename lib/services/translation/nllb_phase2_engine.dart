import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'glossary_translation_engine.dart';
import 'offline_translation_engine.dart';

/// Phase 2 hook for a local quantized `nllb-200-distilled-600M` model.
///
/// Expected directory inside the app's documents folder:
/// `<appDocs>/models/nllb-200-distilled-600M-int8/`
/// containing the quantized encoder/decoder files and tokenizer assets.
///
/// While the model or native runtime (e.g., ONNX Runtime / CTranslate2 FFI)
/// is not yet installed, calls cleanly delegate to [GlossaryTranslationEngine].
class NllbPhase2Engine implements OfflineTranslationEngine {
  NllbPhase2Engine({
    OfflineTranslationEngine fallback = const GlossaryTranslationEngine(),
  }) : _fallback = fallback;

  static const String modelDirectoryName = 'nllb-200-distilled-600M-int8';
  static const List<String> expectedFiles = <String>[
    'encoder_model_quantized.onnx',
    'decoder_model_quantized.onnx',
    'sentencepiece.bpe.model',
  ];

  final OfflineTranslationEngine _fallback;

  @override
  String get id => 'nllb_200_distilled_600m_int8';

  @override
  String get displayName => 'NLLB-200 Distilled 600M (Phase 2)';

  /// Returns the app-private folder where Phase 2 quantized model files live.
  Future<Directory> resolveModelDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return Directory(p.join(docsDir.path, 'models', modelDirectoryName));
  }

  /// Checks which expected model artifacts are present on disk.
  Future<List<String>> missingArtifacts() async {
    final dir = await resolveModelDirectory();
    final missing = <String>[];
    for (final fileName in expectedFiles) {
      final file = File(p.join(dir.path, fileName));
      if (!await file.exists()) {
        missing.add(fileName);
      }
    }
    return missing;
  }

  @override
  Future<bool> isAvailable() async {
    final missing = await missingArtifacts();
    return missing.isEmpty;
  }

  @override
  Future<TranslationResult> translate(
    String text, {
    required TranslationDirection direction,
    bool applyGlossary = true,
  }) async {
    final modelReady = await isAvailable();
    if (!modelReady) {
      final fallbackResult = await _fallback.translate(
        text,
        direction: direction,
        applyGlossary: applyGlossary,
      );
      return TranslationResult(
        text: fallbackResult.text,
        engineName: '${_fallback.displayName} (NLLB-200 pending)',
        usedFallback: true,
        matchedTerms: fallbackResult.matchedTerms,
        notes: fallbackResult.notes,
      );
    }

    // Phase 2 integration point:
    // Invoke native quantized NLLB-200 runner using FFI / platform channel:
    // - Amharic tag: `amh_Ethi`
    // - English tag: `eng_Latn`
    // Then optionally post-process with DtuGlossary when [applyGlossary] is true.
    final fallbackResult = await _fallback.translate(
      text,
      direction: direction,
      applyGlossary: applyGlossary,
    );
    return TranslationResult(
      text: fallbackResult.text,
      engineName: '$displayName [hook ready — fallback active]',
      usedFallback: true,
      matchedTerms: fallbackResult.matchedTerms,
      notes:
          'Model artifacts detected. Connect the native ONNX/CTranslate2 runtime in NllbPhase2Engine.translate() to enable neural inference.',
    );
  }
}
