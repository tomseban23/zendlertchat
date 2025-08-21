// lib/services/crypto_services.dart
import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptedPayload {
  final String ciphertextB64; // AES-GCM ciphertext (base64)
  final String nonceB64;      // 12-byte nonce (base64)
  final String macB64;        // GCM tag/MAC (base64)

  const EncryptedPayload({
    required this.ciphertextB64,
    required this.nonceB64,
    required this.macB64,
  });

  String pack() => '$nonceB64.$ciphertextB64.$macB64';

  static EncryptedPayload unpack(String packed) {
    final parts = packed.split('.');
    if (parts.length != 3) {
      throw StateError('Invalid packed payload format. Expected "nonce.cipher.mac"');
    }
    return EncryptedPayload(
      nonceB64: parts[0],
      ciphertextB64: parts[1],
      macB64: parts[2],
    );
  }
}

class CryptoService {
  CryptoService._();
  static final CryptoService _instance = CryptoService._();
  factory CryptoService() => _instance;

  // storage keys
  static const _privKeyKey = 'e2ee_x25519_private_seed_b64';
  static const _pubKeyKey  = 'e2ee_x25519_public_b64';
  static const _peerKeyPrefix = 'peer_pubkey_'; // + userId

  final _storage = const FlutterSecureStorage();
  final X25519 _dh  = X25519();
  final AesGcm _aes = AesGcm.with256bits();

  KeyPair? _keyPair;
  SimplePublicKey? _publicKey;
  final Map<int, String> _peerPubCache = {};

  Future<void> ensureKeypair() async {
    final privSeedB64 = await _storage.read(key: _privKeyKey);
    final pubB64      = await _storage.read(key: _pubKeyKey);

    if (privSeedB64 != null) {
      final seed = base64Decode(privSeedB64);
      _keyPair = await _dh.newKeyPairFromSeed(seed);

      if (pubB64 != null) {
        _publicKey = SimplePublicKey(base64Decode(pubB64), type: KeyPairType.x25519);
      } else {
        final pub = await _keyPair!.extractPublicKey() as SimplePublicKey;
        _publicKey = pub;
        await _storage.write(key: _pubKeyKey, value: base64Encode(pub.bytes));
      }
      return;
    }

    final kp  = await _dh.newKeyPair();
    final pub = (await kp.extractPublicKey()) as SimplePublicKey;
    final seed = await kp.extractPrivateKeyBytes();

    await _storage.write(key: _privKeyKey, value: base64Encode(seed));
    await _storage.write(key: _pubKeyKey,  value: base64Encode(pub.bytes));

    _keyPair   = await _dh.newKeyPairFromSeed(seed);
    _publicKey = pub;
  }

  Future<String> getPublicKeyBase64() async {
    await ensureKeypair();
    return base64Encode(_publicKey!.bytes);
  }

  // ---- peer key cache (persistent) ----
  Future<void> persistPeerPublicKey(int userId, String publicKeyB64) async {
    _peerPubCache[userId] = publicKeyB64;
    await _storage.write(key: '$_peerKeyPrefix$userId', value: publicKeyB64);
  }

  String? getCachedPeerPublicKey(int userId) => _peerPubCache[userId];

  Future<String?> loadPeerPublicKey(int userId) async {
    final mem = _peerPubCache[userId];
    if (mem != null && mem.isNotEmpty) return mem;
    final val = await _storage.read(key: '$_peerKeyPrefix$userId');
    if (val != null && val.isNotEmpty) {
      _peerPubCache[userId] = val;
      return val;
    }
    return null;
  }

  // ---- crypto helpers ----
  Future<SecretKey> _sharedWithPeerB64(String peerPublicKeyB64) async {
    await ensureKeypair();
    final peerPub = SimplePublicKey(base64Decode(peerPublicKeyB64), type: KeyPairType.x25519);
    return _dh.sharedSecretKey(keyPair: _keyPair!, remotePublicKey: peerPub);
  }

  Future<EncryptedPayload> encryptForPeer({
    required String plaintext,
    required String peerPublicKeyB64,
  }) async {
    final shared = await _sharedWithPeerB64(peerPublicKeyB64);
    final nonce = await _aes.newNonce();
    final box = await _aes.encrypt(
      utf8.encode(plaintext),
      secretKey: shared,
      nonce: nonce,
    );
    return EncryptedPayload(
      ciphertextB64: base64Encode(box.cipherText),
      nonceB64:      base64Encode(nonce),
      macB64:        base64Encode(box.mac.bytes),
    );
  }

  Future<String> decryptFromPeer({
    required String ciphertextB64,
    required String nonceB64,
    required String macB64,
    required String peerPublicKeyB64,
  }) async {
    final shared = await _sharedWithPeerB64(peerPublicKeyB64);
    final clear = await _aes.decrypt(
      SecretBox(
        base64Decode(ciphertextB64),
        nonce: base64Decode(nonceB64),
        mac: Mac(base64Decode(macB64)),
      ),
      secretKey: shared,
    );
    return utf8.decode(clear);
  }

  Future<String> encryptAndPack({
    required String plaintext,
    required String peerPublicKeyB64,
  }) async {
    final p = await encryptForPeer(plaintext: plaintext, peerPublicKeyB64: peerPublicKeyB64);
    return p.pack();
  }

  Future<String> unpackAndDecrypt({
    required String packed,
    required String peerPublicKeyB64,
  }) async {
    final p = EncryptedPayload.unpack(packed);
    return decryptFromPeer(
      ciphertextB64: p.ciphertextB64,
      nonceB64: p.nonceB64,
      macB64: p.macB64,
      peerPublicKeyB64: peerPublicKeyB64,
    );
  }
}
