import 'package:test/test.dart';
import 'package:totp_kit/totp_kit.dart';

void main() {
  group('steam guard', () {
    final key = '12345678901234567890'.codeUnits;

    test('produces a 5-character code from the Steam alphabet', () {
      final code = generateOtp(key, OtpType.steam, nowMillis: 59000);
      expect(code.length, 5);
      expect(RegExp(r'^[23456789BCDFGHJKMNPQRTVWXY]{5}$').hasMatch(code), true);
    });

    test('is deterministic for a fixed time step', () {
      final a = generateOtp(key, OtpType.steam, nowMillis: 59000);
      final b = generateOtp(key, OtpType.steam, nowMillis: 59000);
      expect(a, b);
    });

    test('changes between periods', () {
      final a = generateOtp(key, OtpType.steam, period: 30, nowMillis: 0);
      final b = generateOtp(key, OtpType.steam, period: 30, nowMillis: 30000);
      expect(a == b, false);
    });
  });
}
