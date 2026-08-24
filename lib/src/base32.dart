/// RFC 4648 Base32 encode/decode, case-insensitive on decode, tolerant of
/// spaces and missing padding (the way most authenticator apps store
/// secrets).
library;

const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/// Decode a Base32 string (as used for TOTP/HOTP secrets) into raw bytes.
List<int> base32Decode(String input) {
  final cleaned = input.toUpperCase().replaceAll(RegExp('[^A-Z2-7]'), '');
  if (cleaned.isEmpty) return <int>[];

  final bytes = <int>[];
  var bits = 0;
  var value = 0;

  for (final char in cleaned.split('')) {
    final idx = _alphabet.indexOf(char);
    if (idx == -1) {
      throw FormatException('Invalid Base32 character: $char');
    }
    value = (value << 5) | idx;
    bits += 5;

    if (bits >= 8) {
      bits -= 8;
      bytes.add((value >> bits) & 0xff);
    }
  }

  return bytes;
}

/// Encode raw bytes into an unpadded, uppercase Base32 string.
String base32Encode(List<int> data) {
  var bits = 0;
  var value = 0;
  final buffer = StringBuffer();

  for (final byte in data) {
    value = (value << 8) | byte;
    bits += 8;

    while (bits >= 5) {
      bits -= 5;
      buffer.write(_alphabet[(value >> bits) & 0x1f]);
    }
  }

  if (bits > 0) {
    buffer.write(_alphabet[(value << (5 - bits)) & 0x1f]);
  }

  return buffer.toString();
}

/// Returns true if the given string is a plausible Base32 TOTP secret.
bool isValidBase32Secret(String input) {
  final cleaned = input.toUpperCase().replaceAll(RegExp('[^A-Z2-7]'), '');
  final strippedInput = input.replaceAll(RegExp(r'[\s=]'), '');
  return cleaned.length >= 8 && cleaned.length == strippedInput.length;
}
