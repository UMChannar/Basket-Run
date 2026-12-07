import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_prefs.themeMode);

  final PreferencesService _prefs;

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _prefs.setThemeMode(mode);
  }

  Future<void> toggleLightDark() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
