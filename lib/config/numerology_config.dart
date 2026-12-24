/// Which input box the user picked: a name, or a date of birth / number.
enum NumerologyInputKind { name, dobNumber }

/// Problem found in a typed date (see [NumerologyConfig.validateDate]).
enum NumerologyDateIssue { month, day }

/// Numerology input rules — mirrors backend validation (Spec B).
class NumerologyConfig {
  static const int maxLength = 120;
  static const int historyLimit = 5;

  /// Earliest year offered by the calendar picker (typed text is never range-checked).
  static const int minYear = 1900;
  static const Duration cancelReveal = Duration(seconds: 2);

  static final RegExp disallowedChars = RegExp(r'[^A-Za-z0-9\s.\-/]');
  static final RegExp _dateDmy =
      RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})$');
  static final RegExp _dateYmd =
      RegExp(r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})$');

  /// Format hints — not translated (brand name / date pattern).
  static const Map<NumerologyInputKind, String> placeholders = {
    NumerologyInputKind.name: 'Teksage',
    NumerologyInputKind.dobNumber: 'dd/mm/yyyy',
  };

  /// Analyzer sample inputs (not translated).
  static const List<(String, NumerologyInputKind)> samples = [
    ('Teksage', NumerologyInputKind.name),
    ('17/10/1931', NumerologyInputKind.dobNumber),
    ('41', NumerologyInputKind.dobNumber),
    ('500', NumerologyInputKind.dobNumber),
  ];

  static String sanitize(String raw) {
    final cleaned = raw.replaceAll(disallowedChars, '');
    return cleaned.length > maxLength
        ? cleaned.substring(0, maxLength)
        : cleaned;
  }

  /// Checks the month and day of text written as a full date (dd/mm/yyyy or yyyy-mm-dd), so
  /// `24/13/2026` or `31/02/1990` are caught before they are read as three separate numbers.
  /// Anything else (`49-65`, `500`, a partial date) is not date-shaped and goes to the engine as is.
  static NumerologyDateIssue? validateDate(String raw) {
    final text = raw.trim();
    final dmy = _dateDmy.firstMatch(text);
    final ymd = dmy == null ? _dateYmd.firstMatch(text) : null;
    if (dmy == null && ymd == null) return null;

    final day = int.parse((dmy ?? ymd!)[dmy != null ? 1 : 3]!);
    final month = int.parse((dmy ?? ymd!)[2]!);
    final year = int.parse((dmy ?? ymd!)[dmy != null ? 3 : 1]!);
    if (month < 1 || month > 12) return NumerologyDateIssue.month;
    return day < 1 || day > DateTime.utc(year, month + 1, 0).day
        ? NumerologyDateIssue.day
        : null;
  }

  /// Profile date (`yyyy-mm-dd`, optionally with a time part) → `dd/mm/yyyy`; other text is kept.
  static String displayDateFromProfile(String raw) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
    return match == null ? raw.trim() : '${match[3]}/${match[2]}/${match[1]}';
  }

  /// Picker result → `dd/mm/yyyy`.
  static String formatDisplayDate(DateTime date) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(date.day)}/${pad(date.month)}/${date.year}';
  }
}
