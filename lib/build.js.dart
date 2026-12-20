import 'dart:js_interop';

import 'package:saslprep/saslprep.dart';

@JS('saslprep')
external set _saslprep(JSFunction value);

/// Exposes SASLprep as the JavaScript function `window.saslprep(input)`.
void main() {
  _saslprep = ((String input) => Saslprep.saslprep(input)).toJS;
}
