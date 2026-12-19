import 'package:dtu_notice_offline/services/dtu_glossary.dart';
import 'package:dtu_notice_offline/services/translation/offline_translation_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DtuGlossary', () {
    test('translates Amharic academic notice phrases to English', () {
      final result = DtuGlossary.apply(
        'ደብረ ታቦር ዩኒቨርሲቲ - አስቸኳይ ማስታወቂያ ለተማሪዎች',
        direction: TranslationDirection.amhToEng,
      );

      expect(result.text, contains('Debre Tabor University'));
      expect(result.text, contains('Urgent Notice'));
      expect(result.matchedPairs, isNotEmpty);
    });

    test('translates English academic terms to Amharic', () {
      final result = DtuGlossary.apply(
        'Final Exam deadline at Debre Tabor University Registrar',
        direction: TranslationDirection.engToAmh,
      );

      expect(result.text, contains('የማጠቃለያ ፈተና'));
      expect(result.text, contains('የመጨረሻ ቀን'));
      expect(result.text, contains('ደብረ ታቦር ዩኒቨርሲቲ'));
      expect(result.text, contains('ሬጅስትራር'));
    });
  });
}
