import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/theme/theme_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPreferencesService extends Mock implements PreferencesService {}

void main() {
  late _MockPreferencesService prefs;

  setUp(() {
    prefs = _MockPreferencesService();
    when(() => prefs.themeMode).thenReturn(ThemeMode.light);
    when(() => prefs.setThemeMode(any())).thenAnswer((_) async {});
  });

  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
  });

  blocTest<ThemeCubit, ThemeMode>(
    'emits updated mode and persists it on setThemeMode',
    build: () => ThemeCubit(prefs),
    act: (cubit) => cubit.setThemeMode(ThemeMode.dark),
    expect: () => [ThemeMode.dark],
    verify: (_) {
      verify(() => prefs.setThemeMode(ThemeMode.dark)).called(1);
    },
  );

  blocTest<ThemeCubit, ThemeMode>(
    'toggles between light and dark mode',
    build: () => ThemeCubit(prefs),
    act: (cubit) async {
      await cubit.toggleLightDark();
      await cubit.toggleLightDark();
    },
    expect: () => [ThemeMode.dark, ThemeMode.light],
  );
}
