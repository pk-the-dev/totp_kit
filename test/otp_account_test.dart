import 'package:test/test.dart';
import 'package:totp_kit/totp_kit.dart';

void main() {
  group('OtpAccount', () {
    test('generates a code from a Base32 secret', () {
      final account = OtpAccount(
        id: '1',
        name: 'alice@example.com',
        issuer: 'Example',
        secret: 'JBSWY3DPEHPK3PXP',
      );
      final code = account.currentCode(nowMillis: 59000);
      expect(code.length, 6);
      expect(RegExp(r'^\d{6}$').hasMatch(code), true);
    });

    test('round-trips through otpauth:// URI', () {
      final account = OtpAccount(
        id: '1',
        name: 'alice@example.com',
        issuer: 'Example',
        secret: 'JBSWY3DPEHPK3PXP',
      );
      final uri = account.toOtpAuthUri();
      expect(uri.startsWith('otpauth://totp/'), true);

      final parsed = OtpAccount.fromOtpAuthUri(uri, id: account.id);
      expect(parsed.name, account.name);
      expect(parsed.issuer, account.issuer);
      expect(parsed.secret, account.secret);
      expect(
        parsed.currentCode(nowMillis: 59000),
        account.currentCode(nowMillis: 59000),
      );
    });

    test('round-trips through JSON', () {
      final account = OtpAccount(
        id: '1',
        name: 'bob',
        issuer: 'Bank',
        secret: 'JBSWY3DPEHPK3PXP',
      );
      final restored = OtpAccount.fromJson(account.toJson());
      expect(restored.toJson(), account.toJson());
    });

    test('parses an otpauth URI without an issuer query param', () {
      const uri =
          'otpauth://totp/Example:alice?secret=JBSWY3DPEHPK3PXP&digits=6&period=30';
      final account = OtpAccount.fromOtpAuthUri(uri);
      expect(account.issuer, 'Example');
      expect(account.name, 'alice');
    });
  });
}
