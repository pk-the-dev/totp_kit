import 'package:test/test.dart';
import 'package:totp_kit/totp_kit.dart';

void main() {
  group('base32', () {
    test('round-trips arbitrary bytes', () {
      final original = [72, 101, 108, 108, 111, 33, 222, 173, 190, 239];
      final encoded = base32Encode(original);
      final decoded = base32Decode(encoded);
      expect(decoded, original);
    });

    test('is case-insensitive and ignores spaces on decode', () {
      final a = base32Decode('jbswy3dp');
      final b = base32Decode('JB SW Y3 DP');
      expect(a, b);
    });

    test('validates plausible secrets', () {
      expect(isValidBase32Secret('JBSWY3DPEHPK3PXP'), true);
      expect(isValidBase32Secret('not-valid!!'), false);
      expect(isValidBase32Secret('short'), false);
    });
  });
}
