import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Lightweight local key-value storage backed by [SharedPreferences].
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Onboarding
  bool get isOnboardingComplete =>
      _prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;

  Future<void> setOnboardingComplete(bool value) =>
      _prefs.setBool(AppConstants.keyOnboardingComplete, value);

  // Theme mode
  ThemeMode get themeMode {
    final raw = _prefs.getString(AppConstants.keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(AppConstants.keyThemeMode, raw);
  }

  // Default currency
  String get defaultCurrency =>
      _prefs.getString(AppConstants.keyDefaultCurrency) ??
      AppConstants.defaultCurrencyCode;

  Future<void> setDefaultCurrency(String currencyCode) =>
      _prefs.setString(AppConstants.keyDefaultCurrency, currencyCode);

  // Selected / active challenge on dashboard
  int? get activeChallengeId =>
      _prefs.getInt(AppConstants.keyActiveChallengeId);

  Future<void> setActiveChallengeId(int? id) async {
    if (id == null) {
      await _prefs.remove(AppConstants.keyActiveChallengeId);
    } else {
      await _prefs.setInt(AppConstants.keyActiveChallengeId, id);
    }
  }

  // Global reminder settings
  bool get remindersEnabled =>
      _prefs.getBool(AppConstants.keyRemindersEnabled) ?? true;

  Future<void> setRemindersEnabled(bool enabled) =>
      _prefs.setBool(AppConstants.keyRemindersEnabled, enabled);

  int get reminderHour =>
      _prefs.getInt(AppConstants.keyReminderHour) ??
      AppConstants.defaultReminderHour;

  int get reminderMinute =>
      _prefs.getInt(AppConstants.keyReminderMinute) ??
      AppConstants.defaultReminderMinute;

  Future<void> setReminderTime(int hour, int minute) async {
    await _prefs.setInt(AppConstants.keyReminderHour, hour);
    await _prefs.setInt(AppConstants.keyReminderMinute, minute);
  }
}
