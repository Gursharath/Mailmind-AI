import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/settings_repository.dart';

class SettingsState {
  final ThemeMode themeMode;
  final String groqApiKey;
  final String groqModel;
  final double temperature;
  final int maxTokens;
  final bool isInitialized;

  SettingsState({
    required this.themeMode,
    required this.groqApiKey,
    required this.groqModel,
    required this.temperature,
    required this.maxTokens,
    this.isInitialized = false,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? groqApiKey,
    String? groqModel,
    double? temperature,
    int? maxTokens,
    bool? isInitialized,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      groqApiKey: groqApiKey ?? this.groqApiKey,
      groqModel: groqModel ?? this.groqModel,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository)
      : super(SettingsState(
          themeMode: ThemeMode.dark,
          groqApiKey: '',
          groqModel: 'llama-3.3-70b-versatile',
          temperature: 0.2,
          maxTokens: 4096,
        )) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final theme = await _repository.getThemeMode();
    final apiKey = await _repository.getGroqApiKey();
    final model = await _repository.getGroqModel();
    final temp = await _repository.getTemperature();
    final maxTokens = await _repository.getMaxTokens();

    state = SettingsState(
      themeMode: theme == 'light' ? ThemeMode.light : ThemeMode.dark,
      groqApiKey: apiKey,
      groqModel: model,
      temperature: temp,
      maxTokens: maxTokens,
      isInitialized: true,
    );
  }

  Future<void> toggleTheme() async {
    final newMode = state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = state.copyWith(themeMode: newMode);
    await _repository.setThemeMode(newMode == ThemeMode.light ? 'light' : 'dark');
  }

  Future<void> setGroqApiKey(String value) async {
    state = state.copyWith(groqApiKey: value);
    await _repository.setGroqApiKey(value);
  }

  Future<void> setGroqModel(String value) async {
    state = state.copyWith(groqModel: value);
    await _repository.setGroqModel(value);
  }

  Future<void> setTemperature(double value) async {
    state = state.copyWith(temperature: value);
    await _repository.setTemperature(value);
  }

  Future<void> setMaxTokens(int value) async {
    state = state.copyWith(maxTokens: value);
    await _repository.setMaxTokens(value);
  }

  Future<void> resetAll() async {
    await _repository.clearAll();
    state = SettingsState(
      themeMode: ThemeMode.dark,
      groqApiKey: '',
      groqModel: 'llama-3.3-70b-versatile',
      temperature: 0.2,
      maxTokens: 4096,
      isInitialized: true,
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
