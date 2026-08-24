A runnable version of this example lives in [`example.dart`](example.dart) —
clone the repo and run it with:

```bash
dart pub get
dart example/example.dart
```

```dart
import 'package:totp_kit/totp_kit.dart';

void main() {
  // Quick code generation.
  final key = base32Decode('JBSWY3DPEHPK3PXP');
  final code = generateOtp(key, OtpType.totp, digits: 6, period: 30);
  print(code); // e.g. "492039"

  // The OtpAccount model, including otpauth:// import/export.
  final account = OtpAccount(
    id: '1',
    name: 'alice@example.com',
    issuer: 'GitHub',
    secret: 'JBSWY3DPEHPK3PXP',
  );
  print(account.currentCode());
  print(account.toOtpAuthUri());

  // Steam Guard codes.
  print(generateOtp(key, OtpType.steam));
}
```
