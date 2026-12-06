import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Keys made at test time, so no key material is committed.
SecureRandom _random() {
  final r = Random(42);
  return FortunaRandom()..seed(KeyParameter(Uint8List.fromList(List.generate(32, (_) => r.nextInt(256)))));
}

List<int> _len(int n) {
  if (n < 0x80) return [n];
  final bytes = <int>[];
  for (var v = n; v > 0; v >>= 8) {
    bytes.insert(0, v & 0xff);
  }
  return [0x80 | bytes.length, ...bytes];
}

List<int> _tlv(int tag, List<int> content) => [tag, ..._len(content.length), ...content];

List<int> _int(BigInt v) {
  final bytes = <int>[];
  var x = v;
  do {
    bytes.insert(0, (x & BigInt.from(0xff)).toInt());
    x >>= 8;
  } while (x > BigInt.zero);
  if (bytes.first & 0x80 != 0) bytes.insert(0, 0);
  return _tlv(0x02, bytes);
}

List<int> _fixed(BigInt v, int length) {
  final out = List<int>.filled(length, 0);
  var x = v;
  for (var i = length - 1; i >= 0; i--) {
    out[i] = (x & BigInt.from(0xff)).toInt();
    x >>= 8;
  }
  return out;
}

String _pem(List<int> der, [String label = 'PRIVATE KEY']) {
  final b64 = base64.encode(der);
  final lines = [for (var i = 0; i < b64.length; i += 64) b64.substring(i, min(i + 64, b64.length))];
  return '-----BEGIN $label-----\n${lines.join('\n')}\n-----END $label-----\n';
}

const _ecOid = [0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01];
const _p256Oid = [0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, 0x07];
const _rsaOid = [0x06, 0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01, 0x05, 0x00];

/// [sec1] gives the `BEGIN EC PRIVATE KEY` form that openssl writes.
(String pem, ECPublicKey public) ecKeyPem({bool sec1 = false}) {
  final gen = ECKeyGenerator()
    ..init(ParametersWithRandom(ECKeyGeneratorParameters(ECDomainParameters('prime256v1')), _random()));
  final pair = gen.generateKeyPair();
  final d = pair.privateKey.d!;
  final ecKey = _tlv(0x30, [..._int(BigInt.one), ..._tlv(0x04, _fixed(d, 32))]);
  final der = _tlv(0x30, [
    ..._int(BigInt.zero),
    ..._tlv(0x30, [..._ecOid, ..._p256Oid]),
    ..._tlv(0x04, ecKey),
  ]);
  return (sec1 ? _pem(ecKey, 'EC PRIVATE KEY') : _pem(der), pair.publicKey);
}

(String pem, RSAPublicKey public) rsaKeyPem() {
  final gen = RSAKeyGenerator()
    ..init(ParametersWithRandom(RSAKeyGeneratorParameters(BigInt.from(65537), 1024, 64), _random()));
  final pair = gen.generateKeyPair();
  final k = pair.privateKey;
  final p = k.p!;
  final q = k.q!;
  final d = k.privateExponent!;
  final rsa = _tlv(0x30, [
    ..._int(BigInt.zero),
    ..._int(k.n!),
    ..._int(BigInt.from(65537)),
    ..._int(d),
    ..._int(p),
    ..._int(q),
    ..._int(d % (p - BigInt.one)),
    ..._int(d % (q - BigInt.one)),
    ..._int(q.modInverse(p)),
  ]);
  final der = _tlv(0x30, [..._int(BigInt.zero), ..._tlv(0x30, _rsaOid), ..._tlv(0x04, rsa)]);
  return (_pem(der), pair.publicKey);
}

Uint8List b64url(String s) => base64Url.decode(s.padRight(s.length + (4 - s.length % 4) % 4, '='));

Map<String, Object?> jwtPart(String jwt, int index) =>
    jsonDecode(utf8.decode(b64url(jwt.split('.')[index]))) as Map<String, Object?>;

bool verifyEs256(String jwt, ECPublicKey key) {
  final parts = jwt.split('.');
  final sig = b64url(parts[2]);
  BigInt big(List<int> b) => b.fold(BigInt.zero, (a, x) => (a << 8) | BigInt.from(x));
  final verifier = ECDSASigner(SHA256Digest())..init(false, PublicKeyParameter<ECPublicKey>(key));
  return verifier.verifySignature(
    Uint8List.fromList(utf8.encode('${parts[0]}.${parts[1]}')),
    ECSignature(big(sig.sublist(0, 32)), big(sig.sublist(32))),
  );
}

bool verifyRs256(String jwt, RSAPublicKey key) {
  final parts = jwt.split('.');
  final verifier = RSASigner(SHA256Digest(), '0609608648016503040201')
    ..init(false, PublicKeyParameter<RSAPublicKey>(key));
  return verifier.verifySignature(
    Uint8List.fromList(utf8.encode('${parts[0]}.${parts[1]}')),
    RSASignature(b64url(parts[2])),
  );
}
