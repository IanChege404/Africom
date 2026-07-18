import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

// Generates and persists a per-install AES key in the platform keystore
// (Android Keystore / iOS Keychain via flutter_secure_storage), used to
// encrypt Hive boxes that hold PII (e.g. the `user_profile` box).
class HiveEncryption {
  static const _secureStorage = FlutterSecureStorage();
  static const _keyName = 'hive_encryption_key';

  static Future<HiveAesCipher> getCipher() async {
    var encoded = await _secureStorage.read(key: _keyName);
    if (encoded == null) {
      final key = Hive.generateSecureKey();
      encoded = key.join(',');
      await _secureStorage.write(key: _keyName, value: encoded);
      return HiveAesCipher(key);
    }
    final key = encoded.split(',').map(int.parse).toList();
    return HiveAesCipher(key);
  }
}
