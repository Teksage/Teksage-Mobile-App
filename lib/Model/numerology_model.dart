/// POST /api/prediction/numerology response (snake_case, Spec B).
class NumerologyLetter {
  final String character;
  final int value;

  NumerologyLetter({required this.character, required this.value});

  factory NumerologyLetter.fromJson(Map<String, dynamic> json) => NumerologyLetter(
        character: json['character']?.toString() ?? '',
        value: (json['value'] as num?)?.toInt() ?? 0,
      );
}

class NumerologyWordBreakdown {
  final String token;
  final List<NumerologyLetter> letters;
  final int compoundSum;
  final int rootNumber;
  final String? ruler;
  final String? verdict;
  final String? verdictLabel;
  final String? compoundReading;

  NumerologyWordBreakdown({
    required this.token,
    required this.letters,
    required this.compoundSum,
    required this.rootNumber,
    this.ruler,
    this.verdict,
    this.verdictLabel,
    this.compoundReading,
  });

  factory NumerologyWordBreakdown.fromJson(Map<String, dynamic> json) =>
      NumerologyWordBreakdown(
        token: json['token']?.toString() ?? '',
        letters: ((json['letters'] as List?) ?? [])
            .map((e) => NumerologyLetter.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        compoundSum: (json['compound_sum'] as num?)?.toInt() ?? 0,
        rootNumber: (json['root_number'] as num?)?.toInt() ?? 0,
        ruler: json['ruler'] as String?,
        verdict: json['verdict'] as String?,
        verdictLabel: json['verdict_label'] as String?,
        compoundReading: json['compound_reading'] as String?,
      );
}

class NumerologyResult {
  final String mode;
  final bool languageFallback;
  final int compoundSum;
  final int rootNumber;
  final String? planetaryRuler;
  final String? verdict;
  final String? verdictLabel;
  final int? wrappedCompoundNumber;
  final String? rulerReading;
  final String? compoundReading;
  final int? birthDayNumber;
  final int? birthDayRoot;
  final String? birthDayRuler;
  final String? birthDayRulerReading;
  final String? birthDayCompoundReading;
  final List<NumerologyWordBreakdown> wordBreakdowns;

  NumerologyResult({
    required this.mode,
    required this.languageFallback,
    required this.compoundSum,
    required this.rootNumber,
    this.planetaryRuler,
    this.verdict,
    this.verdictLabel,
    this.wrappedCompoundNumber,
    this.rulerReading,
    this.compoundReading,
    this.birthDayNumber,
    this.birthDayRoot,
    this.birthDayRuler,
    this.birthDayRulerReading,
    this.birthDayCompoundReading,
    this.wordBreakdowns = const [],
  });

  bool get isEmpty => mode == 'EMPTY';

  factory NumerologyResult.fromJson(Map<String, dynamic> json) => NumerologyResult(
        mode: json['mode']?.toString() ?? 'EMPTY',
        languageFallback: json['language_fallback'] == true,
        compoundSum: (json['compound_sum'] as num?)?.toInt() ?? 0,
        rootNumber: (json['root_number'] as num?)?.toInt() ?? 0,
        planetaryRuler: json['planetary_ruler'] as String?,
        verdict: json['verdict'] as String?,
        verdictLabel: json['verdict_label'] as String?,
        wrappedCompoundNumber: (json['wrapped_compound_number'] as num?)?.toInt(),
        rulerReading: json['ruler_reading'] as String?,
        compoundReading: json['compound_reading'] as String?,
        birthDayNumber: (json['birth_day_number'] as num?)?.toInt(),
        birthDayRoot: (json['birth_day_root'] as num?)?.toInt(),
        birthDayRuler: json['birth_day_ruler'] as String?,
        birthDayRulerReading: json['birth_day_ruler_reading'] as String?,
        birthDayCompoundReading: json['birth_day_compound_reading'] as String?,
        wordBreakdowns: ((json['word_breakdowns'] as List?) ?? [])
            .map((e) => NumerologyWordBreakdown.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class NumerologyHistoryItem {
  final String input;
  final NumerologyResult result;

  NumerologyHistoryItem(this.input, this.result);
}
