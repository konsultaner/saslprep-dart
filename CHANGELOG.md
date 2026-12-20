### 1.1.0

- Replace the deprecated `dart:js` browser binding with `dart:js_interop`. The JavaScript API remains `window.saslprep(input)`.
- Require Dart 3.3 or later for the new interop API.
- Update internal names to follow Dart conventions and use the core Dart lints.

### 1.0.5

- Return an empty string instead of throwing a `RangeError` when all input characters map to nothing.
- Fix coverage generation in GitHub Actions by reading only the test coverage directory.

### 1.0.4

- return printable ASCII input without processing it
- store the code point tables as bit arrays for constant time lookups

### 1.0.3

- added build management for browser js file
- update `unorm_dart` to 0.3.0

### 1.0.2

- null safety

### 1.0.1

- update dependencies
- add pedantic package
- replaced int list by Uint32List for better performance

### 1.0.0

- initial deployment to https://pub.dev
- completely tested and ported library 