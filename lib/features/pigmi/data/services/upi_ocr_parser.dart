import 'package:flutter/material.dart';

/// Result of offline OCR extraction from a UPI payment success screen.
///
/// Strictly limited to the three required payment fields:
/// - [transactionDate]
/// - [transactionTime]
/// - [utrNumber]
class UpiOcrParseResult {
  const UpiOcrParseResult({
    this.transactionDate,
    this.transactionTime,
    this.transactionSeconds,
    this.utrNumber,
    this.rawDateText,
    this.rawTimeText,
    this.rawUtrText,
    this.warnings = const <String>[],
  });

  final DateTime? transactionDate;
  final TimeOfDay? transactionTime;
  final int? transactionSeconds;
  final String? utrNumber;
  final String? rawDateText;
  final String? rawTimeText;
  final String? rawUtrText;
  final List<String> warnings;

  bool get hasUtr => utrNumber != null && utrNumber!.length == 12;
  bool get hasDate => transactionDate != null;
  bool get hasTime => transactionTime != null;
  bool get isComplete => hasUtr && hasDate && hasTime;
  bool get isEmpty => !hasUtr && !hasDate && !hasTime;

  /// Canonical `YYYY-MM-DD` date string for Laravel API submission.
  String? get formattedApiDate {
    final DateTime? d = transactionDate;
    if (d == null) return null;
    final String y = d.year.toString().padLeft(4, '0');
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// Canonical 24-hour `HH:mm:ss` time string for Laravel API submission.
  String? get formattedApiTime {
    final TimeOfDay? t = transactionTime;
    if (t == null) return null;
    final String hh = t.hour.toString().padLeft(2, '0');
    final String mm = t.minute.toString().padLeft(2, '0');
    final String ss = (transactionSeconds ?? 0).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Current IST (`Asia/Kolkata`, UTC+05:30) wall-clock DateTime.
  static DateTime nowIst() {
    return DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
  }

  /// Formats a [DateTime] as `YYYY-MM-DD`.
  static String formatApiDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats a [TimeOfDay] as 24-hour `HH:mm:ss`.
  static String formatApiTime(TimeOfDay time, {int seconds = 0}) {
    final String hh = time.hour.toString().padLeft(2, '0');
    final String mm = time.minute.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Returns true if [date] (and optional [time]) is strictly in the future in IST.
  static bool isFutureInIst(DateTime date, [TimeOfDay? time]) {
    final DateTime istNow = nowIst();
    if (time == null) {
      final DateTime dOnly = DateTime(date.year, date.month, date.day);
      final DateTime todayIst = DateTime(istNow.year, istNow.month, istNow.day);
      return dOnly.isAfter(todayIst);
    }
    final DateTime combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final DateTime nowMinuteIst = DateTime(
      istNow.year,
      istNow.month,
      istNow.day,
      istNow.hour,
      istNow.minute,
      istNow.second,
    );
    return combined.isAfter(nowMinuteIst);
  }
}

/// Pure-Dart parser that extracts only Transaction Date, Transaction Time,
/// and 12-digit UTR / UPI Reference Number from recognized OCR text across
/// Google Pay, PhonePe, Paytm, BHIM, Amazon Pay, CRED, and other UPI apps.
class UpiOcrParser {
  UpiOcrParser._();

  static const Map<String, int> _monthMap = <String, int>{
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  static final RegExp _strongUtrLabelRegex = RegExp(
    r'\b(utr(?:\s*(?:no\.?|number|id|#))?|upi\s*(?:ref(?:erence)?(?:\s*(?:no\.?|number|id))?|transaction\s*id|txn\s*id)|bank\s*ref(?:erence)?(?:\s*(?:no\.?|number|id))?|rrn|imps\s*ref(?:erence)?(?:\s*(?:no\.?|number|id))?)\b',
    caseSensitive: false,
  );

  static final RegExp _mediumUtrLabelRegex = RegExp(
    r'\b(ref(?:erence)?\s*(?:no\.?|number|id)|txn\s*ref(?:\s*no\.?)?|transaction\s*ref(?:\s*(?:no\.?|id))?)\b',
    caseSensitive: false,
  );

  static final RegExp _negativeUtrContextRegex = RegExp(
    r'(google\s*transaction\s*id|order\s*id|merchant\s*id|mobile|phone|contact|\+91|a/c|account\s*no|ifsc|@)',
    caseSensitive: false,
  );

  static final RegExp _strict12DigitRegex = RegExp(
    r'(?<!\d)(\d{4}[\s-]?\d{4}[\s-]?\d{4})(?!\d)',
  );

  static final RegExp _fuzzy12CharRegex = RegExp(
    r'(?<![A-Za-z0-9])([0-9OoIl]{4}[\s-]?[0-9OoIl]{4}[\s-]?[0-9OoIl]{4})(?![A-Za-z0-9])',
  );

  static final RegExp _dmyAlphaRegex = RegExp(
    r"\b(\d{1,2})(?:st|nd|rd|th)?[\s,.\-]+(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)[\s,.'\-]+(\d{2,4})\b",
    caseSensitive: false,
  );

  static final RegExp _mdyAlphaRegex = RegExp(
    r"\b(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)[\s.\-]+(\d{1,2})(?:st|nd|rd|th)?[\s,]+(\d{2,4})\b",
    caseSensitive: false,
  );

  static final RegExp _ymdNumericRegex = RegExp(
    r'\b(20\d{2})[/\-.](\d{1,2})[/\-.](\d{1,2})\b',
  );

  static final RegExp _dmyNumericRegex = RegExp(
    r'\b(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})\b',
  );

  static final RegExp _time12hRegex = RegExp(
    r'\b(1[0-2]|0?[1-9])[:.]([0-5]\d)(?:[:.]([0-5]\d))?\s*(a\.?\s*m\.?|p\.?\s*m\.?)\b',
    caseSensitive: false,
  );

  static final RegExp _time24hRegex = RegExp(
    r'\b([01]?\d|2[0-3]):([0-5]\d)(?::([0-5]\d))?\b',
  );

  static final RegExp _timeContextHintRegex = RegExp(
    r'\b(at|on|time|paid|completed|sent|date)\b',
    caseSensitive: false,
  );

  static UpiOcrParseResult parse(String rawText) {
    final List<String> lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((String l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((String l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return const UpiOcrParseResult(
        warnings: <String>['No readable text detected in the image.'],
      );
    }

    final List<String> warnings = <String>[];

    final _UtrMatch? utrMatch = _extractUtr(lines, warnings);
    final _DateMatch? dateMatch = _extractDate(lines);
    final _TimeMatch? timeMatch = _extractTime(
      lines,
      preferredLineIndex: dateMatch?.lineIndex,
    );

    if (utrMatch == null) {
      warnings.add('Could not detect a 12-digit UTR / UPI Reference number.');
    }
    if (dateMatch == null) {
      warnings.add('Could not detect transaction date.');
    }
    if (timeMatch == null) {
      warnings.add('Could not detect transaction time.');
    }

    if (dateMatch != null &&
        UpiOcrParseResult.isFutureInIst(dateMatch.date, timeMatch?.time)) {
      warnings.add(
        'Detected date/time appears to be in the future (IST). Please verify.',
      );
    }

    return UpiOcrParseResult(
      transactionDate: dateMatch?.date,
      transactionTime: timeMatch?.time,
      transactionSeconds: timeMatch?.seconds,
      utrNumber: utrMatch?.utr,
      rawDateText: dateMatch?.raw,
      rawTimeText: timeMatch?.raw,
      rawUtrText: utrMatch?.raw,
      warnings: warnings,
    );
  }

  static _UtrMatch? _extractUtr(List<String> lines, List<String> warnings) {
    // Pass 1: Strong UTR labels (same line or next line)
    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];
      if (!_strongUtrLabelRegex.hasMatch(line)) continue;
      if (_negativeUtrContextRegex.hasMatch(line) &&
          !line.toLowerCase().contains('utr') &&
          !line.toLowerCase().contains('upi')) {
        continue;
      }

      final _UtrMatch? onSame = _find12DigitInLine(line, allowFuzzy: true);
      if (onSame != null) {
        if (onSame.wasFuzzy) {
          warnings.add(
            'OCR adjusted ambiguous characters in UTR. Please verify.',
          );
        }
        return onSame;
      }

      if (i + 1 < lines.length) {
        final String nextLine = lines[i + 1];
        if (!_negativeUtrContextRegex.hasMatch(nextLine)) {
          final _UtrMatch? onNext =
              _find12DigitInLine(nextLine, allowFuzzy: true);
          if (onNext != null) {
            if (onNext.wasFuzzy) {
              warnings.add(
                'OCR adjusted ambiguous characters in UTR. Please verify.',
              );
            }
            return onNext;
          }
        }
      }
    }

    // Pass 2: Medium Reference labels (same line or next line)
    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];
      if (!_mediumUtrLabelRegex.hasMatch(line)) continue;
      if (_negativeUtrContextRegex.hasMatch(line)) continue;

      final _UtrMatch? onSame = _find12DigitInLine(line, allowFuzzy: false);
      if (onSame != null) return onSame;

      if (i + 1 < lines.length &&
          !_negativeUtrContextRegex.hasMatch(lines[i + 1])) {
        final _UtrMatch? onNext =
            _find12DigitInLine(lines[i + 1], allowFuzzy: false);
        if (onNext != null) return onNext;
      }
    }

    // Pass 3: Unlabeled standalone 12-digit numbers (excluding phone/VPA lines)
    for (final String line in lines) {
      if (_negativeUtrContextRegex.hasMatch(line)) continue;
      for (final RegExpMatch m in _strict12DigitRegex.allMatches(line)) {
        final String raw = m.group(1) ?? '';
        final String digits = raw.replaceAll(RegExp(r'[\s-]'), '');
        if (digits.length != 12) continue;
        // Skip Indian +91 mobile numbers formatted as 91XXXXXXXXXX
        if (RegExp(r'^91[6-9]\d{9}$').hasMatch(digits)) continue;
        return _UtrMatch(utr: digits, raw: raw.trim(), wasFuzzy: false);
      }
    }

    return null;
  }

  static _UtrMatch? _find12DigitInLine(
    String line, {
    required bool allowFuzzy,
  }) {
    final RegExpMatch? strictMatch = _strict12DigitRegex.firstMatch(line);
    if (strictMatch != null) {
      final String raw = strictMatch.group(1) ?? '';
      final String digits = raw.replaceAll(RegExp(r'[\s-]'), '');
      if (digits.length == 12) {
        return _UtrMatch(utr: digits, raw: raw.trim(), wasFuzzy: false);
      }
    }

    if (allowFuzzy) {
      final RegExpMatch? fuzzyMatch = _fuzzy12CharRegex.firstMatch(line);
      if (fuzzyMatch != null) {
        final String raw = fuzzyMatch.group(1) ?? '';
        final String cleaned = raw
            .replaceAll(RegExp(r'[\s-]'), '')
            .replaceAll('O', '0')
            .replaceAll('o', '0')
            .replaceAll('I', '1')
            .replaceAll('l', '1');
        if (RegExp(r'^\d{12}$').hasMatch(cleaned)) {
          return _UtrMatch(utr: cleaned, raw: raw.trim(), wasFuzzy: true);
        }
      }
    }

    return null;
  }

  static _DateMatch? _extractDate(List<String> lines) {
    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];

      final RegExpMatch? dmyA = _dmyAlphaRegex.firstMatch(line);
      if (dmyA != null) {
        final int? day = int.tryParse(dmyA.group(1) ?? '');
        final int? month = _monthMap[(dmyA.group(2) ?? '').toLowerCase()];
        final int? year = _normalizeYear(dmyA.group(3) ?? '');
        final DateTime? valid = _validateDate(year, month, day);
        if (valid != null) {
          return _DateMatch(
            date: valid,
            raw: dmyA.group(0) ?? line,
            lineIndex: i,
          );
        }
      }

      final RegExpMatch? mdyA = _mdyAlphaRegex.firstMatch(line);
      if (mdyA != null) {
        final int? month = _monthMap[(mdyA.group(1) ?? '').toLowerCase()];
        final int? day = int.tryParse(mdyA.group(2) ?? '');
        final int? year = _normalizeYear(mdyA.group(3) ?? '');
        final DateTime? valid = _validateDate(year, month, day);
        if (valid != null) {
          return _DateMatch(
            date: valid,
            raw: mdyA.group(0) ?? line,
            lineIndex: i,
          );
        }
      }

      final RegExpMatch? ymd = _ymdNumericRegex.firstMatch(line);
      if (ymd != null) {
        final int? year = int.tryParse(ymd.group(1) ?? '');
        final int? month = int.tryParse(ymd.group(2) ?? '');
        final int? day = int.tryParse(ymd.group(3) ?? '');
        final DateTime? valid = _validateDate(year, month, day);
        if (valid != null) {
          return _DateMatch(
            date: valid,
            raw: ymd.group(0) ?? line,
            lineIndex: i,
          );
        }
      }

      final RegExpMatch? dmyN = _dmyNumericRegex.firstMatch(line);
      if (dmyN != null) {
        int? first = int.tryParse(dmyN.group(1) ?? '');
        int? second = int.tryParse(dmyN.group(2) ?? '');
        final int? year = _normalizeYear(dmyN.group(3) ?? '');
        if (first != null && second != null) {
          if (second > 12 && first <= 12) {
            final int tmp = first;
            first = second;
            second = tmp;
          }
          final DateTime? valid = _validateDate(year, second, first);
          if (valid != null) {
            return _DateMatch(
              date: valid,
              raw: dmyN.group(0) ?? line,
              lineIndex: i,
            );
          }
        }
      }
    }

    return null;
  }

  static _TimeMatch? _extractTime(
    List<String> lines, {
    int? preferredLineIndex,
  }) {
    final List<_TimeCandidate> candidates = <_TimeCandidate>[];

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];

      for (final RegExpMatch m in _time12hRegex.allMatches(line)) {
        final int? rawHour = int.tryParse(m.group(1) ?? '');
        final int? minute = int.tryParse(m.group(2) ?? '');
        final int seconds = int.tryParse(m.group(3) ?? '0') ?? 0;
        final String meridiem =
            (m.group(4) ?? '').replaceAll(RegExp(r'[\s.]'), '').toUpperCase();

        if (rawHour == null || minute == null) continue;
        int hour24 = rawHour % 12;
        if (meridiem == 'PM') {
          hour24 += 12;
        }

        int score = 100; // Strong preference for explicit AM/PM times
        if (preferredLineIndex != null) {
          final int dist = (i - preferredLineIndex).abs();
          if (dist == 0) score += 50;
          if (dist == 1) score += 25;
        }
        if (_timeContextHintRegex.hasMatch(line)) score += 15;
        if (i == 0 && preferredLineIndex != 0) score -= 30; // Status bar penalty

        candidates.add(
          _TimeCandidate(
            match: _TimeMatch(
              time: TimeOfDay(hour: hour24, minute: minute),
              seconds: seconds,
              raw: (m.group(0) ?? '').trim(),
            ),
            score: score,
          ),
        );
      }

      // Only match 24h colon format on a line if no 12h AM/PM match covered it
      for (final RegExpMatch m in _time24hRegex.allMatches(line)) {
        final String matched = m.group(0) ?? '';
        final int endOffset = m.end;
        final String trailing = endOffset < line.length
            ? line.substring(endOffset).trimLeft().toLowerCase()
            : '';
        if (trailing.startsWith('am') ||
            trailing.startsWith('pm') ||
            trailing.startsWith('a.m') ||
            trailing.startsWith('p.m')) {
          continue;
        }

        final int? hour = int.tryParse(m.group(1) ?? '');
        final int? minute = int.tryParse(m.group(2) ?? '');
        final int seconds = int.tryParse(m.group(3) ?? '0') ?? 0;
        if (hour == null || minute == null) continue;

        int score = 50;
        if (preferredLineIndex != null) {
          final int dist = (i - preferredLineIndex).abs();
          if (dist == 0) score += 50;
          if (dist == 1) score += 25;
        }
        if (_timeContextHintRegex.hasMatch(line)) score += 15;
        if (i == 0 && preferredLineIndex != 0) score -= 35;

        candidates.add(
          _TimeCandidate(
            match: _TimeMatch(
              time: TimeOfDay(hour: hour, minute: minute),
              seconds: seconds,
              raw: matched.trim(),
            ),
            score: score,
          ),
        );
      }
    }

