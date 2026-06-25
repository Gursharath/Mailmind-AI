import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsRepository {
  final FlutterSecureStorage _secureStorage;

  SettingsRepository() : _secureStorage = const FlutterSecureStorage();

  // Keys
  static const _keyThemeMode = 'theme_mode';
  static const _keyGroqApiKey = 'groq_api_key';
  static const _keyGroqModel = 'groq_model';
  static const _keyTemperature = 'temperature';
  static const _keyMaxTokens = 'max_tokens';

  Future<String> getThemeMode() async {
    return await _secureStorage.read(key: _keyThemeMode) ?? 'dark';
  }

  Future<void> setThemeMode(String value) async {
    await _secureStorage.write(key: _keyThemeMode, value: value);
  }

  Future<String> getGroqApiKey() async {
    return await _secureStorage.read(key: _keyGroqApiKey) ?? '';
  }

  Future<void> setGroqApiKey(String value) async {
    await _secureStorage.write(key: _keyGroqApiKey, value: value);
  }

  Future<String> getGroqModel() async {
    return await _secureStorage.read(key: _keyGroqModel) ?? 'llama-3.3-70b-versatile';
  }

  Future<void> setGroqModel(String value) async {
    await _secureStorage.write(key: _keyGroqModel, value: value);
  }

  Future<double> getTemperature() async {
    final val = await _secureStorage.read(key: _keyTemperature);
    return val != null ? double.tryParse(val) ?? 0.2 : 0.2;
  }

  Future<void> setTemperature(double value) async {
    await _secureStorage.write(key: _keyTemperature, value: value.toString());
  }

  Future<int> getMaxTokens() async {
    final val = await _secureStorage.read(key: _keyMaxTokens);
    return val != null ? int.tryParse(val) ?? 4096 : 4096;
  }

  Future<void> setMaxTokens(int value) async {
    await _secureStorage.write(key: _keyMaxTokens, value: value.toString());
  }

  Future<void> clearAll() async {
    await _secureStorage.delete(key: _keyThemeMode);
    await _secureStorage.delete(key: _keyGroqApiKey);
    await _secureStorage.delete(key: _keyGroqModel);
    await _secureStorage.delete(key: _keyTemperature);
    await _secureStorage.delete(key: _keyMaxTokens);
  }
}
