import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:varkyn_sync_status/varkyn_sync_status.dart';

void main() {
  test('varkynSyncStatusVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(varkynSyncStatusVersion, version);
  });
}
