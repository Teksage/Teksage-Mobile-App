import 'package:astro_prompt/config/numerology_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the website test (`tests/numerology/numerology-input.test.ts`).
///
/// Only text written as a full date has its month and day checked. Other digit text is a plain
/// number and is decided by the Java engine, so it must never be blocked here.
void main() {
  group('sanitize — text the engine must receive unchanged', () {
    const passThrough = <String, String>{
      '41': 'plain number',
      '500': 'number above 108',
      '49-65': 'separated digits (engine reads them as a number)',
      '4.9.6.5': 'dotted digits',
      '17/10/1931': 'dd/mm/yyyy',
      '17-10-1931': 'dd-mm-yyyy',
      '17.10.1931': 'dd.mm.yyyy',
      '1931-10-17': 'yyyy-mm-dd',
      '12/05': 'partial date',
      '22/12/2099': 'future date',
      'W.V. PANNATH': 'name with initials',
    };
    passThrough.forEach((input, label) {
      test('keeps $label ("$input")', () {
        expect(NumerologyConfig.sanitize(input), input);
      });
    });
  });

  group('validateDate — valid or not date-shaped (no error)', () {
    const ok = <String, String>{
      '': 'empty box',
      '41': 'plain number',
      '500': 'number above 108',
      '49-65': 'separated digits',
      '4.9.6.5': 'dotted digits',
      '12/05': 'partial date',
      '17/10/31': 'two-digit year',
      'W.V. PANNATH': 'name',
      '17/10/1931': 'dd/mm/yyyy',
      '17-10-1931': 'dd-mm-yyyy',
      '17.10.1931': 'dd.mm.yyyy',
      '1931-10-17': 'yyyy-mm-dd',
      '7/3/1990': 'single-digit day and month',
      '29/02/2000': 'leap day in a leap year',
      '31/12/1990': '31 December',
      '22/12/2099': 'future date (not checked)',
    };
    ok.forEach((input, label) {
      test('accepts $label ("$input")', () {
        expect(NumerologyConfig.validateDate(input), isNull);
      });
    });
  });

  group('validateDate — impossible dates', () {
    const bad = <(String, NumerologyDateIssue, String)>[
      ('24/13/2026', NumerologyDateIssue.month, 'month 13 (the reported case)'),
      ('10/00/1990', NumerologyDateIssue.month, 'month 00'),
      ('10/99/1990', NumerologyDateIssue.month, 'month 99'),
      ('1990-13-10', NumerologyDateIssue.month, 'month 13, yyyy-mm-dd'),
      ('00/10/1990', NumerologyDateIssue.day, 'day 00'),
      ('32/01/1990', NumerologyDateIssue.day, 'day 32'),
      ('31/02/1990', NumerologyDateIssue.day, '31 February'),
      ('31/04/1990', NumerologyDateIssue.day, '31 April'),
      ('31/06/1990', NumerologyDateIssue.day, '31 June'),
      ('30/02/2000', NumerologyDateIssue.day, '30 February in a leap year'),
      (
        '29/02/1900',
        NumerologyDateIssue.day,
        '29 February in a non-leap century year'
      ),
      ('29/02/2023', NumerologyDateIssue.day, '29 February in a non-leap year'),
      ('1990-04-31', NumerologyDateIssue.day, '31 April, yyyy-mm-dd'),
    ];
    for (final (input, issue, label) in bad) {
      test('rejects $label ("$input") as ${issue.name}', () {
        expect(NumerologyConfig.validateDate(input), issue);
      });
    }

    test('reports the month before the day when both are wrong', () {
      expect(NumerologyConfig.validateDate('40/13/1990'),
          NumerologyDateIssue.month);
    });
  });

  group('sanitize — filtering', () {
    test('removes characters the backend rejects', () {
      expect(NumerologyConfig.sanitize('Arun<>!@'), 'Arun');
    });

    test('removes non-ASCII letters', () {
      expect(NumerologyConfig.sanitize('அருண்'), '');
    });

    test('limits the text to 120 characters', () {
      expect(NumerologyConfig.sanitize('a' * 200).length, 120);
    });
  });

  group('date helpers', () {
    test('displayDateFromProfile converts yyyy-mm-dd to dd/mm/yyyy', () {
      expect(
          NumerologyConfig.displayDateFromProfile('1931-10-17'), '17/10/1931');
      expect(NumerologyConfig.displayDateFromProfile('1931-10-17T00:00:00'),
          '17/10/1931');
      expect(NumerologyConfig.displayDateFromProfile(' 1931-10-17 '),
          '17/10/1931');
    });

    test('displayDateFromProfile keeps other text and handles empty', () {
      expect(
          NumerologyConfig.displayDateFromProfile('17/10/1931'), '17/10/1931');
      expect(NumerologyConfig.displayDateFromProfile(''), '');
    });

    test('formatDisplayDate pads day and month', () {
      expect(NumerologyConfig.formatDisplayDate(DateTime(2026, 1, 5)),
          '05/01/2026');
      expect(NumerologyConfig.formatDisplayDate(DateTime(1931, 10, 17)),
          '17/10/1931');
    });
  });

  group('samples', () {
    test('the invalid 31-02-1990 sample was removed', () {
      expect(NumerologyConfig.samples.map((s) => s.$1),
          isNot(contains('31-02-1990')));
    });
  });
}
