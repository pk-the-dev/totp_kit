import 'package:test/test.dart';
import 'package:totp_kit/totp_kit.dart';

void main() {
  // RFC 6238 Appendix B test vectors (8-digit codes, 30s period).
  final keySha1 = '12345678901234567890'.codeUnits;
  final keySha256 = '12345678901234567890123456789012'.codeUnits;
  final keySha512 =
      '1234567890123456789012345678901234567890123456789012345678901234'
          .codeUnits;

  group('generateOtp (totp)', () {
    test('matches RFC 6238 SHA1 vectors', () {
      const cases = <List<Object>>[
        [59, '94287082'],
        [1111111109, '07081804'],
        [1111111111, '14050471'],
        [1234567890, '89005924'],
        [2000000000, '69279037'],
        [20000000000, '65353130'],
      ];
      for (final c in cases) {
        final t = c[0] as int;
        final expected = c[1] as String;
        final got = generateOtp(
          keySha1,
          OtpType.totp,
          period: 30,
          digits: 8,
          algorithm: OtpAlgorithm.sha1,
          nowMillis: t * 1000,
        );
        expect(got, expected);
      }
    });

    test('matches RFC 6238 SHA256 vectors', () {
      const cases = <List<Object>>[
        [59, '46119246'],
        [1111111109, '68084774'],
        [1111111111, '67062674'],
        [1234567890, '91819424'],
        [2000000000, '90698825'],
        [20000000000, '77737706'],
      ];
      for (final c in cases) {
        final t = c[0] as int;
        final expected = c[1] as String;
        final got = generateOtp(
          keySha256,
          OtpType.totp,
          period: 30,
          digits: 8,
          algorithm: OtpAlgorithm.sha256,
          nowMillis: t * 1000,
        );
        expect(got, expected);
      }
    });

    test('matches RFC 6238 SHA512 vectors', () {
      const cases = <List<Object>>[
        [59, '90693936'],
        [1111111109, '25091201'],
        [1111111111, '99943326'],
        [1234567890, '93441116'],
        [2000000000, '38618901'],
        [20000000000, '47863826'],
      ];
      for (final c in cases) {
        final t = c[0] as int;
        final expected = c[1] as String;
        final got = generateOtp(
          keySha512,
          OtpType.totp,
          period: 30,
          digits: 8,
          algorithm: OtpAlgorithm.sha512,
          nowMillis: t * 1000,
        );
        expect(got, expected);
      }
    });

    test('defaults to 6 digits', () {
      final code = generateOtp(keySha1, OtpType.totp, nowMillis: 59000);
      expect(code.length, 6);
    });
  });
}
