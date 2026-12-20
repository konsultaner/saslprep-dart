@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:saslprep/build.js.dart' as browser;
import 'package:test/test.dart';

@JS('saslprep')
external String _saslprep(String input);

void main() {
  setUpAll(browser.main);

  test('the JavaScript export prepares strings and preserves case', () {
    expect(_saslprep('I\u00ADX'), 'IX');
    expect(_saslprep('a\u00A0b'), 'a b');
    expect(_saslprep('\u00AA'), 'a');
    expect(_saslprep('\u00AD'), '');
  });

  test('the JavaScript export rejects prohibited characters', () {
    expect(() => _saslprep('a\u0007b'), throwsA(anything));
  });
}
