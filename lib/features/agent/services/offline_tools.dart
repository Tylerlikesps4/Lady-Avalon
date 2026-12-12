import 'dart:math' as math;

/// Safe, offline built-in utilities for Lady Avalon agents.
///
/// Every tool runs deterministically in pure Dart with bounded CPU/memory,
/// zero network calls, and zero shell execution.
abstract final class OfflineCalculator {
  static const int _maxLength = 512;
  static const int _maxDepth = 32;

  static Map<String, dynamic> evaluate(String expression) {
    final trimmed = expression.trim();
    if (trimmed.isEmpty || trimmed.length > _maxLength) {
      throw const FormatException(
        'Expression must be between 1 and 512 characters',
      );
    }
    final parser = _MathParser(trimmed);
    final result = parser.parse();
    if (!result.isFinite) {
      throw const FormatException('Result is not a finite number');
    }
    return {
      'expression': trimmed,
      'result': result,
      'formatted': formatNumber(result),
    };
  }

  static String formatNumber(double value) {
    if (value == 0) return '0';
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 1e-12 && value.abs() < 1e15) {
      return rounded.toInt().toString();
    }
    // Strip trailing floating-point noise while keeping up to 12 significant digits.
    final raw = value.toStringAsPrecision(12);
    if (raw.contains('e') || raw.contains('E')) return raw;
    if (!raw.contains('.')) return raw;
    return raw.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

class _MathParser {
  _MathParser(this.source);

  final String source;
  int _pos = 0;
  int _depth = 0;

  double parse() {
    final value = _parseAddSub();
    _skipWhitespace();
    if (_pos < source.length) {
      throw FormatException('Unexpected character "${source[_pos]}" at $_pos');
    }
    return value;
  }

  void _skipWhitespace() {
    while (_pos < source.length && source.codeUnitAt(_pos) <= 0x20) {
      _pos++;
    }
  }

  bool _consume(String char) {
    _skipWhitespace();
    if (_pos < source.length && source[_pos] == char) {
      _pos++;
      return true;
    }
    return false;
  }

  double _parseAddSub() {
    var left = _parseMulDiv();
    while (true) {
      if (_consume('+')) {
        left += _parseMulDiv();
      } else if (_consume('-')) {
        left -= _parseMulDiv();
      } else {
        return left;
      }
    }
  }

  double _parseMulDiv() {
    var left = _parsePower();
    while (true) {
      if (_consume('*')) {
        left *= _parsePower();
      } else if (_consume('/')) {
        final right = _parsePower();
        if (right == 0) {
          throw const FormatException('Division by zero');
        }
        left /= right;
      } else if (_consume('%')) {
        final right = _parsePower();
        if (right == 0) {
          throw const FormatException('Modulo by zero');
        }
        left %= right;
      } else {
        return left;
      }
    }
  }

