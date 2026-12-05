import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Satu pintu penyimpanan lokal.
///
/// - [SharedPreferences] untuk data biasa: daftar akun, grup, pesan,
///   pengaturan.
/// - [FlutterSecureStorage] untuk data sensitif: password proxy.
/// Tidak ada server — semua data tinggal di perangkat pengguna.
class StorageService {
  StorageService({SharedPreferences? prefs, FlutterSecureStorage? secure})
    : _prefs = prefs,
      _secure = secure ?? const FlutterSecureStorage();

  SharedPreferences? _prefs;
  final FlutterSecureStorage _secure;

  Future<SharedPreferences> get _preferences async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<String?> readString(String key) async {
    final prefs = await _preferences;
    return prefs.getString(key);
  }

  Future<bool> writeString(String key, String value) async {
    final prefs = await _preferences;
    return prefs.setString(key, value);
  }

  Future<List<String>?> readStringList(String key) async {
    final prefs = await _preferences;
    return prefs.getStringList(key);
  }

  Future<bool> writeStringList(String key, List<String> value) async {
    final prefs = await _preferences;
    return prefs.setStringList(key, value);
  }

  Future<bool> remove(String key) async {
    final prefs = await _preferences;
    return prefs.remove(key);
  }

  /// Simpan nilai sensitif (mis. password proxy) di secure storage.
  Future<void> writeSecret(String key, String value) async {
    await _secure.write(key: key, value: value);
  }

  Future<String?> readSecret(String key) async {
    return _secure.read(key: key);
  }

  Future<void> deleteSecret(String key) async {
    await _secure.delete(key: key);
  }

  /// Helper JSON untuk daftar objek.
  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  Future<bool> writeJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    return writeString(key, jsonEncode(value));
  }
}
