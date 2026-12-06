import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Thrown when a key file cannot be read. Never includes key material.
class KeyFormatException implements Exception {
  KeyFormatException(this.message);

  final String message;

  @override
  String toString() => 'KeyFormatException: $message';
}

/// The DER bytes inside a PEM block with [label], like `PRIVATE KEY`.
Uint8List pemBody(String pem, String label) {
  final begin = '-----BEGIN $label-----';
  final end = '-----END $label-----';
  final start = pem.indexOf(begin);
  final stop = pem.indexOf(end);
  if (start < 0 || stop < start) throw KeyFormatException('expected a "$label" PEM block');
  final base64Text = pem.substring(start + begin.length, stop).replaceAll(RegExp(r'\s'), '');
  try {
    return base64.decode(base64Text);
  } on FormatException {
    throw KeyFormatException('the "$label" PEM block is not valid base64');
  }
}

/// A minimal DER reader: enough for PKCS#8 private keys.
class _Der {
  _Der(this.bytes, [this.offset = 0, int? end]) : end = end ?? bytes.length;

  final Uint8List bytes;
  int offset;
  final int end;

  bool get done => offset >= end;

  /// Reads one element: its tag and the bounds of its content.
  ({int tag, int start, int end}) next() {
    if (offset + 2 > end) throw KeyFormatException('truncated key data');
    final tag = bytes[offset++];
    var length = bytes[offset++];
    if (length & 0x80 != 0) {
      final count = length & 0x7f;
      if (count == 0 || count > 4 || offset + count > end) throw KeyFormatException('bad key data length');
      length = 0;
      for (var i = 0; i < count; i++) {
        length = (length << 8) | bytes[offset++];
      }
    }
    final start = offset;
    if (start + length > end) throw KeyFormatException('truncated key data');
    offset = start + length;
    return (tag: tag, start: start, end: start + length);
  }

  _Der expect(int tag) {
    final e = next();
    if (e.tag != tag) throw KeyFormatException('unexpected key structure');
    return _Der(bytes, e.start, e.end);
  }

  Uint8List content(int tag) {
    final e = next();
    if (e.tag != tag) throw KeyFormatException('unexpected key structure');
    return Uint8List.sublistView(bytes, e.start, e.end);
  }

  BigInt integer() => _toBigInt(content(0x02));
}

BigInt _toBigInt(List<int> bytes) {
  var result = BigInt.zero;
  for (final b in bytes) {
    result = (result << 8) | BigInt.from(b);
  }
  return result;
}

const _oidEcPublicKey = [0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01];
const _oidRsaEncryption = [0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01];

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Reads an unencrypted PKCS#8 key (`-----BEGIN PRIVATE KEY-----`) and
/// returns the algorithm OID and the inner key bytes.
(List<int>, Uint8List) _pkcs8(String pem) {
  final der = pemBody(pem, 'PRIVATE KEY');
  final info = _Der(der).expect(0x30);
  info.integer(); // version
  final algorithm = info.expect(0x30);
  final oid = algorithm.content(0x06);
  return (oid, info.content(0x04));
}

/// A P-256 private key: PKCS#8 (`BEGIN PRIVATE KEY`, like App Store
/// Connect `.p8` files) or SEC1 (`BEGIN EC PRIVATE KEY`, what
/// `openssl ecparam -genkey` writes for Apple Ads).
ECPrivateKey readEcPrivateKey(String pem) {
  final Uint8List inner;
  if (pem.contains('-----BEGIN EC PRIVATE KEY-----')) {
    inner = pemBody(pem, 'EC PRIVATE KEY');
  } else {
    final (oid, keyBytes) = _pkcs8(pem);
    if (!_sameBytes(oid, _oidEcPublicKey)) throw KeyFormatException('expected an EC private key');
    inner = keyBytes;
  }
  final ec = _Der(inner).expect(0x30);
  ec.integer(); // version
  final d = _toBigInt(ec.content(0x04));
  return ECPrivateKey(d, ECDomainParameters('prime256v1'));
}

/// The RSA private key of a Google service account.
RSAPrivateKey readRsaPrivateKey(String pem) {
  final (oid, inner) = _pkcs8(pem);
  if (!_sameBytes(oid, _oidRsaEncryption)) throw KeyFormatException('expected an RSA private key');
  final rsa = _Der(inner).expect(0x30);
  rsa.integer(); // version
  final n = rsa.integer();
  rsa.integer(); // public exponent
  final d = rsa.integer();
  final p = rsa.integer();
  final q = rsa.integer();
  return RSAPrivateKey(n, d, p, q);
}
