import 'hotp.dart';
import 'otp_algorithm.dart';

const String _steamChars = '23456789BCDFGHJKMNPQRTVWXY';
const int _steamCodeLength = 5;

/// Generate a Steam Guard code for the given key and time-step counter.
String steamGuardCode(List<int> key, int counter) {
  var value = hotpRaw(key, counter, algorithm: OtpAlgorithm.sha1);
  final buffer = StringBuffer();
  for (var i = 0; i < _steamCodeLength; i++) {
    buffer.write(_steamChars[value % _steamChars.length]);
    value = value ~/ _steamChars.length;
  }
  return buffer.toString();
}
