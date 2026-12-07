import 'package:basket_run/core/database/app_database.dart';
import 'package:basket_run/core/database/db_change_notifier.dart';
import 'package:basket_run/core/storage/preferences_service.dart';
import 'package:basket_run/core/storage/secure_storage_service.dart';
import 'package:basket_run/core/theme/theme_cubit.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/auth/auth_injection.dart';
import 'package:basket_run/features/checkout/checkout_injection.dart';
import 'package:basket_run/features/lists/lists_injection.dart';
import 'package:basket_run/features/shopping/shopping_injection.dart';
import 'package:basket_run/features/support/support_injection.dart';
import 'package:basket_run/features/tracking/tracking_injection.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

final GetIt sl = GetIt.instance;

Future<void> initCoreDependencies({
  Database? overrideDb,
  PreferencesService? overridePrefs,
  SecureStorageService? overrideSecureStorage,
  Clock? overrideClock,
}) async {
  await sl.reset();

  // Clock & UUID
  final clock = overrideClock ?? const SystemClock();
  sl
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<Uuid>(const Uuid())
    ..registerSingleton<DbChangeNotifier>(DbChangeNotifier());

  // Preferences
  final prefs =
      overridePrefs ??
      SharedPreferencesService(await SharedPreferences.getInstance());
  sl.registerSingleton<PreferencesService>(prefs);

  // Secure Storage + iOS Keychain first-run reset (CLAUDE.md §11)
  final secureStorage =
      overrideSecureStorage ??
      const FlutterSecureStorageService(FlutterSecureStorage());
  if (!prefs.isFirstRunDone) {
    await secureStorage.deleteAll();
    await prefs.setFirstRunDone(true);
  }
  sl.registerSingleton<SecureStorageService>(secureStorage);

  // SQLite Database
  final db = overrideDb ?? await AppDatabase.open(clock: clock);
  sl
    ..registerSingleton<Database>(db)
    ..registerSingleton<ThemeCubit>(ThemeCubit(prefs));

  // Feature modules
  registerAuthFeature(sl);
  registerShoppingFeature(sl);
  registerCheckoutFeature(sl);
  registerListsFeature(sl);
  registerTrackingFeature(sl);
  registerSupportFeature(sl);
}
