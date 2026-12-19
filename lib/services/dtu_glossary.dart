import 'translation/offline_translation_engine.dart';

/// A single bidirectional DTU academic notice term.
class GlossaryTerm {
  const GlossaryTerm({
    required this.amharic,
    required this.english,
    required this.category,
  });

  final String amharic;
  final String english;
  final String category;
}

/// Output from applying the bidirectional DTU Academic Glossary.
class GlossaryMatchResult {
  const GlossaryMatchResult({
    required this.text,
    required this.matchedPairs,
  });

  final String text;
  final List<String> matchedPairs;
}

/// Built-in offline Debre Tabor University (DTU) academic glossary.
class DtuGlossary {
  DtuGlossary._();

  static const List<GlossaryTerm> terms = <GlossaryTerm>[
    GlossaryTerm(
      amharic: 'ደብረ ታቦር ዩኒቨርሲቲ',
      english: 'Debre Tabor University',
      category: 'Institution',
    ),
    GlossaryTerm(
      amharic: 'የሬጅስትራር እና አሉምናይ ዳይሬክቶሬት',
      english: 'Registrar and Alumni Directorate',
      category: 'Offices',
    ),
    GlossaryTerm(
      amharic: 'ሬጅስትራር',
      english: 'Registrar',
      category: 'Offices',
    ),
    GlossaryTerm(
      amharic: 'የተማሪዎች አገልግሎት',
      english: 'Student Services',
      category: 'Offices',
    ),
    GlossaryTerm(
      amharic: 'ማስታወቂያ',
      english: 'Notice',
      category: 'General',
    ),
    GlossaryTerm(
      amharic: 'አስቸኳይ ማስታወቂያ',
      english: 'Urgent Notice',
      category: 'General',
    ),
    GlossaryTerm(
      amharic: 'የመጀመሪያ ሴሚስተር',
      english: 'First Semester',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'ሁለተኛ ሴሚስተር',
      english: 'Second Semester',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'ሴሚስተር',
      english: 'Semester',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'የትምህርት ዘመን',
      english: 'Academic Year',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'ምዝገባ',
      english: 'Registration',
      category: 'Enrollment',
    ),
    GlossaryTerm(
      amharic: 'የምዝገባ ቀን',
      english: 'Registration Date',
      category: 'Enrollment',
    ),
    GlossaryTerm(
      amharic: 'የመጨረሻ ቀን',
      english: 'Deadline',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'ማጠናቀቂያ ቀን',
      english: 'Submission Deadline',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'የኮርስ መጨመርና መቀነስ',
      english: 'Course Add and Drop',
      category: 'Enrollment',
    ),
    GlossaryTerm(
      amharic: 'የማጠቃለያ ፈተና',
      english: 'Final Exam',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'የመካከለኛ ፈተና',
      english: 'Midterm Exam',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'ፈተና',
      english: 'Exam',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'የፈተና ፕሮግራም',
      english: 'Exam Schedule',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'ድጋሚ ፈተና',
      english: 'Re-exam',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'የማሟያ ፈተና',
      english: 'Makeup Exam',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'ውጤት',
      english: 'Grade',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'ቅሬታ ማቅረቢያ',
      english: 'Grade Appeal',
      category: 'Examinations',
    ),
    GlossaryTerm(
      amharic: 'ክፍለ ጊዜ',
      english: 'Class Session',
      category: 'Academic',
    ),
    GlossaryTerm(
      amharic: 'ዲፓርትመንት',
      english: 'Department',
      category: 'Structure',
    ),
    GlossaryTerm(
      amharic: 'ትምህርት ክፍል',
      english: 'Academic Department',
      category: 'Structure',
    ),
    GlossaryTerm(
      amharic: 'ፋኩልቲ',
      english: 'Faculty',
      category: 'Structure',
    ),
    GlossaryTerm(
      amharic: 'ኮሌጅ',
      english: 'College',
      category: 'Structure',
    ),
    GlossaryTerm(
      amharic: 'ዶርሚተሪ',
      english: 'Dormitory',
      category: 'Campus Life',
    ),
    GlossaryTerm(
      amharic: 'መኝታ ክፍል',
      english: 'Dormitory Room',
      category: 'Campus Life',
    ),
    GlossaryTerm(
      amharic: 'ካፌቴሪያ',
      english: 'Cafeteria',
      category: 'Campus Life',
    ),
    GlossaryTerm(
      amharic: 'ቤተ መጽሐፍት',
      english: 'Library',
      category: 'Campus Life',
    ),
    GlossaryTerm(
      amharic: 'ክሊራንስ',
      english: 'Clearance',
      category: 'Administration',
    ),
    GlossaryTerm(
      amharic: 'መታወቂያ',
      english: 'Student ID',
      category: 'Administration',
    ),
    GlossaryTerm(
      amharic: 'ምረቃ',
      english: 'Graduation',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'ተመራቂ ተማሪዎች',
      english: 'Graduating Students',
      category: 'Academic Calendar',
    ),
    GlossaryTerm(
      amharic: 'የጥናት ጽሑፍ',
      english: 'Research Thesis',
      category: 'Academic',
    ),
    GlossaryTerm(
      amharic: 'ስኮላርሺፕ',
      english: 'Scholarship',
      category: 'Administration',
    ),
    GlossaryTerm(
      amharic: 'ስብሰባ',
      english: 'Meeting',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'ቦታ',
      english: 'Venue',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'ሰዓት',
      english: 'Time',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'ቀን',
      english: 'Date',
      category: 'Schedule',
    ),
    GlossaryTerm(
      amharic: 'ተማሪዎች',
      english: 'Students',
      category: 'People',
    ),
    GlossaryTerm(
      amharic: 'መምህራን',
      english: 'Instructors',
      category: 'People',
    ),
    GlossaryTerm(
      amharic: 'የኮስት ሼሪንግ',
      english: 'Cost Sharing',
      category: 'Administration',
    ),
    GlossaryTerm(
      amharic: 'ትራንስክሪፕት',
      english: 'Transcript',
      category: 'Administration',
    ),
    GlossaryTerm(
      amharic: 'በጠዋት',
      english: 'in the morning',
      category: 'Time',
    ),
    GlossaryTerm(
      amharic: 'ከሰዓት',
      english: 'in the afternoon',
      category: 'Time',
    ),
  ];

  /// Replaces recognized glossary phrases using longest-match-first ordering.
  static GlossaryMatchResult apply(
    String input, {
    required TranslationDirection direction,
  }) {
    if (input.trim().isEmpty) {
      return const GlossaryMatchResult(text: '', matchedPairs: <String>[]);
    }

    final sortedTerms = List<GlossaryTerm>.from(terms)
      ..sort((a, b) {
        final aLen = direction == TranslationDirection.amhToEng
            ? a.amharic.length
            : a.english.length;
        final bLen = direction == TranslationDirection.amhToEng
            ? b.amharic.length
            : b.english.length;
        return bLen.compareTo(aLen);
      });

    var output = input;
    final matched = <String>[];

    for (final term in sortedTerms) {
      if (direction == TranslationDirection.amhToEng) {
        if (output.contains(term.amharic)) {
          output = output.replaceAll(term.amharic, term.english);
          matched.add('${term.amharic} → ${term.english}');
        }
      } else {
        final pattern = RegExp(
          '\\b${RegExp.escape(term.english)}\\b',
          caseSensitive: false,
        );
        if (pattern.hasMatch(output)) {
          output = output.replaceAll(pattern, term.amharic);
          matched.add('${term.english} → ${term.amharic}');
        }
      }
    }

    return GlossaryMatchResult(text: output, matchedPairs: matched);
  }
}