  double _parsePower() {
    var base = _parseUnary();
    _skipWhitespace();
    if (_consume('^')) {
      final exp = _parsePower();
      return math.pow(base, exp).toDouble();
    }
    if (_pos + 1 < source.length &&
        source[_pos] == '*' &&
        source[_pos + 1] == '*') {
      _pos += 2;
      final exp = _parsePower();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    if (_consume('+')) return _parseUnary();
    if (_consume('-')) return -_parseUnary();
    return _parsePrimary();
  }

  double _parsePrimary() {
    _skipWhitespace();
    if (_pos >= source.length) {
      throw const FormatException('Unexpected end of expression');
    }
    if (_consume('(')) {
      if (++_depth > OfflineCalculator._maxDepth) {
        throw const FormatException('Expression nesting exceeds limit');
      }
      final value = _parseAddSub();
      if (!_consume(')')) {
        throw const FormatException('Missing closing parenthesis');
      }
      _depth--;
      return value;
    }

    final code = source.codeUnitAt(_pos);
    if ((code >= 0x30 && code <= 0x39) || code == 0x2E) {
      return _parseNumber();
    }
    if ((code >= 0x41 && code <= 0x5A) ||
        (code >= 0x61 && code <= 0x7A) ||
        code == 0x5F) {
      return _parseIdentifier();
    }
    throw FormatException('Unexpected character "${source[_pos]}" at $_pos');
  }

  double _parseNumber() {
    final start = _pos;
    var hasDot = false;
    while (_pos < source.length) {
      final c = source.codeUnitAt(_pos);
      if (c >= 0x30 && c <= 0x39) {
        _pos++;
      } else if (c == 0x2E && !hasDot) {
        hasDot = true;
        _pos++;
      } else {
        break;
      }
    }
    if (_pos < source.length &&
        (source[_pos] == 'e' || source[_pos] == 'E')) {
      final expPos = _pos;
      _pos++;
      if (_pos < source.length &&
          (source[_pos] == '+' || source[_pos] == '-')) {
        _pos++;
      }
      final digitsStart = _pos;
      while (_pos < source.length &&
          source.codeUnitAt(_pos) >= 0x30 &&
          source.codeUnitAt(_pos) <= 0x39) {
        _pos++;
      }
      if (_pos == digitsStart) {
        _pos = expPos;
      }
    }
    final token = source.substring(start, _pos);
    final value = double.tryParse(token);
    if (value == null) {
      throw FormatException('Invalid number "$token"');
    }
    return value;
  }

  double _parseIdentifier() {
    final start = _pos;
    while (_pos < source.length) {
      final c = source.codeUnitAt(_pos);
      if ((c >= 0x41 && c <= 0x5A) ||
          (c >= 0x61 && c <= 0x7A) ||
          (c >= 0x30 && c <= 0x39) ||
          c == 0x5F) {
        _pos++;
      } else {
        break;
      }
    }
    final name = source.substring(start, _pos).toLowerCase();
    _skipWhitespace();
    if (_consume('(')) {
      if (++_depth > OfflineCalculator._maxDepth) {
        throw const FormatException('Expression nesting exceeds limit');
      }
      final args = <double>[];
      if (!_consume(')')) {
        do {
          args.add(_parseAddSub());
        } while (_consume(','));
        if (!_consume(')')) {
          throw FormatException('Missing closing parenthesis for "$name"');
        }
      }
      _depth--;
      return _callFunction(name, args);
    }
    return switch (name) {
      'pi' => math.pi,
      'e' => math.e,
      'tau' => math.pi * 2,
      'phi' => (1 + math.sqrt(5)) / 2,
      _ => throw FormatException('Unknown constant "$name"'),
    };
  }

  double _callFunction(String name, List<double> args) {
    double one() {
      if (args.length != 1) {
        throw FormatException('Function "$name" expects 1 argument');
      }
      return args.first;
    }

    double two() {
      if (args.length != 2) {
        throw FormatException('Function "$name" expects 2 arguments');
      }
      return args[1];
    }

    return switch (name) {
      'sqrt' => () {
        final v = one();
        if (v < 0) throw const FormatException('sqrt of negative number');
        return math.sqrt(v);
      }(),
      'abs' => one().abs(),
      'sin' => math.sin(one()),
      'cos' => math.cos(one()),
      'tan' => math.tan(one()),
      'asin' => math.asin(one()),
      'acos' => math.acos(one()),
      'atan' => math.atan(one()),
      'ln' => () {
        final v = one();
        if (v <= 0) throw const FormatException('ln of non-positive number');
        return math.log(v);
      }(),
      'log' || 'log10' => () {
        final v = one();
        if (v <= 0) throw const FormatException('log10 of non-positive number');
        return math.log(v) / math.ln10;
      }(),
      'log2' => () {
        final v = one();
        if (v <= 0) throw const FormatException('log2 of non-positive number');
        return math.log(v) / math.ln2;
      }(),
      'exp' => math.exp(one()),
      'round' => one().roundToDouble(),
      'floor' => one().floorToDouble(),
      'ceil' => one().ceilToDouble(),
      'pow' => () {
        final b = two();
        return math.pow(args[0], b).toDouble();
      }(),
      'min' => () {
        if (args.isEmpty) {
          throw const FormatException('min expects at least 1 argument');
        }
        return args.reduce(math.min);
      }(),
      'max' => () {
        if (args.isEmpty) {
          throw const FormatException('max expects at least 1 argument');
        }
        return args.reduce(math.max);
      }(),
      'fact' || 'factorial' => () {
        final v = one();
        if (v < 0 || v != v.truncateToDouble() || v > 170) {
          throw const FormatException(
            'factorial expects an integer between 0 and 170',
          );
        }
        var acc = 1.0;
        for (var i = 2; i <= v.toInt(); i++) {
          acc *= i;
        }
        return acc;
      }(),
      _ => throw FormatException('Unknown function "$name"'),
    };
  }
}

/// Offline scientific and everyday unit converter.
abstract final class OfflineUnitConverter {
  static const Map<String, ({String category, double toBase})> _linearUnits = {
    // Length (base: meter)
    'm': (category: 'length', toBase: 1.0),
    'meter': (category: 'length', toBase: 1.0),
    'meters': (category: 'length', toBase: 1.0),
    'km': (category: 'length', toBase: 1000.0),
    'cm': (category: 'length', toBase: 0.01),
    'mm': (category: 'length', toBase: 0.001),
    'um': (category: 'length', toBase: 1e-6),
    'mi': (category: 'length', toBase: 1609.344),
    'mile': (category: 'length', toBase: 1609.344),
    'miles': (category: 'length', toBase: 1609.344),
    'yd': (category: 'length', toBase: 0.9144),
    'ft': (category: 'length', toBase: 0.3048),
    'in': (category: 'length', toBase: 0.0254),
    'nmi': (category: 'length', toBase: 1852.0),
    // Mass (base: kilogram)
    'kg': (category: 'mass', toBase: 1.0),
    'g': (category: 'mass', toBase: 0.001),
    'mg': (category: 'mass', toBase: 1e-6),
    't': (category: 'mass', toBase: 1000.0),
    'lb': (category: 'mass', toBase: 0.45359237),
    'lbs': (category: 'mass', toBase: 0.45359237),
    'oz': (category: 'mass', toBase: 0.028349523125),
    // Time (base: second)
    'ms': (category: 'time', toBase: 0.001),
    's': (category: 'time', toBase: 1.0),
    'sec': (category: 'time', toBase: 1.0),
    'min': (category: 'time', toBase: 60.0),
    'h': (category: 'time', toBase: 3600.0),
    'hr': (category: 'time', toBase: 3600.0),
    'd': (category: 'time', toBase: 86400.0),
    'day': (category: 'time', toBase: 86400.0),
    'wk': (category: 'time', toBase: 604800.0),
    // Data (base: byte)
    'b': (category: 'data', toBase: 1.0),
    'kb': (category: 'data', toBase: 1000.0),
    'mb': (category: 'data', toBase: 1e6),
    'gb': (category: 'data', toBase: 1e9),
    'tb': (category: 'data', toBase: 1e12),
    'kib': (category: 'data', toBase: 1024.0),
    'mib': (category: 'data', toBase: 1048576.0),
    'gib': (category: 'data', toBase: 1073741824.0),
    'tib': (category: 'data', toBase: 1099511627776.0),
    // Speed (base: m/s)
    'm/s': (category: 'speed', toBase: 1.0),
    'km/h': (category: 'speed', toBase: 1.0 / 3.6),
    'kph': (category: 'speed', toBase: 1.0 / 3.6),
    'mph': (category: 'speed', toBase: 0.44704),
    'kn': (category: 'speed', toBase: 1852.0 / 3600.0),
    // Volume (base: liter)
    'l': (category: 'volume', toBase: 1.0),
    'ml': (category: 'volume', toBase: 0.001),
    'gal': (category: 'volume', toBase: 3.785411784),
    'cup': (category: 'volume', toBase: 0.2365882365),
    // Area (base: square meter)
    'm2': (category: 'area', toBase: 1.0),
    'km2': (category: 'area', toBase: 1e6),
    'ft2': (category: 'area', toBase: 0.09290304),
    'acre': (category: 'area', toBase: 4046.8564224),
  };

