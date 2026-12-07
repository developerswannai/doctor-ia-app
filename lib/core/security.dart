import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Almacén seguro del sistema (Keychain en iOS, Keystore en Android).
/// Guarda la clave de cifrado de la base de datos y la fecha del consentimiento.
class SecureKeyStore {
  SecureKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            FlutterSecureStorage(
              aOptions: AndroidOptions(),
              // "this_device": la clave no viaja en copias de iCloud ni a otro iPhone.
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  static const _dbKey = 'db_key_v1';
  static const _consentKey = 'consent_v1';

  /// Devuelve la clave de la base de datos; la genera la primera vez
  /// (256 bits aleatorios). La clave nunca sale del dispositivo.
  Future<String> getOrCreateDatabaseKey() async {
    final existing = await _storage.read(key: _dbKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final key = base64UrlEncode(bytes);
    await _storage.write(key: _dbKey, value: key);
    return key;
  }

  Future<DateTime?> consentDate() async {
    final raw = await _storage.read(key: _consentKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> saveConsent(DateTime at) =>
      _storage.write(key: _consentKey, value: at.toIso8601String());

  /// Elimina la clave y el consentimiento. Sin la clave, cualquier resto
  /// de la base de datos es ilegible.
  Future<void> wipe() => _storage.deleteAll();
}

/// Bloqueo de la app con la huella, Face ID o el PIN del propio móvil.
class AppLock {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlock() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Desbloquea para ver tus datos de salud',
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
