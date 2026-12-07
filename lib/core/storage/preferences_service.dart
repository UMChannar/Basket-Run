import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class PreferenceKeys {
  static const String onboardingSeen = 'onboarding_seen';
  static const String themeMode = 'theme_mode';
  static const String firstRunDone = 'first_run_done';
  static const String notificationsEnabled = 'notifications_enabled';
}

abstract interface class PreferencesService {
  bool get isOnboardingSeen;
  Future<void> setOnboardingSeen(bool value);

  bool get isFirstRunDone;
  Future<void> setFirstRunDone(bool value);

  ThemeMode get themeMode;
  Future<void> setThemeMode(ThemeMode mode);

  bool get notificationsEnabled;
  Future<void> setNotificationsEnabled(bool value);
}

final class SharedPreferencesService implements PreferencesService {
  const SharedPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool get isOnboardingSeen =>
      _prefs.getBool(PreferenceKeys.onboardingSeen) ?? false;

  @override
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(PreferenceKeys.onboardingSeen, value);

  @override
  bool get isFirstRunDone =>
      _prefs.getBool(PreferenceKeys.firstRunDone) ?? false;

  @override
  Future<void> setFirstRunDone(bool value) =>
      _prefs.setBool(PreferenceKeys.firstRunDone, value);

  @override
  ThemeMode get themeMode {
    final raw = _prefs.getString(PreferenceKeys.themeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(PreferenceKeys.themeMode, mode.name);

  @override
  bool get notificationsEnabled =>
      _prefs.getBool(PreferenceKeys.notificationsEnabled) ?? true;

  @override
  Future<void> setNotificationsEnabled(bool value) =>
      _prefs.setBool(PreferenceKeys.notificationsEnabled, value);
}
