import 'dart:async';
import 'package:test/test.dart';
import 'package:location_fallback_kit/location_fallback_kit.dart';

void main() {
  final now = DateTime.utc(2026);
  Fix<int> sample(int minutes) => (position: 1, captured: now.subtract(Duration(minutes: minutes)), accuracy: 12.0);
  test('accepts fresh cached fixes and rejects stale ones', () async {
    for (final minutes in [1, 10]) {
      final result = await locateWithFallback<int>(
        current: () async => throw TimeoutException('GPS'),
        lastKnown: () async => sample(minutes), clock: () => now);
      expect(result?.cached, minutes == 1 ? true : null);
    }
  });
  test('permission failure is not masked by cache', () async {
    await expectLater(locateWithFallback<int>(
      current: () async => throw StateError('denied'),
      lastKnown: () async => sample(0)), throwsStateError);
  });
}
