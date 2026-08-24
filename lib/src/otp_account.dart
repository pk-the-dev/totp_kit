import 'base32.dart';
import 'otp_algorithm.dart';
import 'otp_type.dart';
import 'totp.dart';

/// A single OTP account: everything needed to render and regenerate a code,
/// plus `otpauth://` URI import/export. Framework- and storage-agnostic;
/// persistence is left to the host application.
class OtpAccount {
  final String id;
  final String name;
  final String issuer;
  final String secret; // Base32, as entered/scanned
  final int period;
  final int digits;
  final OtpAlgorithm algorithm;
  final OtpType type;
  final DateTime createdAt;

  OtpAccount({
    required this.id,
    required this.name,
    this.issuer = '',
    required this.secret,
    this.period = 30,
    this.digits = 6,
    this.algorithm = OtpAlgorithm.sha1,
    this.type = OtpType.totp,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// The current code for this account, computed at [nowMillis] (default:
  /// now).
  String currentCode({int? nowMillis}) {
    final key = base32Decode(secret);
    return generateOtp(
      key,
      type,
      period: period,
      digits: digits,
      algorithm: algorithm,
      nowMillis: nowMillis,
    );
  }

  /// The code for the *next* period, useful for a "coming up" preview.
  String nextCode({int? nowMillis}) {
    final key = base32Decode(secret);
    return generateNextOtp(
      key,
      type,
      period: period,
      digits: digits,
      algorithm: algorithm,
      nowMillis: nowMillis,
    );
  }

  /// Build the standard `otpauth://` URI for this account.
  String toOtpAuthUri() {
    final label = issuer.isNotEmpty
        ? '${Uri.encodeComponent(issuer)}:${Uri.encodeComponent(name)}'
        : Uri.encodeComponent(name);

    final params = <String, String>{
      'secret': secret,
      'algorithm': _algorithmName(algorithm),
      'digits': digits.toString(),
      'period': period.toString(),
      if (issuer.isNotEmpty) 'issuer': issuer,
    };

    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final host = type == OtpType.hotp ? 'hotp' : 'totp';
    return 'otpauth://$host/$label?$query';
  }

  /// Parse a standard `otpauth://` URI into a new [OtpAccount]. Steam
  /// accounts aren't representable in the otpauth spec, so imported URIs
  /// always come back as `totp`/`hotp`; set `type` explicitly afterwards if
  /// you need Steam Guard.
  factory OtpAccount.fromOtpAuthUri(String uri, {String? id}) {
    final parsed = Uri.parse(uri);
    if (parsed.scheme != 'otpauth') {
      throw FormatException('Not an otpauth URI: $uri');
    }

    final label = Uri.decodeComponent(
      parsed.path.replaceFirst(RegExp(r'^/+'), ''),
    );
    final parts = label.split(':');
    final issuer =
        parsed.queryParameters['issuer'] ?? (parts.length > 1 ? parts[0] : '');
    final name = parts.length > 1 ? parts[1] : parts[0];

    final secret = parsed.queryParameters['secret'];
    if (secret == null) {
      throw FormatException('otpauth URI missing secret parameter');
    }

    final algorithm = _algorithmFromName(
      (parsed.queryParameters['algorithm'] ?? 'SHA1').toUpperCase(),
    );
    final hostType = parsed.host == 'hotp' ? OtpType.hotp : OtpType.totp;

    return OtpAccount(
      id: id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      issuer: issuer,
      secret: secret,
      period: int.tryParse(parsed.queryParameters['period'] ?? '30') ?? 30,
      digits: int.tryParse(parsed.queryParameters['digits'] ?? '6') ?? 6,
      algorithm: algorithm,
      type: hostType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'issuer': issuer,
        'secret': secret,
        'period': period,
        'digits': digits,
        'algorithm': _algorithmName(algorithm),
        'type': type.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OtpAccount.fromJson(Map<String, dynamic> json) => OtpAccount(
        id: json['id'] as String,
        name: json['name'] as String,
        issuer: json['issuer'] as String? ?? '',
        secret: json['secret'] as String,
        period: json['period'] as int? ?? 30,
        digits: json['digits'] as int? ?? 6,
        algorithm: _algorithmFromName(
          (json['algorithm'] as String?) ?? 'SHA1',
        ),
        type: _typeFromName((json['type'] as String?) ?? 'totp'),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  OtpAccount copyWith({
    String? name,
    String? issuer,
    String? secret,
    int? period,
    int? digits,
    OtpAlgorithm? algorithm,
    OtpType? type,
  }) =>
      OtpAccount(
        id: id,
        name: name ?? this.name,
        issuer: issuer ?? this.issuer,
        secret: secret ?? this.secret,
        period: period ?? this.period,
        digits: digits ?? this.digits,
        algorithm: algorithm ?? this.algorithm,
        type: type ?? this.type,
        createdAt: createdAt,
      );

  static String _algorithmName(OtpAlgorithm a) {
    switch (a) {
      case OtpAlgorithm.sha256:
        return 'SHA256';
      case OtpAlgorithm.sha512:
        return 'SHA512';
      case OtpAlgorithm.sha1:
        return 'SHA1';
    }
  }

  static OtpAlgorithm _algorithmFromName(String name) {
    switch (name.toUpperCase()) {
      case 'SHA256':
        return OtpAlgorithm.sha256;
      case 'SHA512':
        return OtpAlgorithm.sha512;
      default:
        return OtpAlgorithm.sha1;
    }
  }

  static OtpType _typeFromName(String name) {
    switch (name) {
      case 'steam':
        return OtpType.steam;
      case 'hotp':
        return OtpType.hotp;
      default:
        return OtpType.totp;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpAccount &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
