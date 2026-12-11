import 'package:saslprep/src/code_points/code_point_set.dart';
import 'package:saslprep/src/code_points/non_ASCII_space_characters.dart';
import 'package:saslprep/src/code_points/prohibited_characters.dart';
import 'package:saslprep/src/code_points/unassigned.dart';
import 'package:test/test.dart';

void main() {
  group('CodePointSet', () {
    test('should contain only the given code points', () {
      var codePoints = [0, 0x1f, 0x20, 0x3ff, 0xffff, 0x10000, 0x10ffff];
      var set = CodePointSet(codePoints);

      for (var codePoint in codePoints) {
        expect(set.contains(codePoint), isTrue);
      }
      for (var codePoint in [1, 0x1e, 0x21, 0x400, 0xfffe, 0x10001, 0x10fffe]) {
        expect(set.contains(codePoint), isFalse);
      }
    });

    test('should accept duplicates', () {
      var set = CodePointSet([0x41, 0x41, 0x42]);
      expect(set.contains(0x41), isTrue);
      expect(set.contains(0x42), isTrue);
      expect(set.contains(0x43), isFalse);
    });

    test('should not contain values outside of the Unicode range', () {
      var set = CodePointSet([0, 0x10ffff]);
      expect(set.contains(-1), isFalse);
      expect(set.contains(0x110000), isFalse);
    });

    test('should be empty without code points', () {
      var set = CodePointSet([]);
      expect(set.contains(0), isFalse);
      expect(set.contains(0x10ffff), isFalse);
    });
  });

  group('code point tables', () {
    test('should cover range boundaries', () {
      expect(unassigned_code_points.contains(0x0220), isFalse);
      expect(unassigned_code_points.contains(0x0221), isTrue);
      expect(unassigned_code_points.contains(0x0233), isFalse);
      expect(unassigned_code_points.contains(0x0234), isTrue);
      expect(unassigned_code_points.contains(0x024f), isTrue);
      expect(unassigned_code_points.contains(0x0250), isFalse);
      expect(unassigned_code_points.contains(0xefffd), isTrue);
      expect(unassigned_code_points.contains(0xefffe), isFalse);
    });

    test('prohibited characters should include non-ASCII spaces', () {
      for (var codePoint in non_ASCII_space_code_points) {
        expect(non_ASCII_space_characters.contains(codePoint), isTrue);
        expect(prohibited_characters.contains(codePoint), isTrue);
      }
      expect(non_ASCII_space_characters.contains(0x20), isFalse);
      expect(prohibited_characters.contains(0x20), isFalse);
      expect(prohibited_characters.contains(0x7f), isTrue);
      expect(prohibited_characters.contains(0x10fffd), isTrue);
    });
  });
}
