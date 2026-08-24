import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'otp_algorithm.dart';

/// Big-endian 8-byte encoding of a non-negative counter (RFC 4226 §5.2).
Uint8List _counterToBytes(int counter) {
  final bytes = Uint8List(8);
  final data = ByteData.view(bytes.buffer);
  data.setUint32(0, (counter >> 32) & 0xFFFFFFFF, Endian.big);
  data.setUint32(4, counter & 0xFFFFFFFF, Endian.big);
  return bytes;
}

Hash _hashFor(OtpAlgorithm algorithm) {
  switch (algorithm) {
    case OtpAlgorithm.sha256:
      return sha256;
    case OtpAlgorithm.sha512:
      return sha512;
    case OtpAlgorithm.sha1:
      return sha1;
  }
}

/// Raw dynamic-truncation HOTP value (RFC 4226 §5.3), returned *before* the
/// final `mod 10^digits` step. Exposed for callers (e.g. Steam Guard) that
/// need a non-decimal encoding of the same truncated 31-bit integer.
int hotpRaw(
  List<int> key,
  int counter, {
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
}) {
  final hmac = Hmac(_hashFor(algorithm), key);
  final digestBytes = hmac.convert(_counterToBytes(counter)).bytes;

  final offset = digestBytes[digestBytes.length - 1] & 0x0f;
  return ((digestBytes[offset] & 0x7f) << 24) |
      ((digestBytes[offset + 1] & 0xff) << 16) |
      ((digestBytes[offset + 2] & 0xff) << 8) |
      (digestBytes[offset + 3] & 0xff);
}

int _pow10(int n) {
  var result = 1;
  for (var i = 0; i < n; i++) {
    result *= 10;
  }
  return result;
}

/// Generate an HOTP code (RFC 4226) for the given key and counter.
String hotp(
  List<int> key,
  int counter, {
  int digits = 6,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
}) {
  final raw = hotpRaw(key, counter, algorithm: algorithm);
  final code = raw % _pow10(digits);
  return code.toString().padLeft(digits, '0');
}