  static const Set<String> _tempUnits = {'c', 'celsius', 'f', 'fahrenheit', 'k', 'kelvin'};

  static Map<String, dynamic> convert(double value, String from, String to) {
    if (!value.isFinite) {
      throw const FormatException('Value must be a finite number');
    }
    final src = from.trim().toLowerCase();
    final dst = to.trim().toLowerCase();
    if (_tempUnits.contains(src) || _tempUnits.contains(dst)) {
      if (!_tempUnits.contains(src) || !_tempUnits.contains(dst)) {
        throw FormatException('Cannot convert temperature "$from" to "$to"');
      }
      final celsius = switch (src[0]) {
        'c' => value,
        'f' => (value - 32.0) * 5.0 / 9.0,
        'k' => value - 273.15,
        _ => throw FormatException('Unsupported temperature unit "$from"'),
      };
      final converted = switch (dst[0]) {
        'c' => celsius,
        'f' => celsius * 9.0 / 5.0 + 32.0,
        'k' => celsius + 273.15,
        _ => throw FormatException('Unsupported temperature unit "$to"'),
      };
      return {
        'category': 'temperature',
        'from': from,
        'to': to,
        'input': value,
        'result': converted,
        'formatted': '${OfflineCalculator.formatNumber(converted)} $to',
      };
    }

    final fromSpec = _linearUnits[src];
    final toSpec = _linearUnits[dst];
    if (fromSpec == null) {
      throw FormatException('Unsupported source unit "$from"');
    }
    if (toSpec == null) {
      throw FormatException('Unsupported target unit "$to"');
    }
    if (fromSpec.category != toSpec.category) {
      throw FormatException(
        'Incompatible unit categories: ${fromSpec.category} vs ${toSpec.category}',
      );
    }
    final converted = value * fromSpec.toBase / toSpec.toBase;
    return {
      'category': fromSpec.category,
      'from': from,
      'to': to,
      'input': value,
      'result': converted,
      'formatted': '${OfflineCalculator.formatNumber(converted)} $to',
    };
  }
}

/// Cryptographically fair dice roller and random selector.
abstract final class OfflineDiceRandom {
  static final RegExp _dicePattern = RegExp(
    r'^(\d{1,3})?d(\d{1,4})(?:(kh|kl)(\d{1,3}))?([+-]\d{1,6})?$',
    caseSensitive: false,
  );

