import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    if (!RegExp(r'^(light|dark)/[a-z-]+$').hasMatch(name)) return false;
    final output = File('docs/screenshots/$name.png');
    await output.parent.create(recursive: true);
    await output.writeAsBytes(bytes);
    stdout.writeln('Captured $name');
    return true;
  },
);
