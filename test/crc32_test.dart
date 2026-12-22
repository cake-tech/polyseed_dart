import 'dart:convert';
import 'dart:typed_data';

import 'package:polyseed/src/utils/crc32.dart';
import 'package:test/test.dart';

void main() {
  group('CRC32', () {
    // Reference values from zlib.crc32 (CRC-32/ISO-HDLC).
    final stringVectors = <String, int>{
      '': 0x00000000,
      'a': 0xE8B7BE43,
      'abc': 0x352441C2,
      '123456789': 0xCBF43926,
      'The quick brown fox jumps over the lazy dog': 0x414FA339,
      'äöü': 0x24324C8F,
      '日本語': 0xA80B52E5,
      '😀': 0x054DB544,
    };

    stringVectors.forEach((input, expected) {
      test('computes known value for "$input"', () {
        expect(CRC32.compute(input), expected);
      });
    });

    test('string input is UTF-8 encoded', () {
      for (final input in stringVectors.keys) {
        expect(CRC32.compute(input), CRC32.compute(utf8.encode(input)));
      }
    });

    test('computes known values for byte inputs', () {
      expect(CRC32.compute(List<int>.generate(256, (i) => i)), 0x29058C73);
      expect(CRC32.compute(Uint8List(32)), 0x190A55AD);
      expect(CRC32.compute([0xFF, 0xFF, 0xFF, 0xFF]), 0xFFFFFFFF);
    });

    test('accepts signed bytes as their unsigned equivalent', () {
      expect(CRC32.compute(Int8List.fromList([-128, -1])), 0x57586539);
      expect(CRC32.compute([0x80, 0xFF]), 0x57586539);
    });

    test('supports incremental computation via the initial crc', () {
      final partial = CRC32.compute('1234');
      expect(CRC32.compute('56789', partial), 0xCBF43926);
    });

    test('always returns an unsigned 32-bit value', () {
      for (var i = 0; i < 256; i++) {
        final crc = CRC32.compute(List<int>.filled(i, i));
        expect(crc, greaterThanOrEqualTo(0));
        expect(crc, lessThanOrEqualTo(0xFFFFFFFF));
      }
    });

    test('throws on null input', () {
      expect(() => CRC32.compute(null), throwsArgumentError);
    });

    test('throws on out-of-range byte values', () {
      expect(() => CRC32.compute([256]), throwsFormatException);
      expect(() => CRC32.compute([-129]), throwsFormatException);
    });
  });
}