  static Map<String, dynamic> execute({
    String? notation,
    List<String>? choices,
    int count = 1,
    math.Random? random,
  }) {
    final rng = random ?? math.Random.secure();
    if (choices != null && choices.isNotEmpty) {
      final picks = count.clamp(1, 20);
      final selected = [
        for (var i = 0; i < picks; i++) choices[rng.nextInt(choices.length)],
      ];
      return {
        'mode': 'choice',
        'selected': selected,
        'result': selected.length == 1 ? selected.first : selected,
      };
    }

    final expr = (notation ?? '1d20').trim().toLowerCase().replaceAll(' ', '');
    if (expr == 'coin' || expr == 'flip') {
      final flips = count.clamp(1, 20);
      final results = [
        for (var i = 0; i < flips; i++) rng.nextBool() ? 'heads' : 'tails',
      ];
      return {
        'mode': 'coin',
        'flips': results,
        'result': results.length == 1 ? results.first : results,
      };
    }

    final match = _dicePattern.firstMatch(expr);
    if (match == null) {
      throw FormatException(
        'Invalid dice notation "$notation". Examples: 2d6+3, 4d6kh3, 1d20, coin',
      );
    }
    final diceCount = int.parse(match.group(1) ?? '1');
    final sides = int.parse(match.group(2)!);
    final keepMode = match.group(3)?.toLowerCase();
    final keepCount = match.group(4) == null ? null : int.parse(match.group(4)!);
    final modifier = match.group(5) == null ? 0 : int.parse(match.group(5)!);

    if (diceCount < 1 || diceCount > 100 || sides < 2 || sides > 1000) {
      throw const FormatException(
        'Dice count must be 1..100 and sides must be 2..1000',
      );
    }
    if (keepCount != null && (keepCount < 1 || keepCount > diceCount)) {
      throw const FormatException(
        'Keep count must be between 1 and dice count',
      );
    }

    final rolls = [for (var i = 0; i < diceCount; i++) rng.nextInt(sides) + 1];
    List<int> kept = List<int>.from(rolls);
    if (keepMode != null && keepCount != null) {
      final sorted = List<int>.from(rolls)..sort();
      kept = keepMode == 'kh'
          ? sorted.sublist(sorted.length - keepCount)
          : sorted.sublist(0, keepCount);
    }
    final sum = kept.fold<int>(0, (a, b) => a + b) + modifier;
    return {
      'mode': 'dice',
      'notation': expr,
      'rolls': rolls,
      if (keepMode != null) 'kept': kept,
      if (modifier != 0) 'modifier': modifier,
      'total': sum,
    };
  }
}
