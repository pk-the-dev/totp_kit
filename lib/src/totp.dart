import 'hotp.dart';
import 'otp_algorithm.dart';
import 'otp_type.dart';
import 'steam.dart';

/// Counter (time step) for a TOTP at the given unix-epoch seconds.
int timeCounter(int epochSeconds, int period) => epochSeconds ~/ period;

/// Seconds remaining until the current period rolls over.
int secondsRemaining({int period = 30, int? nowMillis}) {
  final now = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
  final epochSeconds = now ~/ 1000;
  return period - (epochSeconds % period);
}

/// Fraction of the current period remaining: 1.0 = fresh, 0.0 = expiring.
double progress({int period = 30, int? nowMillis}) {
  return secondsRemaining(period: period, nowMillis: nowMillis) / period;
}

/// Generate a one-time code for the given secret at the given point in time.
///
/// [key] is the raw secret bytes (decode Base32 first with [base32Decode]).
/// [type] is 'totp'/'hotp' (standard) or 'steam' (Steam Guard, always 5
/// chars). [nowMillis] defaults to the current time.
String generateOtp(
  List<int> key,
  OtpType type, {
  int period = 30,
  int digits = 6,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
  int? nowMillis,
}) {
  final now = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
  final counter = timeCounter(now ~/ 1000, period);

  if (type == OtpType.steam) {
    return steamGuardCode(key, counter);
  }
  return hotp(key, counter, digits: digits, algorithm: algorithm);
}

/// Convenience: generate the code for the *next* period (useful for
/// previews).
String generateNextOtp(
  List<int> key,
  OtpType type, {
  int period = 30,
  int digits = 6,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
  int? nowMillis,
}) {
  final now = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
  return generateOtp(
    key,
    type,
    period: period,
    digits: digits,
    algorithm: algorithm,
    nowMillis: now + period * 1000,
  );
}