    if (candidates.isEmpty) return null;
    candidates.sort((_TimeCandidate a, _TimeCandidate b) => b.score.compareTo(a.score));
    return candidates.first.match;
  }

  static int? _normalizeYear(String raw) {
    final int? parsed = int.tryParse(raw);
    if (parsed == null) return null;
    if (raw.length == 2) return 2000 + parsed;
    return parsed;
  }

  static DateTime? _validateDate(int? year, int? month, int? day) {
    if (year == null || month == null || day == null) return null;
    if (year < 2020 || year > 2099 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final DateTime d = DateTime(year, month, day);
    if (d.year != year || d.month != month || d.day != day) return null;
    return d;
  }
}

class _UtrMatch {
  const _UtrMatch({
    required this.utr,
    required this.raw,
    required this.wasFuzzy,
  });

  final String utr;
  final String raw;
  final bool wasFuzzy;
}

class _DateMatch {
  const _DateMatch({
    required this.date,
    required this.raw,
    required this.lineIndex,
  });

  final DateTime date;
  final String raw;
  final int lineIndex;
}

class _TimeMatch {
  const _TimeMatch({
    required this.time,
    required this.seconds,
    required this.raw,
  });

  final TimeOfDay time;
  final int seconds;
  final String raw;
}

class _TimeCandidate {
  const _TimeCandidate({required this.match, required this.score});

  final _TimeMatch match;
  final int score;
}
