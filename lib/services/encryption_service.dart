import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/export.dart';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  // ========== RSA KEY GENERATION ==========
  
  /// Generate RSA keypair (2048-bit)
  AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> generateRSAKeyPair() {
    final keyGen = RSAKeyGenerator()
      ..init(ParametersWithRandom(
        RSAKeyGeneratorParameters(BigInt.parse('65537'), 2048, 64),
        SecureRandom('Fortuna')..seed(KeyParameter(_seed())),
      ));
    
    final pair = keyGen.generateKeyPair();
    return AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey>(
      pair.publicKey as RSAPublicKey,
      pair.privateKey as RSAPrivateKey,
    );
  }

  /// Generate random seed for key generation
  Uint8List _seed() {
    final random = Random.secure();
    final seed = Uint8List(32);
    for (int i = 0; i < 32; i++) {
      seed[i] = random.nextInt(256);
    }
    return seed;
  }

  // ========== AES ENCRYPTION/DECRYPTION ==========
  
  /// Generate random AES key (256-bit)
  String generateAESKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Encrypt data with AES-256-CBC
  String encryptAES(String plainText, String base64Key) {
    try {
      final keyBytes = base64Decode(base64Key);
      final key = encrypt.Key(keyBytes);
      final iv = encrypt.IV.fromLength(16);
      
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final encrypted = encrypter.encrypt(plainText, iv: iv);
      
      return encrypted.base64;
    } catch (e) {
      throw Exception('AES encryption failed: $e');
    }
  }

  /// Decrypt data with AES-256-CBC
  String decryptAES(String encryptedBase64, String base64Key) {
    try {
      final keyBytes = base64Decode(base64Key);
      final key = encrypt.Key(keyBytes);
      final iv = encrypt.IV.fromLength(16);
      
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt64(encryptedBase64, iv: iv);
      
      return decrypted;
    } catch (e) {
      throw Exception('AES decryption failed: $e');
    }
  }

  // ========== RSA ENCRYPTION/DECRYPTION ==========
  
  /// Encrypt with RSA public key
  String encryptRSA(String plainText, RSAPublicKey publicKey) {
    try {
      final encrypter = encrypt.Encrypter(encrypt.RSA(publicKey: publicKey));
      final encrypted = encrypter.encrypt(plainText);
      return encrypted.base64;
    } catch (e) {
      throw Exception('RSA encryption failed: $e');
    }
  }

  /// Decrypt with RSA private key
  String decryptRSA(String encryptedBase64, RSAPrivateKey privateKey) {
    try {
      final encrypter = encrypt.Encrypter(encrypt.RSA(privateKey: privateKey));
      final decrypted = encrypter.decrypt64(encryptedBase64);
      return decrypted;
    } catch (e) {
      throw Exception('RSA decryption failed: $e');
    }
  }

  // ========== HASHING ==========
  
  /// Calculate SHA-256 hash
  String calculateSHA256(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Calculate SHA-256 hash from bytes
  String calculateSHA256FromBytes(List<int> bytes) {
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ========== KEY CONVERSION ==========
  
  /// Convert RSA public key to PEM format (simplified)
  String publicKeyToPEM(RSAPublicKey publicKey) {
    final modulus = publicKey.modulus!.toRadixString(16);
    final exponent = publicKey.exponent!.toRadixString(16);
    final combined = '$modulus:$exponent';
    return '-----BEGIN PUBLIC KEY-----\n$combined\n-----END PUBLIC KEY-----';
  }

  /// Convert RSA private key to PEM format (simplified)
  String privateKeyToPEM(RSAPrivateKey privateKey) {
    final modulus = privateKey.modulus!.toRadixString(16);
    final exponent = privateKey.privateExponent!.toRadixString(16);
    final combined = '$modulus:$exponent';
    return '-----BEGIN PRIVATE KEY-----\n$combined\n-----END PRIVATE KEY-----';
  }

  /// Parse PEM public key (simplified)
  RSAPublicKey? publicKeyFromPEM(String pem) {
    try {
      final cleaned = pem
          .replaceAll('-----BEGIN PUBLIC KEY-----', '')
          .replaceAll('-----END PUBLIC KEY-----', '')
          .trim();
      
      final parts = cleaned.split(':');
      if (parts.length != 2) return null;
      
      final modulus = BigInt.parse(parts[0], radix: 16);
      final exponent = BigInt.parse(parts[1], radix: 16);
      
      return RSAPublicKey(modulus, exponent);
    } catch (e) {
      return null;
    }
  }

  /// Parse PEM private key (simplified)
  RSAPrivateKey? privateKeyFromPEM(String pem) {
    try {
      final cleaned = pem
          .replaceAll('-----BEGIN PRIVATE KEY-----', '')
          .replaceAll('-----END PRIVATE KEY-----', '')
          .trim();
      
      final parts = cleaned.split(':');
      if (parts.length != 2) return null;
      
      final modulus = BigInt.parse(parts[0], radix: 16);
      final exponent = BigInt.parse(parts[1], radix: 16);
      
      // Note: This is simplified. Real RSA private key has more parameters
      return RSAPrivateKey(modulus, exponent, null, null);
    } catch (e) {
      return null;
    }
  }

  // ========== UTILITY ==========
  
  /// Verify data integrity using hash
  bool verifyIntegrity(String data, String expectedHash) {
    final actualHash = calculateSHA256(data);
    return actualHash == expectedHash;
  }

  /// Generate random string
  String generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
