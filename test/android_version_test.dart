import 'package:flutter_test/flutter_test.dart';

import '../tooling/android_version.dart';

void main() {
  test('nightly selects the largest numeric version', () {
    final result = androidVersion(
      tag: null,
      candidates: ['1.9.8', 'v1.10.2', '2.0.0-beta', 'v1.10.1'],
    );
    expect(result.version, '1.10.2');
    expect(result.code, 11002);
    expect(result.filename, 'SekaiText-Nightly.apk');
  });

  test('release uses the pushed tag even for an older version', () {
    for (final tag in ['v1.0.0', '1.0.0']) {
      final result = androidVersion(tag: tag, candidates: ['2.0.0']);
      expect(result.version, '1.0.0');
      expect(result.code, 10000);
      expect(result.filename, 'SekaiText-1.0.0.apk');
    }
  });

  test('invalid tags cannot produce ambiguous or invalid codes', () {
    for (final tag in ['latest', '0.0.0', '1.100.0', '1.0.100', '210000.0.1']) {
      expect(
        () => androidVersion(tag: tag, candidates: const []),
        throwsFormatException,
      );
    }
  });
}
