import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/settings_model.dart';
import '../../core/constants/app_strings.dart';

// ── Settings Notifier ─────────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsModel> {
  SettingsNotifier() : super(SettingsModel.defaults) {
    _loadSettings();
  }

  /// Load settings dari SharedPreferences saat init
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(AppStrings.keySettings);
      if (jsonStr != null) {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        state = SettingsModel.fromJson(json);
      }
    } catch (_) {
      // Gunakan default jika gagal load
      state = SettingsModel.defaults;
    }
  }

  /// Simpan settings ke SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppStrings.keySettings,
        jsonEncode(state.toJson()),
      );
    } catch (_) {
      // Silent fail
    }
  }

  /// Ubah kualitas video default
  Future<void> setQuality(String quality) async {
    state = state.copyWith(defaultQuality: quality);
    await _saveSettings();
  }

  /// Toggle auto-play next episode
  Future<void> setAutoPlayNext({required bool value}) async {
    state = state.copyWith(autoPlayNext: value);
    await _saveSettings();
  }

  /// Ubah bahasa aplikasi
  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    await _saveSettings();
  }

  /// Toggle parental lock
  Future<void> setParentalLock({required bool value}) async {
    state = state.copyWith(parentalLock: value);
    await _saveSettings();
  }

  /// Reset ke default settings
  Future<void> resetToDefaults() async {
    state = SettingsModel.defaults;
    await _saveSettings();
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsModel>((ref) {
  return SettingsNotifier();
});
