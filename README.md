# location_fallback_kit

Bound location waits and validate cached positions for freshness and accuracy before using a fallback.

## Install from GitHub

Add this entry to your app’s dependencies in pubspec.yaml and run `flutter pub get`. Pin a reviewed commit instead of main for reproducible builds.

~~~yaml
dependencies:
  location_fallback_kit:
    git:
      url: https://github.com/kalai7788/location_fallback_kit.git
      ref: main
~~~

## Using it with [geolocator](https://pub.dev/packages/geolocator)

This is an independent helper. Add the plugin separately and import `package:location_fallback_kit/location_fallback_kit.dart`. The snippet uses app-specific callbacks and assumes the plugin is imported.

~~~dart
final result = await locateWithFallback<Position>(
  current: readLiveFix,
  lastKnown: readCachedFix,
  maxAge: const Duration(minutes: 2),
  maxAccuracy: 50,
);
if (result != null) showPosition(result.fix.position, result.cached);
~~~

Map each Position p to `(position: p, captured: p.timestamp, accuracy: p.accuracy)`. Return null for missing cache entries. Check permission first. Each lookup has its own timeout and underlying native work may continue. Label cached results in the UI.

## Tests

Run `dart pub get` and `dart test` in this repository. See the [test cases](test/location_fallback_kit_test.dart) for executable examples.

[MIT license](LICENSE)
