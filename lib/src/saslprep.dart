import 'dart:typed_data';

import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'code_points/bidirectional_l.dart';
import 'code_points/bidirectional_r_al.dart';
import 'code_points/commonly_mapped_to_nothing.dart';
import 'code_points/non_ascii_space_characters.dart';
import 'code_points/prohibited_characters.dart';
import 'code_points/unassigned.dart';
import 'saslprep_options.dart';

class Saslprep {
  /// Convert provided string into an array of Unicode Code Points.
  /// Based on https://stackoverflow.com/a/21409165/1556249
  /// and https://www.npmjs.com/package/code-point-at.
  static Uint32List toCodePoints(String input) {
    var codePoints = Uint32List(input.length);
    var sizeOffset = 0;
    var codePointIndex = 0;
    for (var i = 0; i < input.length; i++) {
      var before = input.codeUnitAt(i);

      if (before >= 0xd800 && before <= 0xdbff && input.length > i + 1) {
        var next = input.codeUnitAt(i + 1);

        if (next >= 0xdc00 && next <= 0xdfff) {
          codePoints[codePointIndex++] =
              ((before - 0xd800) * 0x400 + next - 0xdc00 + 0x10000);
          i++;
          sizeOffset++;
          continue;
        }
      }
      codePoints[codePointIndex++] = (before);
    }
    codePoints = codePoints.sublist(0, codePoints.length - sizeOffset);
    return codePoints;
  }

  /// Whether [input] only consists of the characters U+0020 to U+007E.
  static bool _isPrintableAscii(String input) {
    for (var i = 0; i < input.length; i++) {
      var codeUnit = input.codeUnitAt(i);
      if (codeUnit < 0x20 || codeUnit > 0x7e) {
        return false;
      }
    }
    return true;
  }

  /// This computes the saslprep algorithm. to allow allow unassigned use the
  /// [options] and set [options.allowUnassigned] to true
  static String saslprep(String input, {SaslprepOptions? options}) {
    if (input.isEmpty) {
      return '';
    }

    // Printable ASCII is not changed by the mapping or by NFKC, contains no
    // prohibited, unassigned or RandALCat characters, and is therefore
    // already prepared.
    if (_isPrintableAscii(input)) {
      return input;
    }

    // 1. Map
    var mappedInput = toCodePoints(input)
        // 1.1 mapping to space
        .map((character) =>
            (nonAsciiSpaceCharacters.contains(character) ? 0x20 : character))
        // 1.2 mapping to nothing
        .where((character) => !commonlyMappedToNothing.contains(character));

    // 2. Normalize
    var normalizedInput = unorm.nfkc(String.fromCharCodes(mappedInput));
    if (normalizedInput.isEmpty) {
      return '';
    }

    var normalizedCodePoints = toCodePoints(normalizedInput);

    // 3. Prohibit
    var hasProhibited = normalizedCodePoints
        .any((character) => prohibitedCharacters.contains(character));

    if (hasProhibited) {
      throw Exception(
          'Prohibited character, see https://tools.ietf.org/html/rfc4013#section-2.3');
    }

    // Unassigned Code Points
    if (options == null || options.allowUnassigned != true) {
      var hasUnassigned = normalizedCodePoints
          .any((character) => unassignedCodePoints.contains(character));
      if (hasUnassigned) {
        throw Exception(
            'Unassigned code point, see https://tools.ietf.org/html/rfc4013#section-2.5');
      }
    }

    // 4. check bidi
    var hasBidiRAL = normalizedCodePoints
        .any((character) => bidirectionalRandAL.contains(character));
    var hasBidiL = normalizedCodePoints
        .any((character) => bidirectionalL.contains(character));

    // 4.1 If a string contains any RandALCat character, the string MUST NOT
    // contain any LCat character.
    if (hasBidiRAL && hasBidiL) {
      throw Exception(
          'String must not contain RandALCat and LCat at the same time, see https://tools.ietf.org/html/rfc3454#section-6');
    }

    //4.2 If a string contains any RandALCat character, a RandALCat
    //character MUST be the first character of the string, and a
    //RandALCat character MUST be the last character of the string.
    var isFirstBidiRAL =
        bidirectionalRandAL.contains(normalizedInput.codeUnitAt(0));
    var isLastBidiRAL = bidirectionalRandAL
        .contains(normalizedInput.codeUnitAt(normalizedInput.length - 1));

    if (hasBidiRAL && !(isFirstBidiRAL && isLastBidiRAL)) {
      throw Exception(
          'Bidirectional RandALCat character must be the first and the last character of the string, see https://tools.ietf.org/html/rfc3454#section-6');
    }

    return normalizedInput;
  }
}
