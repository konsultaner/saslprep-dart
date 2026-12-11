import 'dart:typed_data';

/// A fixed set of Unicode code points.
///
/// The code points are stored in a bit array, so [contains] is a constant time
/// lookup no matter how many code points the set holds.
class CodePointSet {
  static const _maxCodePoint = 0x10ffff;

  final Uint32List _bits = Uint32List((_maxCodePoint >> 5) + 1);

  CodePointSet(Iterable<int> codePoints) {
    for (final codePoint in codePoints) {
      _bits[codePoint >> 5] |= 1 << (codePoint & 31);
    }
  }

  bool contains(int codePoint) =>
      codePoint >= 0 &&
      codePoint <= _maxCodePoint &&
      _bits[codePoint >> 5] & (1 << (codePoint & 31)) != 0;
}
