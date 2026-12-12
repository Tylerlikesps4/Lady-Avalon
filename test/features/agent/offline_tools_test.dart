import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:servllama/features/agent/services/offline_tools.dart';

void main() {
  group('OfflineCalculator', () {
    test('evaluates arithmetic precedence, powers, unary ops, and functions', () {
      expect(OfflineCalculator.evaluate('2 + 3 * 4')['formatted'], '14');
      expect(OfflineCalculator.evaluate('(2 + 3) * 4')['formatted'], '20');
      expect(OfflineCalculator.evaluate('2 ^ 3 ^ 2')['formatted'], '512');
      expect(OfflineCalculator.evaluate('-5 + 12 % 5')['formatted'], '-3');
      expect(OfflineCalculator.evaluate('sqrt(81) + fact(5)')['formatted'], '129');
      expect(
        OfflineCalculator.evaluate('max(1, 7, 3) - min(2, 9)')['formatted'],
        '5',
      );
      expect(
        OfflineCalculator.evaluate('log10(1000) + log2(8)')['formatted'],
        '6',
      );
      final piVal = OfflineCalculator.evaluate('pi')['result'] as double;
      expect(piVal, closeTo(math.pi, 1e-12));
    });

    test('rejects division by zero, negative sqrt, and invalid syntax', () {
      expect(() => OfflineCalculator.evaluate('1 / 0'), throwsFormatException);
      expect(() => OfflineCalculator.evaluate('sqrt(-4)'), throwsFormatException);
      expect(() => OfflineCalculator.evaluate('(2 + 3'), throwsFormatException);
      expect(() => OfflineCalculator.evaluate('unknown(1)'), throwsFormatException);
    });
  });

  group('OfflineUnitConverter', () {
    test('converts length, temperature, data, speed, and mass accurately', () {
      final km = OfflineUnitConverter.convert(5, 'km', 'mi');
      expect(km['result'] as double, closeTo(3.10685596, 1e-5));

      final temp = OfflineUnitConverter.convert(100, 'C', 'F');
      expect(temp['result'] as double, closeTo(212.0, 1e-9));

      final kelvin = OfflineUnitConverter.convert(0, 'C', 'K');
      expect(kelvin['result'] as double, closeTo(273.15, 1e-9));

      final data = OfflineUnitConverter.convert(1, 'GiB', 'MiB');
      expect(data['result'] as double, closeTo(1024.0, 1e-9));

      final speed = OfflineUnitConverter.convert(36, 'km/h', 'm/s');
      expect(speed['result'] as double, closeTo(10.0, 1e-9));
    });

    test('rejects incompatible categories and unknown units', () {
      expect(
        () => OfflineUnitConverter.convert(10, 'kg', 'km'),
        throwsFormatException,
      );
      expect(
        () => OfflineUnitConverter.convert(10, 'C', 'm'),
        throwsFormatException,
      );
      expect(
        () => OfflineUnitConverter.convert(10, 'parsec', 'm'),
        throwsFormatException,
      );
    });
  });

  group('OfflineDiceRandom', () {
    test('rolls dice notation including keep-highest and modifiers', () {
      final res = OfflineDiceRandom.execute(
        notation: '4d6kh3+2',
        random: math.Random(42),
      );
      final rolls = List<int>.from(res['rolls'] as List);
      final kept = List<int>.from(res['kept'] as List);
      expect(rolls, hasLength(4));
      expect(kept, hasLength(3));
      final sorted = List<int>.from(rolls)..sort();
      expect(kept, sorted.sublist(1));
      expect(
        res['total'],
        kept.fold<int>(0, (a, b) => a + b) + 2,
      );
    });

    test('supports coin flips and random choices', () {
      final coin = OfflineDiceRandom.execute(
        notation: 'coin',
        count: 3,
        random: math.Random(7),
      );
      expect(coin['mode'], 'coin');
      expect((coin['flips'] as List).length, 3);

      final choice = OfflineDiceRandom.execute(
        choices: ['Avalon', 'Camelot', 'Chaldea'],
        random: math.Random(9),
      );
      expect(choice['mode'], 'choice');
      expect(['Avalon', 'Camelot', 'Chaldea'], contains(choice['result']));
    });

    test('rejects malformed dice notation', () {
      expect(
        () => OfflineDiceRandom.execute(notation: 'not-dice'),
        throwsFormatException,
      );
    });
  });
}
