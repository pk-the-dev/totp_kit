// Run with: dart example/example.dart
//
// Demonstrates the three ways to use totp_kit: one-off code generation,
// the OtpAccount model (including otpauth:// import/export), and Steam
// Guard codes.
import 'package:totp_kit/totp_kit.dart';

void main() {
  // --- Quick code generation ---------------------------------------------
  final key = base32Decode('JBSWY3DPEHPK3PXP');
  final code = generateOtp(
    key,
    OtpType.totp,
    digits: 6,
    period: 30,
    algorithm: OtpAlgorithm.sha1,
  );
  print('Current TOTP code: $code');
  print('Seconds remaining: ${secondsRemaining(period: 30)}');

  // --- The OtpAccount model -----------------------------------------------
  final account = OtpAccount(
    id: '1',
    name: 'alice@example.com',
    issuer: 'GitHub',
    secret: 'JBSWY3DPEHPK3PXP',
  );

  print('Account code:     ${account.currentCode()}');
  print('otpauth:// URI:   ${account.toOtpAuthUri()}');

  // Round-trip through an otpauth:// URI, as if scanned from a QR code.
  final imported = OtpAccount.fromOtpAuthUri(account.toOtpAuthUri());
  print('Re-imported code: ${imported.currentCode()}');

  // Persist however you like (Hive, SQLite, a file, ...) via JSON.
  final json = account.toJson();
  final restored = OtpAccount.fromJson(json);
  print('Restored code:    ${restored.currentCode()}');

  // --- Steam Guard ----------------------------------------------------------
  final steamCode = generateOtp(key, OtpType.steam);
  print('Steam Guard code: $steamCode');
}
