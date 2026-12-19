import 'package:saslprep/src/saslprep.dart';
import 'package:saslprep/src/saslprep_options.dart';
import 'package:test/test.dart';

void main() {
  group('Saslprep', () {
    test('should work with liatin letters', () {
      var str = 'user';
      expect(Saslprep.saslprep(str), equals(str));
    });

    test('should work be case preserved', () {
      var str = 'USER';
      expect(Saslprep.saslprep(str), equals(str));
    });

    test('should work with high code points (> U+FFFF)', () {
      var str = '\uD83D\uDE00';
      expect(
          Saslprep.saslprep(str, options: SaslprepOptions(true)), equals(str));
    });

    test('should remove `mapped to nothing` characters', () {
      expect(Saslprep.saslprep('I\u00ADX'), equals('IX'));
    });

    test('returns an empty string when all characters map to nothing', () {
      expect(Saslprep.saslprep('\u00AD'), equals(''));
      expect(Saslprep.saslprep('\u00AD\u200D\uFEFF'), equals(''));
    });

    test('should replace `Non-ASCII space characters` with space', () {
      expect(Saslprep.saslprep('a\u00A0b'), equals('a\u0020b'));
    });

    test('should normalize as NFKC', () {
      expect(Saslprep.saslprep('\u00AA'), equals('a'));
      expect(Saslprep.saslprep('\u2168'), equals('IX'));
    });

    test('should throws when prohibited characters', () {
      // C.2.1 ASCII control characters
      expect(() => Saslprep.saslprep('a\u007Fb'), throwsA(isA<Exception>()));

      // C.2.2 Non-ASCII control characters
      expect(() => Saslprep.saslprep('a\u06DDb'), throwsA(isA<Exception>()));

      // C.3 Private use
      expect(() => Saslprep.saslprep('a\uE000b'), throwsA(isA<Exception>()));

      // C.4 Non-character code points
      expect(() => Saslprep.saslprep('a${String.fromCharCode(0x1fffe)}b'),
          throwsA(isA<Exception>()));

      // C.5 Surrogate codes
      expect(() => Saslprep.saslprep('a\uD800b'), throwsA(isA<Exception>()));

      // C.6 Inappropriate for plain text
      expect(() => Saslprep.saslprep('a\uFFF9b'), throwsA(isA<Exception>()));

      // C.7 Inappropriate for canonical representation
      expect(() => Saslprep.saslprep('a\u2FF0b'), throwsA(isA<Exception>()));

      // C.8 Change display properties or are deprecated
      expect(() => Saslprep.saslprep('a\u200Eb'), throwsA(isA<Exception>()));

      // C.9 Tagging characters
      expect(() => Saslprep.saslprep('a${String.fromCharCode(0xe0001)}b'),
          throwsA(isA<Exception>()));
    });

    test('should not containt RandALCat and LCat bidi', () {
      expect(
          () => Saslprep.saslprep('a\u06DD\u00AAb'), throwsA(isA<Exception>()));
    });

    test('RandALCat should be first and last', () {
      expect(() => Saslprep.saslprep('\u0627\u0031\u0628'),
          isNot(throwsA(isA<Exception>())));
      expect(
          () => Saslprep.saslprep('\u0627\u0031'), throwsA(isA<Exception>()));
    });

    test('should return printable ASCII unchanged', () {
      var printable =
          String.fromCharCodes([for (var i = 0x20; i <= 0x7e; i++) i]);
      expect(Saslprep.saslprep(printable), same(printable));
      expect(Saslprep.saslprep(' '), same(' '));
      expect(Saslprep.saslprep('~'), same('~'));
      expect(Saslprep.saslprep('correct horse battery staple'),
          equals('correct horse battery staple'));
      expect(Saslprep.saslprep('user', options: SaslprepOptions(true)),
          equals('user'));
      expect(Saslprep.saslprep(''), equals(''));
    });

    test('should throw on every ASCII control character', () {
      for (var i = 0; i <= 0x1f; i++) {
        expect(() => Saslprep.saslprep('a${String.fromCharCode(i)}b'),
            throwsA(isA<Exception>()),
            reason: 'U+${i.toRadixString(16).padLeft(4, '0')}');
      }
      expect(() => Saslprep.saslprep('\u007F'), throwsA(isA<Exception>()));
      expect(() => Saslprep.saslprep('ab\u007F'), throwsA(isA<Exception>()));
      expect(() => Saslprep.saslprep('\u0000ab'), throwsA(isA<Exception>()));
    });

    test('should fully process ASCII mixed with other characters', () {
      // first character after the printable ASCII range
      expect(() => Saslprep.saslprep('a\u0080b'), throwsA(isA<Exception>()));

      // mapping and normalization
      expect(Saslprep.saslprep('user\u00ADname'), equals('username'));
      expect(Saslprep.saslprep('pass\u00A0word'), equals('pass word'));
      expect(Saslprep.saslprep('pass\u3000word'), equals('pass word'));
      expect(Saslprep.saslprep('abc\u00AA'), equals('abca'));
      expect(Saslprep.saslprep('chapter \u2168'), equals('chapter IX'));
      expect(Saslprep.saslprep('\uFF21BC'), equals('ABC'));
      expect(Saslprep.saslprep('p\u00E4ssw\u00F6rd'),
          equals('p\u00E4ssw\u00F6rd'));
      expect(Saslprep.saslprep('pa\u0308ssword'), equals('p\u00E4ssword'));

      // prohibited
      expect(
          () => Saslprep.saslprep('password\u200E'), throwsA(isA<Exception>()));
      expect(
          () => Saslprep.saslprep('\uE000password'), throwsA(isA<Exception>()));

      // unassigned
      expect(
          () => Saslprep.saslprep('password\u0221'), throwsA(isA<Exception>()));
      expect(
          Saslprep.saslprep('password\u0221', options: SaslprepOptions(true)),
          equals('password\u0221'));

      // bidi
      expect(() => Saslprep.saslprep('\u0627abc'), throwsA(isA<Exception>()));
      expect(() => Saslprep.saslprep('abc\u0627'), throwsA(isA<Exception>()));
      expect(
          () => Saslprep.saslprep('\u0627a\u0628'), throwsA(isA<Exception>()));
      expect(Saslprep.saslprep('\u0627 1 \u0628'), equals('\u0627 1 \u0628'));
    });

    test('should handle unassigned code points', () {
      expect(() => Saslprep.saslprep('a\u0487'), throwsA(isA<Exception>()));
      expect(() => Saslprep.saslprep('a\u0487', options: SaslprepOptions(true)),
          isNot(throwsA(isA<Exception>())));
    });
  });
}
