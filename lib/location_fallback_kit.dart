import 'dart:async';

/// A position tagged with its original capture time and accuracy in metres.
typedef Fix<T> = ({T position, DateTime captured, double accuracy});

/// Only timeouts or unusable live fixes trigger fallback. Permission errors
/// propagate. The caller must have permission to use both data sources.
Future<({Fix<T> fix, bool cached})?> locateWithFallback<T>({
  required Future<Fix<T>> Function() current,
  required Future<Fix<T>?> Function() lastKnown,
  Duration timeout = const Duration(seconds: 8),
  Duration maxAge = const Duration(minutes: 5),
  double maxAccuracy = 100,
  DateTime Function()? clock,
}) async {
  if (timeout <= Duration.zero || maxAge.isNegative ||
      !maxAccuracy.isFinite || maxAccuracy < 0) {
    throw ArgumentError('Invalid time or accuracy limit');
  }
  bool usable(Fix<T> fix) {
    final age = (clock ?? DateTime.now)().difference(fix.captured);
    return !age.isNegative && age <= maxAge &&
        fix.accuracy >= 0 && fix.accuracy <= maxAccuracy;
  }

  try {
    final fix = await current().timeout(timeout);
    if (usable(fix)) return (fix: fix, cached: false);
  } on TimeoutException {
    // A bounded second lookup may still return a suitable recent fix.
  }
  try {
    final fix = await lastKnown().timeout(timeout);
    if (fix != null && usable(fix)) return (fix: fix, cached: true);
  } on TimeoutException {
    return null;
  }
  return null;
}
