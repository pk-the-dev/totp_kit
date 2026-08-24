import 'package:test/test.dart';
import 'package:totp_kit/totp_kit.dart';

void main() {
  group('hotp', () {
    test('matches RFC 4226 Appendix D vectors', () {
      final key = '12345678901234567890'.codeUnits;
      const expected = [
        '755224',
        '287082',
        '359152',
        '969429',
        '338314',
        '254676',
        '287922',
        '162583',
        '399871',
        '520489',
      ];

      for (var counter = 0; counter < expected.length; counter++) {
        expect(
          hotp(key, counter, digits: 6, algorithm: OtpAlgorithm.sha1),
          expected[counter],
        );
      }
    });
  });
}
