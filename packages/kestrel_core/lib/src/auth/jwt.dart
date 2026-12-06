import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Uint8List _bigIntBytes(BigInt value, int length) {
  final out = Uint8List(length);
  var v = value;
  for (var i = length - 1; i >= 0; i--) {
    out[i] = (v & BigInt.from(0xff)).toInt();
    v = v >> 8;
  }
  return out;
}

String _signingInput(Map<String, Object?> header, Map<String, Object?> claims) =>
    '${_b64(utf8.encode(jsonEncode(header)))}.${_b64(utf8.encode(jsonEncode(claims)))}';

/// A JWT signed with ES256, as App Store Connect expects. The signature is
/// the raw 64-byte R and S, not DER. Uses deterministic nonces (RFC 6979).
String signEs256(ECPrivateKey key, Map<String, Object?> header, Map<String, Object?> claims) {
  final input = _signingInput({...header, 'alg': 'ES256', 'typ': 'JWT'}, claims);
  final signer = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
    ..init(true, PrivateKeyParameter<ECPrivateKey>(key));
  final sig = signer.generateSignature(Uint8List.fromList(utf8.encode(input))) as ECSignature;
  return '$input.${_b64([..._bigIntBytes(sig.r, 32), ..._bigIntBytes(sig.s, 32)])}';
}

/// A JWT signed with RS256, as Google service accounts use.
String signRs256(RSAPrivateKey key, Map<String, Object?> header, Map<String, Object?> claims) {
  final input = _signingInput({...header, 'alg': 'RS256', 'typ': 'JWT'}, claims);
  final signer = RSASigner(SHA256Digest(), '0609608648016503040201')
    ..init(true, PrivateKeyParameter<RSAPrivateKey>(key));
  final sig = signer.generateSignature(Uint8List.fromList(utf8.encode(input)));
  return '$input.${_b64(sig.bytes)}';
}
