# totp_kit

Framework-agnostic TOTP / HOTP / Steam Guard code generation, `otpauth://`
URI import/export, and a storage-agnostic `OtpAccount` model — the core logic
behind the Vault authenticator app, extracted into a standalone package with
a single dependency: `package:crypto`. No Flutter dependency, so it works in
plain Dart, server-side Dart, and Flutter apps alike.

Implements [RFC 4226](https://datatracker.ietf.org/doc/html/rfc4226) (HOTP)
and [RFC 6238](https://datatracker.ietf.org/doc/html/rfc6238) (TOTP), plus
Steam Guard's non-standard 5-character alphabet codes. Test suite is built
from the official RFC 4226 / RFC 6238 test vectors (see `test/`).

## Install

```yaml
dependencies:
  totp_kit: ^0.1.0
```

## Usage

### Quick code generation

```dart
import 'package:totp_kit/totp_kit.dart';

final key = base32Decode('JBSWY3DPEHPK3PXP');
final code = generateOtp(key, OtpType.totp, digits: 6, period: 30, algorithm: OtpAlgorithm.sha1);
print(code); // e.g. "492039"
```

### Using the account model

```dart
import 'package:totp_kit/totp_kit.dart';

final account = OtpAccount(
  id: '1',
  name: 'alice@example.com',
  issuer: 'GitHub',
  secret: 'JBSWY3DPEHPK3PXP',
);

account.currentCode();   // "492039"
account.nextCode();      // code for the upcoming period
account.toOtpAuthUri();  // "otpauth://totp/GitHub:alice@example.com?..."

// Import a scanned/pasted otpauth:// URI:
final imported = OtpAccount.fromOtpAuthUri(
  'otpauth://totp/GitHub:alice@example.com?secret=JBSWY3DPEHPK3PXP',
);

// Persist however you like (Hive, SQLite, file, ...):
final json = account.toJson();
final restored = OtpAccount.fromJson(json);
```

### Steam Guard codes

```dart
import 'package:totp_kit/totp_kit.dart';

final key = base32Decode('JBSWY3DPEHPK3PXP');
generateOtp(key, OtpType.steam); // e.g. "P8QJC"
```

### HOTP (counter-based)

```dart
import 'package:totp_kit/totp_kit.dart';

hotp(base32Decode('JBSWY3DPEHPK3PXP'), /* counter */ 0, digits: 6, algorithm: OtpAlgorithm.sha1);
```

## API

- `base32Decode(input) / base32Encode(bytes) / isValidBase32Secret(input)`
- `hotp(key, counter, {digits, algorithm}) / hotpRaw(key, counter, {algorithm})`
- `steamGuardCode(key, counter)`
- `generateOtp(key, type, {period, digits, algorithm, nowMillis}) / generateNextOtp(...)`
- `secondsRemaining({period, nowMillis}) / progress({period, nowMillis}) / timeCounter(epochSeconds, period)`
- `class OtpAccount` — `currentCode() / nextCode() / toOtpAuthUri() / toJson() / copyWith()`, plus
  static `OtpAccount.fromOtpAuthUri(uri) / OtpAccount.fromJson(json)`

## Security notes

This package only generates and parses codes — it does not encrypt or persist
secrets. When storing `OtpAccount.secret` (or any raw key material) at rest,
use an encrypted store (e.g. `flutter_secure_storage`, an encrypted Hive box
via `HiveAesCipher`, or an encrypted DB column); this package intentionally
has no opinion on storage.

## Running tests

```bash
dart pub get
dart test
```

## License

MIT
