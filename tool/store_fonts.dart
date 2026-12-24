import 'dart:io';

import 'package:flutter/services.dart';

/// The fonts the store image tools draw with. `flutter test` has neither: it
/// draws every letter and icon as a box until they are loaded.
///
/// The icon font comes out of the Flutter SDK that is running the tool, so
/// this works on whichever Mac it is run on.
Future<void> loadStoreFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'];
  if (sdk == null) {
    throw StateError('FLUTTER_ROOT is not set: run this with `flutter test`.');
  }
  await _load('DMSans', 'assets/fonts/DMSans.ttf');
  await _load(
    'MaterialIcons',
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

Future<void> _load(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(bytes.buffer.asByteData())))
      .load();
}
